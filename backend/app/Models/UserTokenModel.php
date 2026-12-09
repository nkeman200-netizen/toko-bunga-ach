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
}
