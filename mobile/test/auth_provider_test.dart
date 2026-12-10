import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tunas_mekar_jaya/providers/auth_provider.dart';
import 'package:tunas_mekar_jaya/services/api_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('restoreSession tanpa token tetap Guest', () async {
    final api = ApiService(
      client: MockClient((_) async => http.Response('{"success":false}', 401)),
    );
    final auth = AuthProvider(apiService: api);

    await auth.restoreSession();

    expect(auth.isAuthenticated, isFalse);
    expect(auth.user, isNull);
    expect(auth.token, isNull);
  });

  test('restoreSession dengan token valid memuat user & role, sedangkan 401 membersihkan token', () async {
    SharedPreferences.setMockInitialValues({'auth_token': 'token-staff-valid'});

    final validApi = ApiService(
      client: MockClient((request) async {
        expect(request.url.path, '/api/auth/me');
        expect(request.headers['Authorization'], 'Bearer token-staff-valid');
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Data pengguna aktif.',
            'data': {
              'user': {
                'id': 2,
                'nama': 'Dimas Pratama',
                'email': 'staff@tunasmekarjaya.test',
                'no_hp': null,
                'role': 'staff',
                'is_active': 1,
              },
            },
          }),
          200,
        );
      }),
    );

    final auth = AuthProvider(apiService: validApi);
    await auth.restoreSession();

    expect(auth.isAuthenticated, isTrue);
    expect(auth.isStaff, isTrue);
    expect(auth.isAdmin, isTrue);
    expect(auth.isOwner, isFalse);

    // Simulasi sesi dibatalkan server (401)
    final expiredApi = ApiService(
      client: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Sesi tidak valid atau telah berakhir.',
            'errors': {},
          }),
          401,
        );
      }),
    );

    final expiredAuth = AuthProvider(apiService: expiredApi);
    await expiredAuth.restoreSession();

    expect(expiredAuth.isAuthenticated, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), isNull);
  });

  test('login, logout, dan parsing fieldErrors 422 bekerja sesuai kontrak CI4', () async {
    final mockApi = ApiService(
      client: MockClient((request) async {
        if (request.url.path == '/api/auth/login') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['email'] == 'gagal@contoh.id') {
            return http.Response(
              jsonEncode({
                'success': false,
                'message': 'Periksa kembali data yang Anda masukkan.',
                'errors': {'email': 'Format email tidak valid.'},
              }),
              422,
            );
          }

          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Berhasil masuk.',
              'data': {
                'token': 'token-owner-abc',
                'user': {
                  'id': 1,
                  'nama': 'Hendra Wijaya',
                  'email': 'owner@tunasmekarjaya.test',
                  'no_hp': '081234567890',
                  'role': 'owner',
                  'is_active': 1,
                },
              },
            }),
            200,
          );
        }

        if (request.url.path == '/api/auth/logout') {
          expect(request.headers['Authorization'], 'Bearer token-owner-abc');
          return http.Response(
            jsonEncode({'success': true, 'message': 'Berhasil keluar.', 'data': null}),
            200,
          );
        }

        return http.Response('{}', 404);
      }),
    );

    final auth = AuthProvider(apiService: mockApi);

    // 1. Gagal 422 melempar ApiException dengan fieldErrors
    await expectLater(
      auth.login(email: 'gagal@contoh.id', password: 'password123'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having((e) => e.fieldErrors['email'], 'email error', 'Format email tidak valid.'),
      ),
    );

    // 2. Sukses login Owner -> token tersimpan
    final user = await auth.login(
      email: 'owner@tunasmekarjaya.test',
      password: 'password123',
    );
    expect(user.isOwner, isTrue);
    expect(auth.isAdmin, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), 'token-owner-abc');

    // 3. Logout menghapus token lokal & state user
    await auth.logout();
    expect(auth.isAuthenticated, isFalse);
    expect(prefs.getString('auth_token'), isNull);
  });
}
