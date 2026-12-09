<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function ($routes): void {
    // Endpoint Auth Publik
    $routes->post('auth/register', 'AuthController::register');
    $routes->post('auth/login', 'AuthController::login');
    $routes->post('auth/forgot-password', 'AuthController::forgotPassword');
    $routes->post('auth/reset-password', 'AuthController::resetPassword');

    // Endpoint Auth Terproteksi Token DB
    $routes->get('auth/me', 'AuthController::me', ['filter' => 'auth']);
    $routes->post('auth/logout', 'AuthController::logout', ['filter' => 'auth']);
    $routes->post('auth/change-password', 'AuthController::changePassword', ['filter' => 'auth']);

    // Endpoint Verifikasi RBAC Admin (Staff vs Owner)
    $routes->get('admin/access-check/operational', 'AdminAccessCheckController::operational', ['filter' => ['auth', 'role:staff,owner']]);
    $routes->get('admin/access-check/owner', 'AdminAccessCheckController::owner', ['filter' => ['auth', 'role:owner']]);
});
