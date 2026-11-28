import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { prisma } from '../../prisma.js';
import { ENV } from '../../config/env.js';
import { EmailService, OtpPurpose } from './email.service.js';

export interface RegisterDTO {
  email?: string;
  phoneNumber?: string;
  password: string;
  displayName: string;
  bio?: string;
  companionName?: string;
  companionGender?: string;
}

export interface LoginDTO {
  identifier: string; // email or phone
  password: string;
}

const OTP_EXPIRY_MS = 10 * 60 * 1000; // 10 minutes
const OTP_RESEND_COOLDOWN_MS = 45 * 1000; // 45 seconds
const MAX_OTP_ATTEMPTS = 5;

export class AuthService {
  private static maskEmail(email: string): string {
    const [local, domain] = email.split('@');
    if (!local || !domain) return email;
    const visible = local.length <= 2 ? local[0] : local.slice(0, 2);
    return `${visible}${'*'.repeat(Math.max(2, local.length - 2))}@${domain}`;
  }

  private static issueToken(userId: string): string {
    return jwt.sign({ userId }, ENV.JWT_SECRET, { expiresIn: '30d' });
  }

  private static formatUser(user: any) {
    return {
      id: user.id,
      email: user.email,
      phoneNumber: user.phoneNumber,
      displayName: user.displayName,
      bio: user.bio,
      avatarUrl: user.avatarUrl,
      isEmailVerified: Boolean(user.isEmailVerified),
      companion: user.companionProfile,
      pulse: user.relationshipPulse,
      createdAt: user.createdAt,
    };
  }

  private static async createAndSendOtp(
    email: string,
    displayName: string,
    purpose: OtpPurpose,
    enforceCooldown = false
  ): Promise<void> {
    const cleanEmail = email.toLowerCase().trim();

    if (enforceCooldown) {
      const recent = await prisma.emailOtp.findFirst({
        where: { email: cleanEmail },
        orderBy: { createdAt: 'desc' },
      });
      if (recent) {
        const elapsedMs = Date.now() - recent.createdAt.getTime();
        if (elapsedMs < OTP_RESEND_COOLDOWN_MS) {
          const waitSec = Math.ceil((OTP_RESEND_COOLDOWN_MS - elapsedMs) / 1000);
          throw new Error(`Please wait ${waitSec}s before requesting another code.`);
        }
      }
    }

    const otp = crypto.randomInt(100000, 1000000).toString();
    const codeHash = await bcrypt.hash(otp, 8);
    const expiresAt = new Date(Date.now() + OTP_EXPIRY_MS);

    // Send email first so failed email config doesn't lock out cooldown
    await EmailService.sendOtpEmail(cleanEmail, otp, displayName, purpose);

    // Invalidate any previous unused OTPs for this email and store the new one
    await prisma.$transaction([
      prisma.emailOtp.updateMany({
        where: { email: cleanEmail, consumedAt: null },
        data: { consumedAt: new Date() },
      }),
      prisma.emailOtp.create({
        data: {
          email: cleanEmail,
          codeHash,
          purpose,
          expiresAt,
        },
      }),
    ]);
  }

  static async register(dto: RegisterDTO) {
    const cleanEmail = dto.email?.toLowerCase().trim() || '';
    if (!cleanEmail || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail)) {
      throw new Error('Please provide a valid email address for OTP verification.');
    }
    if (!dto.password || dto.password.length < 6) {
      throw new Error('Password must be at least 6 characters long.');
    }
    if (!dto.displayName || dto.displayName.trim().length === 0) {
      throw new Error('Display name is required.');
    }

    const existingEmail = await prisma.user.findUnique({ where: { email: cleanEmail } });
    if (existingEmail) {
      if (!existingEmail.isEmailVerified) {
        throw new Error('An unverified account with this email already exists. Please log in to complete verification.');
      }
      throw new Error('An account with this email already exists.');
    }

    const cleanPhone = dto.phoneNumber ? dto.phoneNumber.replace(/[\s-]/g, '').trim() : '';
    if (cleanPhone) {
      const existingPhone = await prisma.user.findUnique({ where: { phoneNumber: cleanPhone } });
      if (existingPhone) throw new Error('An account with this phone number already exists.');
    }

    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(dto.password, salt);

    const user = await prisma.user.create({
      data: {
        email: cleanEmail,
        phoneNumber: cleanPhone || null,
        displayName: dto.displayName.trim(),
        bio: dto.bio || 'Finding peace, healing, and connection.',
        passwordHash,
        isEmailVerified: false,
        avatarUrl: `https://api.dicebear.com/7.x/bottts/svg?seed=${encodeURIComponent(dto.displayName)}`,
        companionProfile: {
          create: {
            name: dto.companionName?.trim() || 'Mira',
            gender: dto.companionGender || 'female',
            currentMode: 'ROMANTIC',
            languageStyle: 'HINGLISH',
          },
        },
        relationshipPulse: {
          create: {
            closenessScore: 15,
            currentMood: 'Warm & curious to meet you',
            lastEmotionalState: 'Welcome to Soulm8! Ready to listen whenever you need.',
            activeNicknames: 'sweetheart,dear,baby',
          },
        },
      },
      include: {
        companionProfile: true,
        relationshipPulse: true,
      },
    });

    try {
      await this.createAndSendOtp(cleanEmail, user.displayName, 'REGISTER');
    } catch (emailErr) {
      // Roll back unverified newly created user if OTP delivery failed so user can retry cleanly
      await prisma.user.delete({ where: { id: user.id } }).catch(() => {});
      throw emailErr;
    }

