<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

/**
 * Membuat tabel store_settings (single-row) untuk informasi toko, WhatsApp, origin ongkir, dan tarif kemasan.
 */
class CreateStoreSettingsTable extends Migration
{
    public function up(): void
    {
        $this->forge->addField([
            'id' => [
                'type'           => 'INT',
                'constraint'     => 11,
                'unsigned'       => true,
                'auto_increment' => true,
            ],
            'nama_toko' => [
                'type'       => 'VARCHAR',
                'constraint' => 120,
            ],
            'alamat_toko' => [
                'type' => 'TEXT',
                'null' => true,
            ],
            'no_whatsapp' => [
                'type'       => 'VARCHAR',
                'constraint' => 25,
            ],
            'origin_city_id' => [
                'type'       => 'INT',
                'constraint' => 11,
                'unsigned'   => true,
                'null'       => true,
            ],
            'origin_subdistrict_id' => [
                'type'       => 'INT',
                'constraint' => 11,
                'unsigned'   => true,
                'null'       => true,
            ],
            'origin_label' => [
                'type'       => 'VARCHAR',
                'constraint' => 150,
                'null'       => true,
            ],
            'biaya_kemasan_protektif' => [
                'type'       => 'INT',
                'constraint' => 11,
                'unsigned'   => true,
                'default'    => 5000,
            ],
            'updated_at' => [
                'type' => 'DATETIME',
                'null' => true,
            ],
        ]);

        $this->forge->addKey('id', true);
        $this->forge->createTable('store_settings');
    }

    public function down(): void
    {
        $this->forge->dropTable('store_settings', true);
    }
}
