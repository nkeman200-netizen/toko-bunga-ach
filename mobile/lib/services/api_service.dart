import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/user_model.dart';

/// Exception terstruktur untuk seluruh respons error REST API CI4.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.fieldErrors = const {},
  });

  final int statusCode;
  final String message;
  final Map<String, String> fieldErrors;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Hasil login atau registrasi yang membawa token sesi & profil pengguna.
class AuthSessionResult {
  const AuthSessionResult({
    required this.token,
    required this.user,
  });

  final String token;
  final UserModel user;
}

/// Layanan HTTP datar untuk berkomunikasi dengan Backend REST API CodeIgniter 4.
class ApiService {
  ApiService({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const Duration _defaultTimeout = Duration(seconds: 10);

  Future<AuthSessionResult> login({
    required String email,
    required String password,
  }) async {
    final json = await _send(
      method: 'POST',
      path: '/api/auth/login',
      body: {'email': email, 'password': password},
    );

    return _parseAuthSession(json);
  }

  Future<AuthSessionResult> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    final json = await _send(
      method: 'POST',
      path: '/api/auth/register',
      body: {'nama': nama, 'email': email, 'password': password},
    );

    return _parseAuthSession(json);
  }

  Future<UserModel> getMe(
    String token, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final json = await _send(
      method: 'GET',
      path: '/api/auth/me',
      token: token,
      timeout: timeout,
    );

    final data = json['data'] as Map<String, dynamic>? ?? const {};
    final userMap = data['user'] as Map<String, dynamic>? ?? const {};
    return UserModel.fromJson(userMap);
  }

  Future<void> logout(String token) async {
    await _send(
      method: 'POST',
      path: '/api/auth/logout',
      token: token,
    );
  }

  Future<String> forgotPassword({required String email}) async {
    final json = await _send(
      method: 'POST',
      path: '/api/auth/forgot-password',
      body: {'email': email},
    );

    return (json['message'] ?? 'Jika email terdaftar, kode OTP 6 digit telah dikirim.').toString();
  }

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String password,
  }) async {
    final json = await _send(
      method: 'POST',
      path: '/api/auth/reset-password',
      body: {'email': email, 'otp': otp, 'password': password},
    );

    return (json['message'] ?? 'Kata sandi berhasil diatur ulang.').toString();
  }

  Future<String> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final json = await _send(
      method: 'POST',
      path: '/api/auth/change-password',
      token: token,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );

    return (json['message'] ?? 'Kata sandi berhasil diperbarui.').toString();
  }

  AuthSessionResult _parseAuthSession(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    final token = (data['token'] ?? '').toString();
    final userMap = data['user'] as Map<String, dynamic>? ?? const {};

    return AuthSessionResult(
      token: token,
      user: UserModel.fromJson(userMap),
    );
  }

  Future<Map<String, dynamic>> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? token,
    Duration timeout = _defaultTimeout,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final http.Response response;
    try {
      if (method == 'GET') {
        response = await _client.get(uri, headers: headers).timeout(timeout);
      } else {
        response = await _client
            .post(
              uri,
              headers: headers,
              body: body != null ? jsonEncode(body) : null,
            )
            .timeout(timeout);
      }
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message: 'Koneksi ke server habis waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message: 'Gagal menghubungi server. Periksa jaringan Anda.',
      );
    }

    final Map<String, dynamic> decoded;
    try {
      final raw = jsonDecode(response.body);
      decoded = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    } on FormatException {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Respons server tidak valid.',
      );
    }

    final isSuccess = decoded['success'] == true;
    if (response.statusCode >= 400 || !isSuccess) {
      throw ApiException(
        statusCode: response.statusCode,
        message: (decoded['message'] ?? 'Terjadi kesalahan pada server.').toString(),
        fieldErrors: _extractFieldErrors(decoded['errors']),
      );
    }

    return decoded;
  }

  Map<String, String> _extractFieldErrors(dynamic rawErrors) {
    if (rawErrors is! Map) {
      return const {};
    }

    final mapped = <String, String>{};
    rawErrors.forEach((key, value) {
      if (value != null) {
        mapped[key.toString()] = value.toString();
      }
    });
    return mapped;
  }
}
