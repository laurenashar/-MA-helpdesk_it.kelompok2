import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Register hanya untuk role karyawan. Akun teknisi dibuat di database.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  List<Divisi> _divisi = [];
  int? _divisiId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    AppRepository.instance.getDivisi().then((d) {
      if (mounted) setState(() => _divisi = d);
    });
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AppRepository.instance.register(
        nama: _nama.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        divisiId: _divisiId!,
      );
      if (!mounted) return;
      Navigator.pop(context);
      tampilPesan(context, 'Pendaftaran berhasil, silakan login');
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: ResponsiveBody(
          maxWidth: 480,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const InfoBanner(Icons.badge_outlined,
                    'Pendaftaran hanya untuk karyawan. Akun teknisi dibuat oleh admin.'),
                const SizedBox(height: Gap.l),
                TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                      labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_outline_rounded)),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Nama wajib diisi';
                    if (s.length < 3) return 'Nama minimal 3 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                      labelText: 'Email', prefixIcon: Icon(Icons.alternate_email_rounded)),
                  validator: validasiEmail,
                ),
                const SizedBox(height: Gap.m),
                DropdownButtonFormField<int>(
                  key: ValueKey(_divisi.length),
                  initialValue: _divisiId,
                  decoration: const InputDecoration(
                      labelText: 'Divisi', prefixIcon: Icon(Icons.apartment_rounded)),
                  borderRadius: BorderRadius.circular(16),
                  items: _divisi
                      .map((d) => DropdownMenuItem(value: d.id, child: Text(d.nama)))
                      .toList(),
                  onChanged: (v) => setState(() => _divisiId = v),
                  validator: (v) => v == null ? 'Pilih divisi' : null,
                ),
                const SizedBox(height: Gap.m),
                PasswordField(
                  controller: _password,
                  onChanged: (_) => setState(() {}),
                  validator: validasiPasswordBaru,
                ),
                PasswordStrength(_password.text),
                const SizedBox(height: Gap.m),
                PasswordField(
                  controller: _konfirmasi,
                  label: 'Konfirmasi password',
                  validator: (v) => v != _password.text ? 'Konfirmasi tidak sama' : null,
                ),
                const SizedBox(height: Gap.l),
                PrimaryButton(
                    label: 'Daftar',
                    icon: Icons.person_add_alt_1_rounded,
                    loading: _loading,
                    onPressed: _submit),
                const SizedBox(height: Gap.s),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Sudah punya akun? Masuk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
