<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model untuk tabel password_reset_otps (maksimal 1 baris OTP aktif per email).
 */
class PasswordResetOtpModel extends Model
{
    protected $table          = 'password_reset_otps';
    protected $primaryKey     = 'id';
    protected $returnType     = 'array';
    protected $useSoftDeletes = false;
    protected $useTimestamps  = false;

    protected $allowedFields = [
        'email',
        'otp_hash',
        'expires_at',
        'created_at',
    ];

    /**
     * Mengambil data OTP aktif berdasarkan email.
     */
    public function findByEmail(string $email): ?array
    {
        $row = $this->where('email', $email)->first();

        return is_array($row) ? $row : null;
    }

    /**
     * Menyimpan OTP baru atau menimpa OTP lama agar 1 email hanya punya 1 OTP aktif.
     */
    public function upsertOtp(string $email, string $otpHash, string $expiresAt, string $createdAt): void
    {
        $existing = $this->findByEmail($email);

        if ($existing !== null) {
            $this->update($existing['id'], [
                'otp_hash'   => $otpHash,
                'expires_at' => $expiresAt,
                'created_at' => $createdAt,
            ]);

            return;
        }

        $this->insert([
            'email'      => $email,
            'otp_hash'   => $otpHash,
            'expires_at' => $expiresAt,
            'created_at' => $createdAt,
        ]);
    }

    /**
     * Menghapus OTP milik email setelah reset sandi berhasil.
     */
    public function deleteByEmail(string $email): void
    {
        $this->where('email', $email)->delete();
    }
}
