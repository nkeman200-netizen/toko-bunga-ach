<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model untuk tabel categories (kategori tanaman & perlengkapan berkebun).
 */
class CategoryModel extends Model
{
    protected $table          = 'categories';
    protected $primaryKey     = 'id';
    protected $returnType     = 'array';
    protected $useSoftDeletes = false;
    protected $useTimestamps  = true;

    protected $allowedFields = [
        'nama',
        'slug',
        'deskripsi',
        'is_active',
    ];

    protected $validationRules = [
        'nama' => 'required|max_length[100]',
        'slug' => 'required|max_length[120]',
    ];
}
