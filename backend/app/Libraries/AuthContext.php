<?php

namespace App\Libraries;

/**
 * Menyimpan identitas user aman dan token aktif dari AuthFilter ke memori PHP
 * agar RoleFilter dan Controller API tidak perlu query DB berulang maupun
 * bergantung pada header HTTP internal yang rawan spoofing.
 */
class AuthContext
{
    /** @var array<string, mixed>|null */
    private static ?array $user = null;

    private static ?string $token = null;

    /**
     * Menyimpan konteks pengguna aktif hasil verifikasi AuthFilter.
     *
     * @param array<string, mixed> $user
     */
    public static function set(array $user, string $token): void
    {
        self::$user  = $user;
        self::$token = $token;
    }

    /**
     * Mengambil data user aman (tanpa password_hash) pada request saat ini.
     *
     * @return array<string, mixed>|null
     */
    public static function user(): ?array
    {
        return self::$user;
    }

    /**
     * Mengambil string token Bearer aktif pada request saat ini.
     */
    public static function token(): ?string
    {
        return self::$token;
    }

    /**
     * Membersihkan state sesi; wajib dipanggil di awal setiap AuthFilter::before()
     * agar request berantai di PHPUnit tidak saling mewarisi konteks lama.
     */
    public static function clear(): void
    {
        self::$user  = null;
        self::$token = null;
    }
}
