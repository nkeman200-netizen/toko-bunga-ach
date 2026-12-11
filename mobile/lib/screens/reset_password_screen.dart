import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/auth_error_banner.dart';
import 'login_screen.dart';

/// Layar Atur Ulang Kata Sandi (`05a`–`05b` Penpot) dengan timer jeda kirim ulang 60 detik.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.initialEmail = '',
    this.initialStatusMessage,
    this.startCooldownImmediately = true,
  });

  final String initialEmail;
  final String? initialStatusMessage;
  final bool startCooldownImmediately;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  static const int _cooldownSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  int _remainingSeconds = 0;
  Timer? _resendTimer;
  String? _infoMessage;
  String? _generalError;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
    _infoMessage = widget.initialStatusMessage ??
        'Jika email terdaftar, kode OTP 6 digit telah dikirim. Cek kotak masuk atau folder spam.';

    if (widget.startCooldownImmediately) {
      _startCooldown();
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _resendTimer?.cancel();
    setState(() {
      _remainingSeconds = _cooldownSeconds;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
        });
        return;
      }

      setState(() {
        _remainingSeconds--;
      });
    });
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key) || _generalError != null) {
      setState(() {
        _fieldErrors = Map<String, String>.from(_fieldErrors)..remove(key);
        _generalError = null;
      });
    }
  }

  Future<void> _resendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _fieldErrors = {'email': 'Masukkan email yang valid terlebih dahulu.'};
      });
      return;
    }

    final auth = context.read<AuthProvider>();
    try {
      final msg = await auth.forgotPassword(email: email);
      if (!mounted) {
        return;
      }
      setState(() {
        _generalError = null;
        _infoMessage = msg;
      });
      _startCooldown();
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _generalError = e.message;
        _fieldErrors = e.fieldErrors;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _generalError = null;
      _fieldErrors = {};
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final auth = context.read<AuthProvider>();
    try {
      final msg = await auth.resetPassword(
        email: _emailController.text.trim(),
        otp: _otpController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (route) => route.isFirst,
      );
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _generalError = e.message;
        _fieldErrors = e.fieldErrors;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLoading = context.watch<AuthProvider>().isLoading;
    final canResend = _remainingSeconds == 0 && !isLoading;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Atur Ulang Kata Sandi', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                if (_generalError != null)
                  AuthErrorBanner(message: _generalError!)
                else if (_infoMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      _infoMessage!,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.inkPrimary),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  'Email',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _clearFieldError('email'),
                  decoration: InputDecoration(
                    hintText: 'contoh@email.com',
                    errorText: _fieldErrors['email'],
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty || !text.contains('@')) {
                      return 'Email wajib valid.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Kode OTP (6 Digit)',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _clearFieldError('otp'),
                  decoration: InputDecoration(
                    hintText: '000000',
                    counterText: '',
                    errorText: _fieldErrors['otp'],
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (!RegExp(r'^\d{6}$').hasMatch(text)) {
                      return 'Kode OTP harus 6 digit angka.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Berlaku 10 menit',
                      style: textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: canResend ? _resendOtp : null,
                      child: Text(
                        _remainingSeconds > 0
                            ? 'Kirim ulang dalam 00:${_remainingSeconds.toString().padLeft(2, '0')}'
                            : 'Kirim Ulang Kode',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Kata Sandi Baru',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => isLoading ? null : _submit(),
                  onChanged: (_) => _clearFieldError('password'),
                  decoration: InputDecoration(
                    hintText: 'Buat kata sandi baru',
                    helperText: 'Minimal 8 karakter.',
                    errorText: _fieldErrors['password'],
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').length < 8) {
                      return 'Kata sandi minimal 8 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan Kata Sandi Baru'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
