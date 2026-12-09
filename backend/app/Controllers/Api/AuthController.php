<?php

namespace App\Controllers\Api;

use App\Libraries\AuthContext;
use App\Libraries\OtpMailer;
use App\Models\PasswordResetOtpModel;
use App\Models\UserModel;
use App\Models\UserTokenModel;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Mengelola registrasi Customer, login, sesi token DB, logout, serta lupa/ubah kata sandi.
 */
class AuthController extends BaseApiController
{
    private const TOKEN_TTL_DAYS       = 30;
    private const OTP_TTL_MINUTES      = 10;
    private const OTP_COOLDOWN_SECONDS = 60;

    public function register(): ResponseInterface
    {
        $payload = $this->inputPayload();
        $invalid = $this->validatePayload(
            $payload,
            [
                'nama'     => 'required|min_length[2]|max_length[100]',
                'email'    => 'required|valid_email|max_length[120]|is_unique[users.email]',
                'password' => 'required|min_length[8]|max_length[72]',
                'no_hp'    => 'permit_empty|max_length[20]',
            ],
            [
                'nama' => [
                    'required'   => 'Nama lengkap wajib diisi.',
                    'min_length' => 'Nama lengkap minimal 2 karakter.',
                ],
                'email' => [
                    'required'    => 'Email wajib diisi.',
                    'valid_email' => 'Format email tidak valid.',
                    'is_unique'   => 'Email sudah terdaftar.',
                ],
                'password' => [
                    'required'   => 'Kata sandi wajib diisi.',
                    'min_length' => 'Kata sandi minimal 8 karakter.',
                ],
            ],
            'Periksa kembali data pendaftaran yang kamu isi.',
        );

        if ($invalid !== null) {
            return $invalid;
        }

        $userModel = new UserModel();
        $email     = strtolower(trim((string) $payload['email']));
        $noHp      = isset($payload['no_hp']) && trim((string) $payload['no_hp']) !== ''
            ? trim((string) $payload['no_hp'])
            : null;

        // Anti-spoofing: pendaftaran publik selalu terkunci sebagai customer aktif.
        $userId = (int) $userModel->insert([
            'nama'          => trim((string) $payload['nama']),
            'email'         => $email,
            'no_hp'         => $noHp,
            'password_hash' => password_hash((string) $payload['password'], PASSWORD_DEFAULT),
            'role'          => 'customer',
            'is_active'     => 1,
        ], true);

        $tokenData = (new UserTokenModel())->issueToken($userId, self::TOKEN_TTL_DAYS);
        $safeUser  = $userModel->findSafeById($userId);

        return $this->successResponse([
            'token'      => $tokenData['token'],
            'expires_at' => $tokenData['expires_at'],
            'user'       => $safeUser,
        ], 'Pendaftaran berhasil.', 201);
    }

    public function login(): ResponseInterface
    {
        $payload = $this->inputPayload();
        $invalid = $this->validatePayload($payload, [
            'email'    => 'required|valid_email',
            'password' => 'required|string',
        ]);

        if ($invalid !== null) {
            return $invalid;
        }

        $email     = strtolower(trim((string) $payload['email']));
        $userModel = new UserModel();
        $user      = $userModel->findByEmail($email);

        if ($user === null || ! password_verify((string) $payload['password'], (string) $user['password_hash'])) {
            return $this->errorResponse('Email atau kata sandi tidak sesuai.', 401);
        }

        if ((int) ($user['is_active'] ?? 0) !== 1) {
            return $this->errorResponse('Akun Anda sedang dinonaktifkan. Hubungi pemilik toko.', 403);
        }

        $tokenData = (new UserTokenModel())->issueToken((int) $user['id'], self::TOKEN_TTL_DAYS);

        return $this->successResponse([
            'token'      => $tokenData['token'],
            'expires_at' => $tokenData['expires_at'],
            'user'       => $userModel->sanitizeUser($user),
        ], 'Berhasil masuk.');
    }

    public function me(): ResponseInterface
    {
        return $this->successResponse([
            'user' => AuthContext::user(),
        ], 'Data pengguna aktif.');
    }

    public function logout(): ResponseInterface
    {
        $token = AuthContext::token();
        if ($token !== null) {
            (new UserTokenModel())->deleteByToken($token);
        }

        return $this->successResponse(null, 'Berhasil keluar dari sesi.');
    }

