import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../services/api_service.dart';
import '../widgets/auth_error_banner.dart';
import 'main_shell_screen.dart';

/// Layar Ubah Kata Sandi (`06a`–`06b` Penpot) untuk akun Customer, Staff, & Owner.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  String? _generalError;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    super.dispose();
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key) || _generalError != null) {
      setState(() {
        _fieldErrors = Map<String, String>.from(_fieldErrors)..remove(key);
        _generalError = null;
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
    final navigation = context.read<NavigationProvider>();
    try {
      final msg = await auth.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      if (e.statusCode == 401) {
        navigation.setIndex(0);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
          (route) => false,
        );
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
      appBar: AppBar(
        title: const Text('Ubah Kata Sandi'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Text(
                    'Setelah kata sandi diperbarui, sesi di perangkat lain otomatis keluar demi keamanan akun.',
                    style: textTheme.bodySmall?.copyWith(color: AppColors.inkPrimary),
                  ),
                ),
                if (_generalError != null) ...[
                  const SizedBox(height: 16),
                  AuthErrorBanner(message: _generalError!),
                ],
                const SizedBox(height: 20),
                Text(
                  'Kata Sandi Saat Ini',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _currentController,
                  obscureText: _obscureCurrent,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _clearFieldError('current_password'),
                  decoration: InputDecoration(
                    hintText: 'Masukkan kata sandi saat ini',
                    errorText: _fieldErrors['current_password'],
                    suffixIcon: IconButton(
                      tooltip: _obscureCurrent ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                      onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                      icon: Icon(
                        _obscureCurrent ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').isEmpty) {
                      return 'Kata sandi saat ini wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Kata Sandi Baru',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _newController,
                  obscureText: _obscureNew,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => isLoading ? null : _submit(),
                  onChanged: (_) => _clearFieldError('new_password'),
                  decoration: InputDecoration(
                    hintText: 'Buat kata sandi baru',
                    helperText: 'Minimal 8 karakter.',
                    errorText: _fieldErrors['new_password'],
                    suffixIcon: IconButton(
                      tooltip: _obscureNew ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                      onPressed: () => setState(() => _obscureNew = !_obscureNew),
                      icon: Icon(
                        _obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').length < 8) {
                      return 'Kata sandi baru minimal 8 karakter.';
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
                        : const Text('Simpan Kata Sandi'),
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
