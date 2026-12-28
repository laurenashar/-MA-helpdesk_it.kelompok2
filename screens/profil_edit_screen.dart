import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Ubah profil sendiri: nama, email, dan divisi (kedua role).
class ProfilEditScreen extends StatefulWidget {
  const ProfilEditScreen({super.key});

  @override
  State<ProfilEditScreen> createState() => _ProfilEditScreenState();
}

class _ProfilEditScreenState extends State<ProfilEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final AppUser _u = AuthController.instance.user!;
  late final _nama = TextEditingController(text: _u.nama);
  late final _email = TextEditingController(text: _u.email);
  late int? _divisiId = _u.divisiId;
  List<Divisi> _divisi = [];
  bool _saving = false;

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
    super.dispose();
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await AppRepository.instance.updateProfil(
          actor: _u, nama: _nama.text, email: _email.text, divisiId: _divisiId);
      await AuthController.instance.refresh();
      if (!mounted) return;
      tampilPesan(context, 'Profil berhasil diperbarui');
      Navigator.pop(context);
    } on AppException catch (e) {
      if (mounted) {
        tampilPesan(context, e.message, error: true);
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Profil'), actions: [RoleBadge(_u)]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: ResponsiveBody(
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: context.cs.primary.withValues(alpha: 0.14),
                  child: Text(_u.nama.isEmpty ? '?' : _u.nama[0].toUpperCase(),
                      style: TextStyle(
                          fontSize: TipeTeks.display,
                          fontWeight: FontWeight.w800,
                          color: context.cs.primary)),
                ),
              ),
              const SizedBox(height: Gap.l),
              TextFormField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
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
                decoration: const InputDecoration(
                    labelText: 'Email', prefixIcon: Icon(Icons.alternate_email_rounded)),
                validator: validasiEmail,
              ),
              const SizedBox(height: Gap.m),
              DropdownButtonFormField<int>(
                key: ValueKey(_divisi.length),
                initialValue: _divisi.any((d) => d.id == _divisiId) ? _divisiId : null,
                borderRadius: BorderRadius.circular(16),
                decoration: const InputDecoration(
                    labelText: 'Divisi', prefixIcon: Icon(Icons.apartment_rounded)),
                items: _divisi
                    .map((d) => DropdownMenuItem(value: d.id, child: Text(d.nama)))
                    .toList(),
                onChanged: (v) => setState(() => _divisiId = v),
                validator: (v) => v == null ? 'Pilih divisi' : null,
              ),
              const SizedBox(height: Gap.l),
              PrimaryButton(
                  label: 'Simpan Perubahan',
                  icon: Icons.save_rounded,
                  loading: _saving,
                  onPressed: _simpan),
            ]),
          ),
        ),
      ),
    );
  }
}
