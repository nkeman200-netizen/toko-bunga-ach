<?php

namespace App\Controllers\Api;

use App\Libraries\AuthContext;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Endpoint ringkas untuk memverifikasi isolasi RoleFilter (Staff vs Owner) sejak Epik 1.
 */
class AdminAccessCheckController extends BaseApiController
{
    public function operational(): ResponseInterface
    {
        $user = AuthContext::user();

        return $this->successResponse([
            'scope' => 'operational',
            'role'  => $user['role'] ?? null,
        ], 'Akses operasional admin diizinkan.');
    }

    public function owner(): ResponseInterface
    {
        $user = AuthContext::user();

        return $this->successResponse([
            'scope' => 'owner',
            'role'  => $user['role'] ?? null,
        ], 'Akses eksklusif pemilik toko diizinkan.');
    }
}
