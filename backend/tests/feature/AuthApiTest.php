<?php

use App\Database\Seeds\InitialDataSeeder;
use Config\Services;
use CodeIgniter\Test\CIUnitTestCase;
use CodeIgniter\Test\DatabaseTestTrait;
use CodeIgniter\Test\FeatureTestTrait;
use Tests\Support\MockEmail;

/**
 * Pengujian kontrak endpoint Auth REST API & siklus OTP/Token DB (Issue #5).
 *
 * @internal
 */
final class AuthApiTest extends CIUnitTestCase
{
    use DatabaseTestTrait;
    use FeatureTestTrait;

    protected $namespace = 'App';
    protected $seed      = InitialDataSeeder::class;

    private MockEmail $mockEmail;

    protected function setUp(): void
    {
        parent::setUp();
        $this->mockEmail = new MockEmail();
        Services::injectMock('email', $this->mockEmail);
    }

    protected function tearDown(): void
    {
        Services::resetSingle('email');
        parent::tearDown();
    }

    public function testRegisterForcesCustomerRoleAndSanitizesPasswordHash(): void
    {
        $result = $this->withBodyFormat('json')->post('/api/auth/register', [
            'nama'     => 'Sari Kusuma',
            'email'    => 'sari.baru@tunasmekarjaya.test',
            'password' => 'password123',
            'role'     => 'owner', // Upaya spoofing harus diabaikan server
        ]);

        $result->assertStatus(201);
        $json = json_decode($result->getJSON(), true);

        $this->assertTrue($json['success']);
        $this->assertSame('customer', $json['data']['user']['role']);
        $this->assertSame(1, (int) $json['data']['user']['is_active']);
        $this->assertArrayNotHasKey('password_hash', $json['data']['user']);
        $this->assertSame(64, strlen((string) $json['data']['token']));
    }

    public function testRegisterRejectsDuplicateEmailAndShortPassword(): void
    {
        $result = $this->withBodyFormat('json')->post('/api/auth/register', [
            'nama'     => 'Rina Duplikat',
            'email'    => 'rina@tunasmekarjaya.test',
            'password' => '1234',
        ]);

        $result->assertStatus(422);
        $json = json_decode($result->getJSON(), true);

        $this->assertFalse($json['success']);
        $this->assertArrayHasKey('email', $json['errors']);
        $this->assertArrayHasKey('password', $json['errors']);
    }

