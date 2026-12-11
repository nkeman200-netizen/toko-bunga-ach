import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

/// Mengelola status sesi login, persistensi token di shared_preferences, dan peran akun.
class AuthProvider extends ChangeNotifier {
  AuthProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  static const String tokenStorageKey = 'auth_token';

  final ApiService _apiService;

  UserModel? _user;
  String? _token;
  bool _isLoading = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null && _token != null;
  bool get isCustomer => _user?.isCustomer ?? false;
  bool get isStaff => _user?.isStaff ?? false;
  bool get isOwner => _user?.isOwner ?? false;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Memulihkan sesi tersimpan dan memvalidasi status terbaru ke GET /api/auth/me.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(tokenStorageKey);

    if (savedToken == null || savedToken.isEmpty) {
      _user = null;
      _token = null;
      notifyListeners();
      return;
    }

    try {
      final fetchedUser = await _apiService.getMe(savedToken);
      if (!fetchedUser.isActive) {
        await _clearLocalSession();
        return;
      }
      _token = savedToken;
      _user = fetchedUser;
      notifyListeners();
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await _clearLocalSession();
        return;
      }
      // Jika jaringan offline/timeout saat startup, jatuh aman ke sesi Guest sementara.
      _user = null;
      _token = null;
      notifyListeners();
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    return _runWithLoading(() async {
      final session = await _apiService.login(email: email, password: password);
      await _saveSession(session);
      return session.user;
    });
  }

  Future<UserModel> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    return _runWithLoading(() async {
      final session = await _apiService.register(
        nama: nama,
        email: email,
        password: password,
      );
      await _saveSession(session);
      return session.user;
    });
  }

  Future<String> forgotPassword({required String email}) async {
    return _runWithLoading(() => _apiService.forgotPassword(email: email));
  }

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String password,
  }) async {
    return _runWithLoading(
      () => _apiService.resetPassword(email: email, otp: otp, password: password),
    );
  }

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final activeToken = _token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        message: 'Sesi Anda telah berakhir. Silakan masuk kembali.',
      );
    }

    return _runWithLoading(() async {
      try {
        return await _apiService.changePassword(
          token: activeToken,
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
      } on ApiException catch (e) {
        if (e.statusCode == 401) {
          await _clearLocalSession();
        }
        rethrow;
      }
    });
  }

  Future<void> logout() async {
    await _runWithLoading(() async {
      final activeToken = _token;
      if (activeToken != null && activeToken.isNotEmpty) {
        try {
          await _apiService.logout(activeToken);
        } on ApiException {
          // Tetap bersihkan sesi lokal walau server sedang tidak terjangkau.
        }
      }
      await _clearLocalSession();
    });
  }

  Future<T> _runWithLoading<T>(Future<T> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveSession(AuthSessionResult session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenStorageKey, session.token);
    _token = session.token;
    _user = session.user;
    notifyListeners();
  }

  Future<void> _clearLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenStorageKey);
    _token = null;
    _user = null;
    notifyListeners();
  }
}