    return {
      requiresVerification: true,
      email: cleanEmail,
      maskedEmail: this.maskEmail(cleanEmail),
      purpose: 'REGISTER',
      message: `Verification code sent to ${this.maskEmail(cleanEmail)}`,
    };
  }

  static async login(dto: LoginDTO) {
    const raw = dto.identifier.trim();
    const cleanPhone = raw.replace(/[\s-]/g, '');

    const user = await prisma.user.findFirst({
      where: {
        OR: [
          { email: raw.toLowerCase() },
          { phoneNumber: cleanPhone },
          { phoneNumber: raw },
        ],
      },
      include: {
        companionProfile: true,
        relationshipPulse: true,
      },
    });

    if (!user) {
      throw new Error('Invalid email/phone or password.');
    }

    const isMatch = await bcrypt.compare(dto.password, user.passwordHash);
    if (!isMatch) {
      throw new Error('Invalid email/phone or password.');
    }

    if (!user.email) {
      throw new Error('This account has no email address linked for OTP verification.');
    }

    if (ENV.REQUIRE_LOGIN_OTP || !user.isEmailVerified) {
      const purpose: OtpPurpose = user.isEmailVerified ? 'LOGIN' : 'REGISTER';
      await this.createAndSendOtp(user.email, user.displayName, purpose);

      return {
        requiresVerification: true,
        email: user.email,
        maskedEmail: this.maskEmail(user.email),
        purpose,
        message: `Verification code sent to ${this.maskEmail(user.email)}`,
      };
    }

    const token = this.issueToken(user.id);
    return {
      requiresVerification: false,
      token,
      user: this.formatUser(user),
    };
  }

  static async verifyOtp(email: string, otp: string) {
    const cleanEmail = email?.toLowerCase().trim() || '';
    const cleanOtp = otp?.trim() || '';

    if (!cleanEmail) {
      throw new Error('Email address is required.');
    }
    if (!/^\d{6}$/.test(cleanOtp)) {
      throw new Error('Please enter a valid 6-digit verification code.');
    }

    const record = await prisma.emailOtp.findFirst({
      where: {
        email: cleanEmail,
        consumedAt: null,
      },
      orderBy: { createdAt: 'desc' },
    });

    if (!record) {
      throw new Error('No active verification code found. Please request a new code.');
    }
    if (record.expiresAt < new Date()) {
      throw new Error('This verification code has expired. Please tap Resend Code.');
    }
    if (record.attempts >= MAX_OTP_ATTEMPTS) {
      throw new Error('Too many incorrect attempts. Please request a new verification code.');
    }

    const isCodeValid = await bcrypt.compare(cleanOtp, record.codeHash);
    if (!isCodeValid) {
      await prisma.emailOtp.update({
        where: { id: record.id },
        data: { attempts: { increment: 1 } },
      });
      const remaining = Math.max(0, MAX_OTP_ATTEMPTS - (record.attempts + 1));
      throw new Error(
        remaining > 0
          ? `Incorrect code. ${remaining} attempt${remaining === 1 ? '' : 's'} remaining.`
          : 'Too many incorrect attempts. Please request a new code.'
      );
    }

    const [, updatedUser] = await prisma.$transaction([
      prisma.emailOtp.update({
        where: { id: record.id },
        data: { consumedAt: new Date() },
      }),
      prisma.user.update({
        where: { email: cleanEmail },
        data: { isEmailVerified: true },
        include: {
          companionProfile: true,
          relationshipPulse: true,
        },
      }),
    ]);

    const token = this.issueToken(updatedUser.id);
    return {
      token,
      user: this.formatUser(updatedUser),
    };
  }

  static async resendOtp(email: string) {
    const cleanEmail = email?.toLowerCase().trim() || '';
    if (!cleanEmail) {
      throw new Error('Email address is required.');
    }

    const user = await prisma.user.findUnique({ where: { email: cleanEmail } });
    if (!user) {
      throw new Error('No account found for this email.');
    }

    const purpose: OtpPurpose = user.isEmailVerified ? 'LOGIN' : 'REGISTER';
    await this.createAndSendOtp(cleanEmail, user.displayName, purpose, true);

    return {
      success: true,
      email: cleanEmail,
      maskedEmail: this.maskEmail(cleanEmail),
      message: `Fresh verification code sent to ${this.maskEmail(cleanEmail)}`,
    };
  }

  static async getMe(userId: string) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      include: {
        companionProfile: true,
        relationshipPulse: true,
      },
    });

    if (!user) throw new Error('User not found.');
    return this.formatUser(user);
  }

  static async updateProfile(
    userId: string,
    data: { displayName?: string; bio?: string; avatarUrl?: string; phoneNumber?: string }
  ) {
    const updateData: any = {};
    if (data.displayName && data.displayName.trim()) {
      updateData.displayName = data.displayName.trim();
    }
    if (data.bio !== undefined) {
      updateData.bio = data.bio.trim();
    }
    if (data.avatarUrl !== undefined) {
      updateData.avatarUrl = data.avatarUrl.trim();
    }
    if (data.phoneNumber !== undefined) {
      const clean = data.phoneNumber.replace(/[\s-]/g, '').trim();
      updateData.phoneNumber = clean.length > 0 ? clean : null;
    }

    const updated = await prisma.user.update({
      where: { id: userId },
      data: updateData,
      include: {
        companionProfile: true,
        relationshipPulse: true,
      },
    });

    return this.formatUser(updated);
  }
}
