<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model untuk tabel store_settings (single-row pengaturan toko Tunas Mekar Jaya).
 */
class StoreSettingModel extends Model
{
    protected $table          = 'store_settings';
    protected $primaryKey     = 'id';
    protected $returnType     = 'array';
    protected $useSoftDeletes = false;
    protected $useTimestamps  = true;
    protected $createdField   = '';
    protected $updatedField   = 'updated_at';

    protected $allowedFields = [
        'nama_toko',
        'alamat_toko',
        'no_whatsapp',
        'origin_city_id',
        'origin_subdistrict_id',
        'origin_label',
        'biaya_kemasan_protektif',
    ];

    protected $validationRules = [
        'nama_toko'               => 'required|max_length[120]',
        'no_whatsapp'             => 'required|max_length[25]',
        'biaya_kemasan_protektif' => 'required|is_natural',
    ];

    /**
     * Mengambil baris pengaturan tunggal toko (id = 1).
     */
    public function getSettings(): ?array
    {
        $row = $this->find(1);

        return is_array($row) ? $row : null;
    }
}
