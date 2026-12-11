import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/auth_error_banner.dart';
import 'reset_password_screen.dart';

/// Layar Lupa Kata Sandi (`04` Penpot) untuk mengirim kode OTP 6 digit ke email.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  String? _generalError;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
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

    final email = _emailController.text.trim();
    final auth = context.read<AuthProvider>();
    try {
      final infoMessage = await auth.forgotPassword(email: email);
      if (!mounted) {
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResetPasswordScreen(
            initialEmail: email,
            initialStatusMessage: infoMessage,
          ),
        ),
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
                Text('Lupa Kata Sandi', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Masukkan email akunmu untuk menerima kode OTP 6 digit pengaturan ulang kata sandi.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                if (_generalError != null) ...[
                  const SizedBox(height: 16),
                  AuthErrorBanner(message: _generalError!),
                ],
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
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => isLoading ? null : _submit(),
                  onChanged: (_) {
                    if (_fieldErrors.containsKey('email') || _generalError != null) {
                      setState(() {
                        _fieldErrors = {};
                        _generalError = null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'contoh@email.com',
                    errorText: _fieldErrors['email'],
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) {
                      return 'Email wajib diisi.';
                    }
                    if (!text.contains('@') || !text.contains('.')) {
                      return 'Format email tidak valid.';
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
                        : const Text('Kirim Kode OTP'),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ResetPasswordScreen(
                                  initialEmail: _emailController.text.trim(),
                                  startCooldownImmediately: false,
                                ),
                              ),
                            );
                          },
                    child: const Text('Sudah punya kode OTP? Masukkan di sini'),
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
