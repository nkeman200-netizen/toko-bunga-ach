<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model untuk tabel users beserta helper sanitasi agar password_hash tidak bocor ke respons API.
 */
class UserModel extends Model
{
    protected $table          = 'users';
    protected $primaryKey     = 'id';
    protected $returnType     = 'array';
    protected $useSoftDeletes = false;
    protected $useTimestamps  = true;

    protected $allowedFields = [
        'nama',
        'email',
        'no_hp',
        'password_hash',
        'role',
        'is_active',
    ];

    protected $validationRules = [
        'nama'          => 'required|max_length[100]',
        'email'         => 'required|valid_email|max_length[120]',
        'password_hash' => 'required|max_length[255]',
        'role'          => 'required|in_list[customer,staff,owner]',
    ];

    /**
     * Membuang field password_hash sebelum data user dikirim ke respons API.
     */
    public function sanitizeUser(array $user): array
    {
        unset($user['password_hash']);

        return $user;
    }

    /**
     * Mengambil data user berdasarkan ID tanpa menyertakan password_hash.
     */
    public function findSafeById(int $id): ?array
    {
        $user = $this->find($id);

        if (! is_array($user)) {
            return null;
        }

        return $this->sanitizeUser($user);
    }

    /**
     * Mengambil data user lengkap (termasuk password_hash) khusus untuk proses autentikasi internal.
     */
    public function findByEmail(string $email): ?array
    {
        $user = $this->where('email', $email)->first();

        return is_array($user) ? $user : null;
    }
}
