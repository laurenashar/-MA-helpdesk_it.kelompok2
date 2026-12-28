import 'package:flutter/material.dart';

import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../services/theme_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'lupa_password_screen.dart';
import 'register_screen.dart';

/// Layar masuk untuk kedua role. Warna netral karena role belum diketahui.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthController.instance.login(_email.text.trim(), _password.text);
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: AppTheme.headerGradient(null),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.s, 56),
                child: Column(children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: dark ? 'Mode terang' : 'Mode gelap',
                      onPressed: () => ThemeController.instance
                          .toggle(Theme.of(context).brightness),
                      icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: Colors.white),
                    ),
                  ),
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(Icons.support_agent_rounded,
                        size: 48, color: Colors.white),
                  ),
                  const SizedBox(height: Gap.m),
                  const Text('Helpdesk IT',
                      style: TextStyle(
                          color: Colors.white, fontSize: TipeTeks.display, fontWeight: FontWeight.w800)),
                  const SizedBox(height: Gap.xs),
                  const Text('Laporkan kendala IT, pantau penyelesaiannya',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70)),
                ]),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -36),
            child: ResponsiveBody(
              maxWidth: 480,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.m),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(Gap.l),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Selamat datang',
                              style: TextStyle(fontSize: TipeTeks.judul, fontWeight: FontWeight.w800)),
                          const SizedBox(height: Gap.xs),
                          Text('Masuk untuk melanjutkan',
                              style: TextStyle(color: context.muted)),
                          const SizedBox(height: Gap.l),
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.alternate_email_rounded)),
                            validator: validasiEmail,
                          ),
                          const SizedBox(height: Gap.m),
                          PasswordField(
                            controller: _password,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'Password wajib diisi' : null,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const LupaPasswordScreen())),
                              child: const Text('Lupa password?'),
                            ),
                          ),
                          const SizedBox(height: Gap.s),
                          PrimaryButton(
                            label: 'Masuk',
                            icon: Icons.login_rounded,
                            loading: _loading,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: Gap.m),
                          Row(children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                              child: Text('Belum punya akun?',
                                  style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
                            ),
                            const Expanded(child: Divider()),
                          ]),
                          const SizedBox(height: Gap.m),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const RegisterScreen())),
                            icon: const Icon(Icons.person_add_alt_1_rounded),
                            label: const Text('Daftar sebagai Karyawan'),
                          ),
                          const SizedBox(height: Gap.m),
                          Text('Akun teknisi dibuat langsung oleh admin di database.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: context.muted, fontSize: TipeTeks.keterangan)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