    public function forgotPassword(): ResponseInterface
    {
        $payload = $this->inputPayload();
        $invalid = $this->validatePayload($payload, [
            'email' => 'required|valid_email',
        ]);

        if ($invalid !== null) {
            return $invalid;
        }

        $email = strtolower(trim((string) $payload['email']));
        $user  = (new UserModel())->findByEmail($email);

        // Anti-enumerasi: email tak terdaftar tetap mendapat respons netral 200 tanpa kirim email.
        if ($user === null || (int) ($user['is_active'] ?? 0) !== 1) {
            return $this->successResponse(null, 'Jika email terdaftar, kode OTP 6 digit telah dikirim.');
        }

        $otpModel = new PasswordResetOtpModel();
        $existing = $otpModel->findByEmail($email);
        if ($existing !== null && (time() - strtotime((string) $existing['created_at'])) < self::OTP_COOLDOWN_SECONDS) {
            return $this->errorResponse('Tunggu sebentar sebelum mengirim ulang kode OTP.', 429);
        }

        $otpCode   = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        $now       = date('Y-m-d H:i:s');
        $expiresAt = date('Y-m-d H:i:s', strtotime('+' . self::OTP_TTL_MINUTES . ' minutes'));

        $otpModel->upsertOtp($email, password_hash($otpCode, PASSWORD_DEFAULT), $expiresAt, $now);

        $sent = (new OtpMailer())->sendPasswordResetOtp(
            $email,
            (string) $user['nama'],
            $otpCode,
            self::OTP_TTL_MINUTES,
        );

        if (! $sent) {
            $otpModel->deleteByEmail($email);

            return $this->errorResponse('Gagal mengirim email OTP. Periksa konfigurasi SMTP server.', 500);
        }

        return $this->successResponse(null, 'Jika email terdaftar, kode OTP 6 digit telah dikirim.');
    }

    public function resetPassword(): ResponseInterface
    {
        $payload = $this->inputPayload();
        $invalid = $this->validatePayload($payload, [
            'email'    => 'required|valid_email',
            'otp'      => 'required|exact_length[6]|numeric',
            'password' => 'required|min_length[8]|max_length[72]',
        ]);

        if ($invalid !== null) {
            return $invalid;
        }

        $email    = strtolower(trim((string) $payload['email']));
        $otpModel = new PasswordResetOtpModel();
        $otpRow   = $otpModel->findByEmail($email);

        $isInvalidOtp = $otpRow === null
            || strtotime((string) $otpRow['expires_at']) < time()
            || ! password_verify((string) $payload['otp'], (string) $otpRow['otp_hash']);

        if ($isInvalidOtp) {
            return $this->errorResponse('Kode OTP tidak valid atau sudah kedaluwarsa.', 422, [
                'otp' => 'Kode OTP tidak valid atau sudah kedaluwarsa.',
            ]);
        }

        $userModel = new UserModel();
        $user      = $userModel->findByEmail($email);
        if ($user === null || (int) ($user['is_active'] ?? 0) !== 1) {
            return $this->errorResponse('Kode OTP tidak valid atau sudah kedaluwarsa.', 422);
        }

        $userModel->update($user['id'], [
            'password_hash' => password_hash((string) $payload['password'], PASSWORD_DEFAULT),
        ]);

        $otpModel->deleteByEmail($email);
        (new UserTokenModel())->deleteAllForUser((int) $user['id']);

        return $this->successResponse(null, 'Kata sandi berhasil diatur ulang. Silakan masuk kembali.');
    }

    public function changePassword(): ResponseInterface
    {
        $payload = $this->inputPayload();
        $invalid = $this->validatePayload($payload, [
            'current_password' => 'required|string',
            'new_password'     => 'required|min_length[8]|max_length[72]',
        ]);

        if ($invalid !== null) {
            return $invalid;
        }

        $authUser     = AuthContext::user();
        $currentToken = (string) AuthContext::token();
        $userModel    = new UserModel();
        $userRow      = $authUser !== null ? $userModel->find((int) $authUser['id']) : null;

        if (! is_array($userRow) || ! password_verify((string) $payload['current_password'], (string) $userRow['password_hash'])) {
            return $this->errorResponse('Kata sandi saat ini tidak cocok.', 422, [
                'current_password' => 'Kata sandi saat ini tidak cocok.',
            ]);
        }

        $userModel->update($userRow['id'], [
            'password_hash' => password_hash((string) $payload['new_password'], PASSWORD_DEFAULT),
        ]);

        (new UserTokenModel())->deleteOtherTokensForUser((int) $userRow['id'], $currentToken);

        return $this->successResponse(null, 'Kata sandi diperbarui. Sesi di perangkat lain telah dikeluarkan.');
    }
}
