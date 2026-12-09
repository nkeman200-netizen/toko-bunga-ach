<?php

namespace App\Filters;

use App\Libraries\AuthContext;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;
use Config\Services;

/**
 * Menegakkan hak akses berbasis peran (role:customer, role:staff,owner, role:owner).
 */
class RoleFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        $user = AuthContext::user();
        if ($user === null) {
            return Services::response()
                ->setStatusCode(401)
                ->setJSON([
                    'success' => false,
                    'message' => 'Sesi tidak valid atau telah berakhir. Silakan masuk kembali.',
                    'errors'  => (object) [],
                ]);
        }

        $allowedRoles = is_array($arguments) ? $arguments : [];
        $currentRole  = (string) ($user['role'] ?? '');

        if ($allowedRoles === [] || ! in_array($currentRole, $allowedRoles, true)) {
            return Services::response()
                ->setStatusCode(403)
                ->setJSON([
                    'success' => false,
                    'message' => 'Anda tidak memiliki izin untuk mengakses fitur ini.',
                    'errors'  => (object) [],
                ]);
        }

        return null;
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
        return null;
    }
}
