<?php

use App\Database\Seeds\InitialDataSeeder;
use App\Models\CategoryModel;
use App\Models\ProductModel;
use App\Models\StoreSettingModel;
use App\Models\UserModel;
use App\Models\UserTokenModel;
use CodeIgniter\Test\CIUnitTestCase;
use CodeIgniter\Test\DatabaseTestTrait;

/**
 * Verifikasi skema 5 tabel inti, 5 Model CI4, dan seeder awal anti-duplikat (Issue #1).
 *
 * @internal
 */
final class CoreSchemaAndSeederTest extends CIUnitTestCase
{
    use DatabaseTestTrait;

    protected $namespace = 'App';
    protected $seed      = InitialDataSeeder::class;

    public function testUsesMySqliDriverAndCreatesAllFiveCoreTablesWithExpectedColumns(): void
    {
        $this->assertSame('MySQLi', $this->db->DBDriver);

        foreach (['users', 'user_tokens', 'categories', 'products', 'store_settings'] as $table) {
            $this->assertTrue($this->db->tableExists($table), "Tabel {$table} wajib terbentuk.");
        }

        $this->assertTrue($this->db->fieldExists('role', 'users'));
        $this->assertTrue($this->db->fieldExists('password_hash', 'users'));
        $this->assertTrue($this->db->fieldExists('token', 'user_tokens'));
        $this->assertTrue($this->db->fieldExists('slug', 'categories'));
        $this->assertTrue($this->db->fieldExists('berat_gram', 'products'));
        $this->assertTrue($this->db->fieldExists('butuh_kemasan_protektif', 'products'));
        $this->assertTrue($this->db->fieldExists('deleted_at', 'products'));
        $this->assertTrue($this->db->fieldExists('biaya_kemasan_protektif', 'store_settings'));

        $roleColumn = $this->db->query("SHOW COLUMNS FROM users LIKE 'role'")->getRowArray();
        $this->assertNotNull($roleColumn);
        $this->assertStringContainsString("enum('customer','staff','owner')", strtolower((string) $roleColumn['Type']));
    }

    public function testInitialDataSeederPopulatesDataAndIsIdempotent(): void
    {
        $userModel         = new UserModel();
        $categoryModel     = new CategoryModel();
        $productModel      = new ProductModel();
        $storeSettingModel = new StoreSettingModel();

        $this->assertCount(3, $userModel->findAll());
        $this->assertCount(4, $categoryModel->findAll());
        $this->assertCount(6, $productModel->findAll());
        $this->assertCount(1, $storeSettingModel->findAll());

        // Pastikan ada campuran produk protektif (1) dan non-tanaman (0), serta berat > 0
        $protectiveCount    = $productModel->where('butuh_kemasan_protektif', 1)->countAllResults();
        $nonProtectiveCount = $productModel->where('butuh_kemasan_protektif', 0)->countAllResults();
        $this->assertGreaterThan(0, $protectiveCount);
        $this->assertGreaterThan(0, $nonProtectiveCount);

        foreach ($productModel->findAll() as $product) {
            $this->assertIsArray($product);
            $this->assertGreaterThan(0, (int) $product['berat_gram']);
        }

        // Jalankan seeder kedua kalinya -> jumlah baris tidak boleh bertambah
        $this->seed(InitialDataSeeder::class);

        $this->assertCount(3, $userModel->findAll());
        $this->assertCount(4, $categoryModel->findAll());
        $this->assertCount(6, $productModel->findAll());
        $this->assertCount(1, $storeSettingModel->findAll());
    }

    public function testUserPasswordsAreHashedAndUserModelSanitizesOutput(): void
    {
        $userModel = new UserModel();
        $owner     = $userModel->findByEmail('owner@tunasmekarjaya.test');

        $this->assertIsArray($owner);
        $this->assertSame('owner', $owner['role']);
        $this->assertNotSame('password123', $owner['password_hash']);
        $this->assertTrue(password_verify('password123', (string) $owner['password_hash']));

        $safeOwner = $userModel->findSafeById((int) $owner['id']);
        $this->assertIsArray($safeOwner);
        $this->assertArrayNotHasKey('password_hash', $safeOwner);
        $this->assertSame('owner@tunasmekarjaya.test', $safeOwner['email']);
    }

