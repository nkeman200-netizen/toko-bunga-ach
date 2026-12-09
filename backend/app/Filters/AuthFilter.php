<?php

namespace App\Filters;

use App\Libraries\AuthContext;
use App\Models\UserModel;
use App\Models\UserTokenModel;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;
use Config\Services;

/**
 * Memvalidasi header Authorization: Bearer <token> terhadap tabel user_tokens dan users.is_active.
 */
class AuthFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        // Wajib dibersihkan di awal agar request berikutnya tidak membaca sisa state memori.
        AuthContext::clear();

        $token = $this->extractBearerToken($request);
        if ($token === null) {
            return $this->unauthorizedResponse();
        }

        $tokenModel = new UserTokenModel();
        $tokenRow   = $tokenModel->findActiveToken($token);
        if ($tokenRow === null) {
            return $this->unauthorizedResponse();
        }

        $userModel = new UserModel();
        $user      = $userModel->findSafeById((int) $tokenRow['user_id']);
        if ($user === null || (int) ($user['is_active'] ?? 0) !== 1) {
            return $this->unauthorizedResponse();
        }

        AuthContext::set($user, $token);

        return null;
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
        return null;
    }

    private function extractBearerToken(RequestInterface $request): ?string
    {
        $header = $request->getHeaderLine('Authorization');
        if ($header === '' || stripos($header, 'Bearer ') !== 0) {
            return null;
        }

        $token = trim(substr($header, 7));

        return $token !== '' ? $token : null;
    }

    private function unauthorizedResponse(): ResponseInterface
    {
        return Services::response()
            ->setStatusCode(401)
            ->setJSON([
                'success' => false,
                'message' => 'Sesi tidak valid atau telah berakhir. Silakan masuk kembali.',
                'errors'  => (object) [],
            ]);
    }
}
