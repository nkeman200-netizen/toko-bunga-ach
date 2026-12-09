<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model untuk tabel products dengan spesifikasi biologis dan Soft Delete (RULE-12).
 */
class ProductModel extends Model
{
    protected $table          = 'products';
    protected $primaryKey     = 'id';
    protected $returnType     = 'array';
    protected $useSoftDeletes = true;
    protected $useTimestamps  = true;
    protected $deletedField   = 'deleted_at';

    protected $allowedFields = [
        'category_id',
        'nama',
        'slug',
        'deskripsi',
        'harga',
        'stok',
        'berat_gram',
        'ukuran_pot',
        'kondisi_daun',
        'media_tanam',
        'tips_perawatan',
        'butuh_kemasan_protektif',
        'foto_utama',
        'is_active',
    ];

    protected $validationRules = [
        'category_id'             => 'required|is_natural_no_zero',
        'nama'                    => 'required|max_length[150]',
        'slug'                    => 'required|max_length[170]',
        'harga'                   => 'required|is_natural',
        'stok'                    => 'required|is_natural',
        'berat_gram'              => 'required|is_natural_no_zero',
        'butuh_kemasan_protektif' => 'required|in_list[0,1]',
    ];
}