    public function testUniqueConstraintsAndForeignKeysEnforced(): void
    {
        $userModel     = new UserModel();
        $tokenModel    = new UserTokenModel();
        $categoryModel = new CategoryModel();
        $productModel  = new ProductModel();

        $owner    = $userModel->findByEmail('owner@tunasmekarjaya.test');
        $category = $categoryModel->first();
        $product  = $productModel->first();

        $this->assertIsArray($owner);
        $this->assertIsArray($category);
        $this->assertIsArray($product);

        // 1. Duplikasi email ditolak DB
        $emailDuplicateRejected = false;
        try {
            $this->db->table('users')->insert([
                'nama'          => 'Duplikat',
                'email'         => 'owner@tunasmekarjaya.test',
                'password_hash' => password_hash('rahasia123', PASSWORD_DEFAULT),
                'role'          => 'customer',
                'is_active'     => 1,
            ]);
        } catch (Throwable) {
            $emailDuplicateRejected = true;
        }
        $this->assertTrue($emailDuplicateRejected, 'Email duplikat harus ditolak constraint UNIQUE.');

        // 2. Duplikasi token ditolak & ON DELETE CASCADE membersihkan token saat user dihapus
        $tokenValue = bin2hex(random_bytes(32));
        $tokenModel->insert([
            'user_id'    => (int) $owner['id'],
            'token'      => $tokenValue,
            'expires_at' => date('Y-m-d H:i:s', strtotime('+7 days')),
            'created_at' => date('Y-m-d H:i:s'),
        ]);

        $tokenDuplicateRejected = false;
        try {
            $this->db->table('user_tokens')->insert([
                'user_id'    => (int) $owner['id'],
                'token'      => $tokenValue,
                'created_at' => date('Y-m-d H:i:s'),
            ]);
        } catch (Throwable) {
            $tokenDuplicateRejected = true;
        }
        $this->assertTrue($tokenDuplicateRejected, 'Token duplikat harus ditolak constraint UNIQUE.');

        // 3. Duplikasi slug produk ditolak DB
        $slugDuplicateRejected = false;
        try {
            $this->db->table('products')->insert([
                'category_id'             => (int) $category['id'],
                'nama'                    => 'Produk Kembar',
                'slug'                    => $product['slug'],
                'harga'                   => 10000,
                'stok'                    => 5,
                'berat_gram'              => 500,
                'butuh_kemasan_protektif' => 1,
                'is_active'               => 1,
            ]);
        } catch (Throwable) {
            $slugDuplicateRejected = true;
        }
        $this->assertTrue($slugDuplicateRejected, 'Slug produk duplikat harus ditolak constraint UNIQUE.');

        // 4. Menghapus kategori yang masih dipakai produk ditolak (ON DELETE RESTRICT)
        $categoryDeleteBlocked = false;
        try {
            $this->db->table('categories')->where('id', (int) $category['id'])->delete();
        } catch (Throwable) {
            $categoryDeleteBlocked = true;
        }
        $this->assertTrue($categoryDeleteBlocked, 'Kategori yang masih memiliki produk wajib ditolak (ON DELETE RESTRICT).');

        // 5. Menghapus user ikut menghapus token (ON DELETE CASCADE)
        $this->db->table('users')->where('id', (int) $owner['id'])->delete();
        $remainingTokens = $tokenModel->where('user_id', (int) $owner['id'])->findAll();
        $this->assertCount(0, $remainingTokens);
    }

    public function testProductModelSoftDeleteHidesFromNormalFindAndKeepsRow(): void
    {
        $productModel = new ProductModel();
        $product      = $productModel->first();

        $this->assertIsArray($product);
        $productModel->delete((int) $product['id']);

        $this->assertNull($productModel->find((int) $product['id']));

        $rawRow = $productModel->withDeleted()->find((int) $product['id']);
        $this->assertIsArray($rawRow);
        $this->assertNotNull($rawRow['deleted_at']);
    }

    public function testMigrationsCanRollbackCleanlyAndReapply(): void
    {
        $this->migrations->setNamespace('App');
        $this->migrations->regress(0, 'tests');

        foreach (['users', 'user_tokens', 'categories', 'products', 'store_settings'] as $table) {
            $this->assertFalse($this->db->tableExists($table), "Tabel {$table} harus terhapus saat rollback.");
        }

        $this->migrations->latest('tests');

        foreach (['users', 'user_tokens', 'categories', 'products', 'store_settings'] as $table) {
            $this->assertTrue($this->db->tableExists($table), "Tabel {$table} harus terbentuk lagi setelah migrate.");
        }
    }
}