    public function testLoginMeLogoutAndInactiveAccountHandling(): void
    {
        // 1. Login salah kata sandi -> 401
        $badLogin = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'rina@tunasmekarjaya.test',
            'password' => 'salah1234',
        ]);
        $badLogin->assertStatus(401);

        // 2. Login benar -> 200 + token
        $login = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'rina@tunasmekarjaya.test',
            'password' => 'password123',
        ]);
        $login->assertStatus(200);
        $loginJson = json_decode($login->getJSON(), true);
        $token     = $loginJson['data']['token'];
        $this->assertArrayNotHasKey('password_hash', $loginJson['data']['user']);

        // 3. GET /api/auth/me -> 200
        $me = $this->withHeaders(['Authorization' => 'Bearer ' . $token])->get('/api/auth/me');
        $me->assertStatus(200);
        $meJson = json_decode($me->getJSON(), true);
        $this->assertSame('rina@tunasmekarjaya.test', $meJson['data']['user']['email']);
        $this->assertArrayNotHasKey('password_hash', $meJson['data']['user']);

        // 4. Logout -> menghapus token di DB, akses /me berikutnya ditolak 401
        $logout = $this->withHeaders(['Authorization' => 'Bearer ' . $token])->post('/api/auth/logout');
        $logout->assertStatus(200);

        $meAfterLogout = $this->withHeaders(['Authorization' => 'Bearer ' . $token])->get('/api/auth/me');
        $meAfterLogout->assertStatus(401);

        // 5. Akun nonaktif ditolak login 403
        $this->db->table('users')->where('email', 'rina@tunasmekarjaya.test')->update(['is_active' => 0]);
        $inactiveLogin = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'rina@tunasmekarjaya.test',
            'password' => 'password123',
        ]);
        $inactiveLogin->assertStatus(403);
    }

    public function testForgotAndResetPasswordOtpFlowCooldownAndTokenRevocation(): void
    {
        // Login dulu untuk punya token aktif yang harus terhapus setelah reset password
        $login = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'rina@tunasmekarjaya.test',
            'password' => 'password123',
        ]);
        $oldToken = json_decode($login->getJSON(), true)['data']['token'];

        // 1. Email tidak terdaftar tetap mengembalikan 200 netral tanpa mengirim email
        $unknown = $this->withBodyFormat('json')->post('/api/auth/forgot-password', [
            'email' => 'tidakada@tunasmekarjaya.test',
        ]);
        $unknown->assertStatus(200);
        $this->assertCount(0, $this->mockEmail->sentMessages);

        // 2. Email terdaftar menerima OTP 6 digit via MockEmail & tersimpan ter-hash
        $forgot = $this->withBodyFormat('json')->post('/api/auth/forgot-password', [
            'email' => 'rina@tunasmekarjaya.test',
        ]);
        $forgot->assertStatus(200);
        $this->assertCount(1, $this->mockEmail->sentMessages);

        $body = $this->mockEmail->sentMessages[0]['body'];
        $this->assertSame(1, preg_match('/\b(\d{6})\b/', $body, $matches));
        $otpCode = $matches[1];

        $otpRow = $this->db->table('password_reset_otps')
            ->where('email', 'rina@tunasmekarjaya.test')
            ->get()
            ->getRowArray();
        $this->assertIsArray($otpRow);
        $this->assertNotSame($otpCode, $otpRow['otp_hash']);

        // 3. Permintaan ulang sebelum 60 detik ditolak 429
        $cooldown = $this->withBodyFormat('json')->post('/api/auth/forgot-password', [
            'email' => 'rina@tunasmekarjaya.test',
        ]);
        $cooldown->assertStatus(429);

        // 4. OTP salah ditolak 422
        $wrongOtp = $this->withBodyFormat('json')->post('/api/auth/reset-password', [
            'email'    => 'rina@tunasmekarjaya.test',
            'otp'      => $otpCode === '000000' ? '111111' : '000000',
            'password' => 'sandibaru123',
        ]);
        $wrongOtp->assertStatus(422);

        // 5. OTP benar sukses ubah password, hapus OTP, dan hanguskan semua token lama
        $reset = $this->withBodyFormat('json')->post('/api/auth/reset-password', [
            'email'    => 'rina@tunasmekarjaya.test',
            'otp'      => $otpCode,
            'password' => 'sandibaru123',
        ]);
        $reset->assertStatus(200);

        $this->withHeaders(['Authorization' => 'Bearer ' . $oldToken])
            ->get('/api/auth/me')
            ->assertStatus(401);

        $loginNew = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'rina@tunasmekarjaya.test',
            'password' => 'sandibaru123',
        ]);
        $loginNew->assertStatus(200);
    }

    public function testChangePasswordRevokesOtherTokensOnly(): void
    {
        $loginDeviceA = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'staff@tunasmekarjaya.test',
            'password' => 'password123',
        ]);
        $tokenA = json_decode($loginDeviceA->getJSON(), true)['data']['token'];

        $loginDeviceB = $this->withBodyFormat('json')->post('/api/auth/login', [
            'email'    => 'staff@tunasmekarjaya.test',
            'password' => 'password123',
        ]);
        $tokenB = json_decode($loginDeviceB->getJSON(), true)['data']['token'];

        // Password saat ini salah -> 422
        $this->withHeaders(['Authorization' => 'Bearer ' . $tokenA])
            ->withBodyFormat('json')
            ->post('/api/auth/change-password', [
                'current_password' => 'salah123',
                'new_password'     => 'staffbaru123',
            ])
            ->assertStatus(422);

        // Password saat ini benar -> 200, tokenA tetap hidup, tokenB mati
        $this->withHeaders(['Authorization' => 'Bearer ' . $tokenA])
            ->withBodyFormat('json')
            ->post('/api/auth/change-password', [
                'current_password' => 'password123',
                'new_password'     => 'staffbaru123',
            ])
            ->assertStatus(200);

        $this->withHeaders(['Authorization' => 'Bearer ' . $tokenA])
            ->get('/api/auth/me')
            ->assertStatus(200);

        $this->withHeaders(['Authorization' => 'Bearer ' . $tokenB])
            ->get('/api/auth/me')
            ->assertStatus(401);
    }
}
