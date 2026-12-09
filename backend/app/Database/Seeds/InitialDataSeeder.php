<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

/**
 * Seeder awal Tunas Mekar Jaya (pola Skip if Exists agar aman dijalankan berulang).
 */
class InitialDataSeeder extends Seeder
{
    private const DEFAULT_TEST_PASSWORD = 'password123';

    public function run(): void
    {
        $this->seedUsers();
        $categoryMap = $this->seedCategories();
        $this->seedProducts($categoryMap);
        $this->seedStoreSettings();
    }

    private function seedUsers(): void
    {
        $now          = date('Y-m-d H:i:s');
        $passwordHash = password_hash(self::DEFAULT_TEST_PASSWORD, PASSWORD_DEFAULT);

        $users = [
            [
                'nama'          => 'Pak Hendra (Owner)',
                'email'         => 'owner@tunasmekarjaya.test',
                'no_hp'         => '081234567890',
                'password_hash' => $passwordHash,
                'role'          => 'owner',
                'is_active'     => 1,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
            [
                'nama'          => 'Dimas (Staff Toko)',
                'email'         => 'staff@tunasmekarjaya.test',
                'no_hp'         => '081234567891',
                'password_hash' => $passwordHash,
                'role'          => 'staff',
                'is_active'     => 1,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
            [
                'nama'          => 'Rina Pembeli',
                'email'         => 'rina@tunasmekarjaya.test',
                'no_hp'         => '081234567892',
                'password_hash' => $passwordHash,
                'role'          => 'customer',
                'is_active'     => 1,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
        ];

        $builder = $this->db->table('users');

        foreach ($users as $user) {
            $exists = $builder->where('email', $user['email'])->countAllResults();
            if ($exists === 0) {
                $builder->insert($user);
            }
        }
    }

    /**
     * Menyisipkan 4 kategori awal dan mengembalikan peta [slug => id].
     *
     * @return array<string, int>
     */
    private function seedCategories(): array
    {
        $now = date('Y-m-d H:i:s');

        $categories = [
            [
                'nama'       => 'Tanaman Hias Daun',
                'slug'       => 'tanaman-hias-daun',
                'deskripsi'  => 'Koleksi tanaman daun indoor dan semi-outdoor siap pajang.',
                'is_active'  => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'nama'       => 'Bunga Potong',
                'slug'       => 'bunga-potong',
                'deskripsi'  => 'Bunga potong segar pilihan untuk buket dan dekorasi.',
                'is_active'  => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'nama'       => 'Bibit Tanaman',
                'slug'       => 'bibit-tanaman',
                'deskripsi'  => 'Bibit tanaman berbunga dan vegetatif berakar sehat.',
                'is_active'  => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'nama'       => 'Media Tanam & Pot',
                'slug'       => 'media-tanam-pot',
                'deskripsi'  => 'Perlengkapan berkebun seperti pot terakota dan media tanam siap pakai.',
                'is_active'  => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ];

        $builder = $this->db->table('categories');
        $map     = [];

        foreach ($categories as $category) {
            $existing = $builder->where('slug', $category['slug'])->get()->getRowArray();
            if ($existing === null) {
                $builder->insert($category);
                $map[$category['slug']] = (int) $this->db->insertID();
            } else {
                $map[$category['slug']] = (int) $existing['id'];
            }
        }

        return $map;
    }

    /**
     * Menyisipkan 6 produk contoh (4 tanaman protektif & 2 perlengkapan non-protektif).
     *
     * @param array<string, int> $categoryMap
     */
    private function seedProducts(array $categoryMap): void
    {
        $now = date('Y-m-d H:i:s');

        $products = [
            [
                'category_id'             => $categoryMap['tanaman-hias-daun'],
                'nama'                    => 'Monstera Deliciosa',
                'slug'                    => 'monstera-deliciosa',
                'deskripsi'               => 'Tanaman hias daun tropis berlubang ikonik, cocok untuk sudut ruangan terang.',
                'harga'                   => 145000,
                'stok'                    => 12,
                'berat_gram'              => 1800,
                'ukuran_pot'              => 'Pot 20 cm',
                'kondisi_daun'            => '5–7 daun sehat, pecah sempurna',
                'media_tanam'             => 'Sekam bakar & cocopeat',
                'tips_perawatan'          => 'Siram 2–3 kali seminggu saat media atas mengering; hindari matahari terik langsung.',
                'butuh_kemasan_protektif' => 1,
                'foto_utama'              => null,
                'is_active'               => 1,
                'created_at'              => $now,
                'updated_at'              => $now,
            ],
            [
                'category_id'             => $categoryMap['tanaman-hias-daun'],
                'nama'                    => 'Calathea Orbifolia',
                'slug'                    => 'calathea-orbifolia',
                'deskripsi'               => 'Tanaman daun lebar bergaris perak lembut dengan karakter rimbun indoor.',
                'harga'                   => 95000,
                'stok'                    => 8,
                'berat_gram'              => 1200,
                'ukuran_pot'              => 'Pot 17 cm',
                'kondisi_daun'            => 'Rimbun bebas bercak kering',
                'media_tanam'             => 'Sekam mentah fermentasi & humus',
                'tips_perawatan'          => 'Jaga kelembapan udara dan letakkan di area teduh dengan cahaya tidak langsung.',
                'butuh_kemasan_protektif' => 1,
                'foto_utama'              => null,
                'is_active'               => 1,
                'created_at'              => $now,
                'updated_at'              => $now,
            ],
            [
                'category_id'             => $categoryMap['bunga-potong'],
                'nama'                    => 'Buket Mawar Merah Segar (10 Tangkai)',
                'slug'                    => 'buket-mawar-merah-segar',
                'deskripsi'               => 'Mawar merah potong panen pagi dengan tangkai kokoh dan kelopak mekar sebagian.',
                'harga'                   => 120000,
                'stok'                    => 15,
                'berat_gram'              => 700,
                'ukuran_pot'              => 'Tanpa pot (ikat segar)',
                'kondisi_daun'            => 'Batang segar berdaun hijau tua',
                'media_tanam'             => 'Kapas lembap pelindung tangkai',
                'tips_perawatan'          => 'Potong miring pangkal tangkai 1 cm lalu rendam dalam air bersih di suhu sejuk.',
                'butuh_kemasan_protektif' => 1,
                'foto_utama'              => null,
                'is_active'               => 1,
                'created_at'              => $now,
                'updated_at'              => $now,
            ],
            [
                'category_id'             => $categoryMap['bibit-tanaman'],
                'nama'                    => 'Bibit Melati Putih Berbunga',
                'slug'                    => 'bibit-melati-putih',
                'deskripsi'               => 'Bibit melati harum lokal siap tanam dengan perakaran kuat dan tunas aktif.',
                'harga'                   => 35000,
                'stok'                    => 25,
                'berat_gram'              => 650,
                'ukuran_pot'              => 'Polybag 15 cm',
                'kondisi_daun'            => 'Hijau segar, 2–3 kuncup bunga',
                'media_tanam'             => 'Tanah kebun & kompos',
                'tips_perawatan'          => 'Butuh sinar matahari pagi minimal 4 jam; siram rutin tiap pagi.',
                'butuh_kemasan_protektif' => 1,
                'foto_utama'              => null,
                'is_active'               => 1,
                'created_at'              => $now,
                'updated_at'              => $now,
            ],
            [
                'category_id'             => $categoryMap['media-tanam-pot'],
                'nama'                    => 'Pot Terakota Polos',
                'slug'                    => 'pot-terakota-polos-20cm',
                'deskripsi'               => 'Pot tanah liat berpori dengan lubang drainase untuk sirkulasi akar optimal.',
                'harga'                   => 35000,
                'stok'                    => 12,
                'berat_gram'              => 1500,
                'ukuran_pot'              => 'Diameter 20 cm',
                'kondisi_daun'            => 'Non-tanaman',
                'media_tanam'             => 'Non-tanaman',
                'tips_perawatan'          => 'Bilas air bersih sebelum digunakan untuk mengurangi penyerapan air awal.',
                'butuh_kemasan_protektif' => 0,
                'foto_utama'              => null,
                'is_active'               => 1,
                'created_at'              => $now,
                'updated_at'              => $now,
            ],
            [
                'category_id'             => $categoryMap['media-tanam-pot'],
                'nama'                    => 'Media Tanam Sekam Bakar 2 kg',
                'slug'                    => 'media-tanam-sekam-bakar-2kg',
                'deskripsi'               => 'Media tanam poros siap pakai campuran sekam bakar, cocopeat, dan pupuk kandang steril.',
                'harga'                   => 22000,
                'stok'                    => 30,
                'berat_gram'              => 2000,
                'ukuran_pot'              => 'Kemasan karung 2 kg',
                'kondisi_daun'            => 'Non-tanaman',
                'media_tanam'             => 'Sekam bakar + cocopeat + kompos',
                'tips_perawatan'          => 'Simpan kemasan tertutup rapat di tempat teduh dan kering.',
                'butuh_kemasan_protektif' => 0,
                'foto_utama'              => null,
                'is_active'               => 1,
                'created_at'              => $now,
                'updated_at'              => $now,
            ],
        ];

        $builder = $this->db->table('products');

        foreach ($products as $product) {
            $exists = $builder->where('slug', $product['slug'])->countAllResults();
            if ($exists === 0) {
                $builder->insert($product);
            }
        }
    }

    private function seedStoreSettings(): void
    {
        $builder = $this->db->table('store_settings');
        $exists  = $builder->where('id', 1)->countAllResults();

        if ($exists > 0) {
            return;
        }

        $builder->insert([
            'id'                      => 1,
            'nama_toko'               => 'Tunas Mekar Jaya',
            'alamat_toko'             => 'Jl. Dr. Soetomo No. 15, Cilacap Selatan, Jawa Tengah',
            'no_whatsapp'             => '6281234567890',
            'origin_city_id'          => null,
            'origin_subdistrict_id'   => null,
            'origin_label'            => 'Cilacap (Belum Dikalibrasi Owner)',
            'biaya_kemasan_protektif' => 5000,
            'updated_at'              => date('Y-m-d H:i:s'),
        ]);
    }
}
