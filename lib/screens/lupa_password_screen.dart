import 'package:flutter/material.dart';

import '../repositories/app_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Lupa password, 2 langkah:
///  1. Verifikasi akun dengan email + nama lengkap.
///  2. Buat password baru (dengan tombol mata dan indikator kekuatan).
/// Aplikasi offline tidak punya server email, sehingga verifikasi memakai
/// data akun yang tersimpan di SQLite.
class LupaPasswordScreen extends StatefulWidget {
  const LupaPasswordScreen({super.key});

  @override
  State<LupaPasswordScreen> createState() => _LupaPasswordScreenState();
}

class _LupaPasswordScreenState extends State<LupaPasswordScreen> {
  final _form1 = GlobalKey<FormState>();
  final _form2 = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _nama = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();
  int _step = 0; // 0 = verifikasi, 1 = password baru, 2 = berhasil
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _nama.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _verifikasi() async {
    FocusScope.of(context).unfocus();
    if (!_form1.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AppRepository.instance.verifikasiReset(_email.text, _nama.text);
      if (mounted) setState(() => _step = 1);
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_form2.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AppRepository.instance.resetPassword(
          email: _email.text, nama: _nama.text, passwordBaru: _baru.text);
      if (mounted) setState(() => _step = 2);
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: ResponsiveBody(
          maxWidth: 480,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Langkah(step: _step),
            const SizedBox(height: Gap.l),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                    position: Tween(begin: const Offset(0.08, 0), end: Offset.zero)
                        .animate(a),
                    child: c),
              ),
              child: switch (_step) {
                0 => _langkah1(),
                1 => _langkah2(),
                _ => _berhasil(),
              },
            ),
          ]),
        ),
      ),
    );
  }

  Widget _judul(IconData icon, String judul, String sub) => Column(children: [
        IconBubble(icon, context.cs.primary, size: 72),
        const SizedBox(height: Gap.m),
        Text(judul,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: TipeTeks.judul, fontWeight: FontWeight.w800)),
        const SizedBox(height: Gap.xs),
        Text(sub, textAlign: TextAlign.center, style: TextStyle(color: context.muted)),
        const SizedBox(height: Gap.l),
      ]);

  Widget _langkah1() => Form(
        key: _form1,
        child: Column(
          key: const ValueKey(0),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _judul(Icons.manage_accounts_rounded, 'Verifikasi akun',
                'Masukkan email dan nama lengkap sesuai saat mendaftar.'),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'Email', prefixIcon: Icon(Icons.alternate_email_rounded)),
              validator: validasiEmail,
            ),
            const SizedBox(height: Gap.m),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Nama lengkap', prefixIcon: Icon(Icons.badge_outlined)),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama lengkap wajib diisi' : null,
            ),
            const SizedBox(height: Gap.l),
            PrimaryButton(
                label: 'Lanjut',
                icon: Icons.arrow_forward_rounded,
                loading: _loading,
                onPressed: _verifikasi),
          ],
        ),
      );

  Widget _langkah2() => Form(
        key: _form2,
        child: Column(
          key: const ValueKey(1),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _judul(Icons.password_rounded, 'Buat password baru',
                'Gunakan minimal 6 karakter, campuran huruf dan angka lebih aman.'),
            PasswordField(
              controller: _baru,
              label: 'Password baru',
              onChanged: (_) => setState(() {}),
              validator: validasiPasswordBaru,
            ),
            PasswordStrength(_baru.text),
            const SizedBox(height: Gap.m),
            PasswordField(
              controller: _konfirmasi,
              label: 'Konfirmasi password baru',
              validator: (v) => v != _baru.text ? 'Konfirmasi tidak sama' : null,
            ),
            const SizedBox(height: Gap.l),
            PrimaryButton(
                label: 'Simpan Password',
                icon: Icons.check_rounded,
                loading: _loading,
                onPressed: _simpan),
            TextButton(
                onPressed: () => setState(() => _step = 0),
                child: const Text('Kembali')),
          ],
        ),
      );

  Widget _berhasil() => Column(
        key: const ValueKey(2),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 450),
            curve: Curves.elasticOut,
            builder: (_, s, child) => Transform.scale(scale: s, child: child),
            child: const IconBubble(Icons.verified_rounded, Color(0xFF2E7D32), size: 88),
          ),
          const SizedBox(height: Gap.m),
          const Text('Password berhasil diubah',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: TipeTeks.judul, fontWeight: FontWeight.w800)),
          const SizedBox(height: Gap.xs),
          Text('Silakan masuk dengan password baru Anda.',
              textAlign: TextAlign.center, style: TextStyle(color: context.muted)),
          const SizedBox(height: Gap.l),
          PrimaryButton(
              label: 'Kembali ke Login',
              icon: Icons.login_rounded,
              onPressed: () => Navigator.pop(context)),
        ],
      );
}

/// Indikator langkah: 1 Verifikasi - 2 Password baru - 3 Selesai.
class _Langkah extends StatelessWidget {
  final int step;
  const _Langkah({required this.step});

  @override
  Widget build(BuildContext context) {
    const label = ['Verifikasi', 'Password baru', 'Selesai'];
    final c = context.cs.primary;
    return Row(children: [
      for (var i = 0; i < 3; i++) ...[
        Expanded(
          child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 6,
              decoration: BoxDecoration(
                color: i <= step ? c : context.cs.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 6),
            Text('${i + 1}. ${label[i]}',
                style: TextStyle(
                    fontSize: TipeTeks.keterangan,
                    fontWeight: i == step ? FontWeight.w800 : FontWeight.w500,
                    color: i <= step ? context.cs.onSurface : context.muted)),
          ]),
        ),
        if (i < 2) const SizedBox(width: Gap.s),
      ],
    ]);
  }
}
