import nodemailer from 'nodemailer';
import { ENV } from '../../config/env.js';

export type OtpPurpose = 'REGISTER' | 'LOGIN';

export class EmailService {
  /**
   * Checks whether either Resend or SMTP credentials are configured.
   */
  static isConfigured(): boolean {
    return Boolean(
      (ENV.RESEND_API_KEY && ENV.RESEND_API_KEY.trim().length > 5) ||
        (ENV.SMTP_USER && ENV.SMTP_USER.trim().length > 0 && ENV.SMTP_PASS && ENV.SMTP_PASS.trim().length > 0)
    );
  }

  /**
   * Sends a 6-digit verification OTP email using Resend API or Nodemailer SMTP.
   */
  static async sendOtpEmail(
    toEmail: string,
    otp: string,
    displayName: string,
    purpose: OtpPurpose
  ): Promise<void> {
    const isRegister = purpose === 'REGISTER';
    const subject = isRegister
      ? `✨ ${otp} is your Soulm8 verification code`
      : `🔐 ${otp} — Your Soulm8 login verification code`;

    const html = this.buildOtpHtmlTemplate(displayName, otp, purpose);
    const text = `Hi ${displayName},\n\nYour Soulm8 Sanctuary ${
      isRegister ? 'account verification' : 'login verification'
    } code is: ${otp}\n\nThis code expires in 10 minutes. Never share it with anyone.\n\nWith warmth,\nSoulm8 Sanctuary`;

    // 1. Prefer Resend REST API (ideal for serverless Vercel)
    if (ENV.RESEND_API_KEY && ENV.RESEND_API_KEY.trim().length > 5) {
      const response = await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${ENV.RESEND_API_KEY.trim()}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          from: ENV.EMAIL_FROM,
          to: [toEmail],
          subject,
          html,
          text,
        }),
      });

      if (!response.ok) {
        const errBody = await response.text();
        let friendlyMessage = errBody;
        try {
          const parsed = JSON.parse(errBody);
          if (parsed?.message) friendlyMessage = parsed.message;
        } catch (_) {}
        throw new Error(`Email delivery failed: ${friendlyMessage}`);
      }
      return;
    }

    // 2. Fallback to Nodemailer SMTP (Gmail App Password or custom SMTP)
    if (ENV.SMTP_USER && ENV.SMTP_PASS) {
      const transporter = nodemailer.createTransport({
        host: ENV.SMTP_HOST,
        port: ENV.SMTP_PORT,
        secure: ENV.SMTP_PORT === 465,
        auth: {
          user: ENV.SMTP_USER.trim(),
          pass: ENV.SMTP_PASS.trim(),
        },
      });

      await transporter.sendMail({
        from: `"Soulm8 Sanctuary 💖" <${ENV.SMTP_USER.trim()}>`,
        to: toEmail,
        subject,
        html,
        text,
      });
      return;
    }

    throw new Error(
      'Email OTP service is not configured yet. Please add SMTP_USER & SMTP_PASS (Gmail App Password) or RESEND_API_KEY in server environment variables.'
    );
  }

  private static buildOtpHtmlTemplate(
    displayName: string,
    otp: string,
    purpose: OtpPurpose
  ): string {
    const headline =
      purpose === 'REGISTER' ? 'Verify Your Sanctuary Account' : 'Confirm Your Login';
    const subtext =
      purpose === 'REGISTER'
        ? `Welcome to Soulm8, ${this.escapeHtml(displayName)}! Use this verification code to unlock your private sanctuary.`
        : `Hi ${this.escapeHtml(displayName)}, enter this security code to confirm it's you signing into Soulm8.`;

    return `
      <!DOCTYPE html>
      <html>
        <body style="margin:0;padding:24px;background-color:#0F0817;font-family:'Segoe UI',Arial,sans-serif;color:#FFF0F5;">
          <div style="max-width:480px;margin:0 auto;background:linear-gradient(145deg,#26143A,#140A1E);border:1px solid rgba(255,42,109,0.35);border-radius:24px;padding:32px;text-align:center;">
            <div style="width:64px;height:64px;margin:0 auto 16px;border-radius:50%;background:linear-gradient(135deg,#FF0844,#FF4E50);line-height:64px;font-size:28px;">💖</div>
            <h1 style="margin:0 0 8px;font-size:22px;color:#FFF0F5;">${headline}</h1>
            <p style="margin:0 0 24px;font-size:14px;line-height:1.5;color:#AEA5BA;">${subtext}</p>
            <div style="background:rgba(255,255,255,0.06);border:1px solid rgba(255,138,122,0.4);border-radius:16px;padding:20px;margin:0 auto 24px;">
              <div style="font-size:11px;letter-spacing:2px;text-transform:uppercase;color:#FF8A7A;margin-bottom:8px;">One-Time Verification Code</div>
              <div style="font-size:34px;font-weight:700;letter-spacing:8px;color:#FFFFFF;">${otp}</div>
            </div>
            <p style="margin:0;font-size:12px;color:#AEA5BA;">
              This code expires in <strong>10 minutes</strong>. If you didn't request this, you can safely ignore this email.
            </p>
          </div>
        </body>
      </html>
    `;
  }

  private static escapeHtml(text: string): string {
    return text
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }
}
