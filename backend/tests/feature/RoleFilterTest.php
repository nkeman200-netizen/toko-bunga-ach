<?php

use App\Database\Seeds\InitialDataSeeder;
use CodeIgniter\Test\CIUnitTestCase;
use CodeIgniter\Test\DatabaseTestTrait;
use CodeIgniter\Test\FeatureTestTrait;

/**
 * Pengujian isolasi AuthFilter (401) & RoleFilter (403) untuk Guest, Customer, Staff, Owner (Issue #5).
 *
 * @internal
 */
final class RoleFilterTest extends CIUnitTestCase
{
    use DatabaseTestTrait;
    use FeatureTestTrait;

    protected $namespace = 'App';
    protected $seed      = InitialDataSeeder::class;

    private function loginAndGetToken(string $email): string
    {
        $res = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => $email,
            'password' => 'password123',
        ]);
        $res->assertStatus(200);

        return (string) json_decode($res->getJSON(), true)['data']['token'];
    }

    public function testGuestIsRejectedWith401OnProtectedRoutes(): void
    {
        $this->get('/api/auth/me')->assertStatus(401);
        $this->get('/api/admin/access-check/operational')->assertStatus(401);
        $this->get('/api/admin/access-check/owner')->assertStatus(401);
    }

    public function testRoleFilterEnforcesCustomerStaffAndOwnerBoundariesWithoutContextLeak(): void
    {
        $ownerToken    = $this->loginAndGetToken('owner@tunasmekarjaya.test');
        $staffToken    = $this->loginAndGetToken('staff@tunasmekarjaya.test');
        $customerToken = $this->loginAndGetToken('rina@tunasmekarjaya.test');

        // 1. Owner boleh masuk kedua rute admin
        $this->withHeaders(['Authorization' => 'Bearer ' . $ownerToken])
            ->get('/api/admin/access-check/operational')
            ->assertStatus(200);
        $this->withHeaders(['Authorization' => 'Bearer ' . $ownerToken])
            ->get('/api/admin/access-check/owner')
            ->assertStatus(200);

        // 2. Staff boleh operasional, tetapi DITOLAK 403 di rute Owner (cek tidak bocor dari request Owner sebelumnya)
        $this->withHeaders(['Authorization' => 'Bearer ' . $staffToken])
            ->get('/api/admin/access-check/operational')
            ->assertStatus(200);
        $this->withHeaders(['Authorization' => 'Bearer ' . $staffToken])
            ->get('/api/admin/access-check/owner')
            ->assertStatus(403);

        // 3. Customer DITOLAK 403 di semua rute admin
        $this->withHeaders(['Authorization' => 'Bearer ' . $customerToken])
            ->get('/api/admin/access-check/operational')
            ->assertStatus(403);
        $this->withHeaders(['Authorization' => 'Bearer ' . $customerToken])
            ->get('/api/admin/access-check/owner')
            ->assertStatus(403);

        // 4. Guest setelah serangkaian request login tetap ditolak 401 (AuthContext::clear() bekerja)
        $this->withHeaders([])->get('/api/auth/me')->assertStatus(401);
    }

    public function testExpiredTokenAndDeactivatedUserRejectedWith401(): void
    {
        $staffToken = $this->loginAndGetToken('staff@tunasmekarjaya.test');

        // Simulasikan token kedaluwarsa di DB
        $this->db->table('user_tokens')
            ->where('token', $staffToken)
            ->update(['expires_at' => date('Y-m-d H:i:s', strtotime('-1 hour'))]);

        $this->withHeaders(['Authorization' => 'Bearer ' . $staffToken])
            ->get('/api/auth/me')
            ->assertStatus(401);

        // Token baru, lalu user dinonaktifkan oleh Owner
        $ownerToken = $this->loginAndGetToken('owner@tunasmekarjaya.test');
        $this->db->table('users')
            ->where('email', 'owner@tunasmekarjaya.test')
            ->update(['is_active' => 0]);

        $this->withHeaders(['Authorization' => 'Bearer ' . $ownerToken])
            ->get('/api/admin/access-check/owner')
            ->assertStatus(401);
    }
}
