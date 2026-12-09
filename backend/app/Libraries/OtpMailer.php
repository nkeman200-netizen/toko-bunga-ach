<?php

namespace App\Libraries;

use Config\Services;

/**
 * Pembungkus tipis Services::email() CI4 untuk mengirim kode OTP reset kata sandi.
 */
class OtpMailer
{
    /**
     * Mengirim kode OTP 6 digit ke email pengguna memakai konfigurasi SMTP .env.
     */
    public function sendPasswordResetOtp(string $recipientEmail, string $recipientName, string $otpCode, int $ttlMinutes): bool
    {
        $emailConfig = config('Email');
        // Memakai shared instance Services::email() agar Services::injectMock('email', ...) di PHPUnit aktif otomatis.
        $email = Services::email();

        $fromEmail = $emailConfig->fromEmail !== '' ? $emailConfig->fromEmail : 'no-reply@tunasmekarjaya.local';
        $fromName  = $emailConfig->fromName !== '' ? $emailConfig->fromName : 'Tunas Mekar Jaya';

        $email->setFrom($fromEmail, $fromName);
        $email->setTo($recipientEmail);
        $email->setSubject('Kode OTP Atur Ulang Kata Sandi - Tunas Mekar Jaya');
        $email->setMessage(
            "Halo {$recipientName},\n\n"
            . "Kode OTP Anda untuk mengatur ulang kata sandi adalah: {$otpCode}\n"
            . "Kode ini berlaku selama {$ttlMinutes} menit.\n\n"
            . "Jika Anda tidak meminta pengaturan ulang kata sandi, abaikan email ini."
        );

        return (bool) $email->send();
    }
}
