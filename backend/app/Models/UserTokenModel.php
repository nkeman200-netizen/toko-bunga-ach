<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model untuk tabel user_tokens (autentikasi token acak DB).
 */
class UserTokenModel extends Model
{
    protected $table          = 'user_tokens';
    protected $primaryKey     = 'id';
    protected $returnType     = 'array';
    protected $useSoftDeletes = false;
    protected $useTimestamps  = true;
    protected $createdField   = 'created_at';
    protected $updatedField   = '';

    protected $allowedFields = [
        'user_id',
        'token',
        'expires_at',
    ];

    protected $validationRules = [
        'user_id' => 'required|is_natural_no_zero',
        'token'   => 'required|exact_length[64]',
    ];

    /**
     * Membuat token acak 64 karakter hex untuk sesi user dengan batas berlaku tertentu.
     *
     * @return array{token: string, expires_at: string}
     */
    public function issueToken(int $userId, int $ttlDays = 30): array
    {
        $token     = bin2hex(random_bytes(32));
        $expiresAt = date('Y-m-d H:i:s', strtotime("+{$ttlDays} days"));

        $this->insert([
            'user_id'    => $userId,
            'token'      => $token,
            'expires_at' => $expiresAt,
        ]);

        return [
            'token'      => $token,
            'expires_at' => $expiresAt,
        ];
    }

    /**
     * Mencari token yang valid dan belum melewati expires_at.
     */
    public function findActiveToken(string $token): ?array
    {
        if (strlen($token) !== 64) {
            return null;
        }

        $row = $this->where('token', $token)->first();
        if (! is_array($row)) {
            return null;
        }

        if (! empty($row['expires_at']) && strtotime((string) $row['expires_at']) < time()) {
            return null;
        }

        return $row;
    }

    /**
     * Menghapus satu token spesifik (dipakai saat Logout).
     */
    public function deleteByToken(string $token): void
    {
        $this->where('token', $token)->delete();
    }

    /**
     * Menghapus seluruh token milik user (dipakai saat Reset Kata Sandi).
     */
    public function deleteAllForUser(int $userId): void
    {
        $this->where('user_id', $userId)->delete();
    }

    /**
     * Menghapus seluruh token milik user kecuali token perangkat pemanggil saat ini.
     */
    public function deleteOtherTokensForUser(int $userId, string $currentToken): void
    {
        $this->where('user_id', $userId)
            ->where('token !=', $currentToken)
            ->delete();
    }
}
