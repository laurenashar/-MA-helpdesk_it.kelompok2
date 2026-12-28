import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// CRUD data master 1: Kategori Masalah. Tombol aksi hanya untuk teknisi.
class KategoriScreen extends StatefulWidget {
  const KategoriScreen({super.key});

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  List<Kategori> _data = [];
  bool _loading = true;

  bool get _teknisi => AuthController.instance.user!.isTeknisi;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await AppRepository.instance.getKategori();
    if (mounted) {
      setState(() {
        _data = d;
        _loading = false;
      });
    }
  }

  Future<void> _form([Kategori? k]) async {
    final hasil = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => KategoriFormScreen(kategori: k)));
    if (hasil == true) {
      _load();
      if (mounted) tampilPesan(context, k == null ? 'Kategori ditambahkan' : 'Kategori diperbarui');
    }
  }

  Future<void> _hapus(Kategori k) async {
    final ya = await konfirmasi(context,
        judul: 'Hapus kategori?',
        pesan: 'Kategori "${k.nama}" akan dihapus permanen.',
        aksi: 'Hapus',
        icon: Icons.delete_outline_rounded,
        bahaya: true);
    if (!ya) return;
    try {
      await AppRepository.instance.deleteKategori(k.id!, AuthController.instance.user!);
      _load();
      if (mounted) tampilPesan(context, 'Kategori dihapus');
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Kategori Masalah'),
          actions: [RoleBadge(AuthController.instance.user!)]),
      floatingActionButton: _teknisi
          ? FloatingActionButton.extended(
              onPressed: _form,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'))
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _data.isEmpty
              ? EmptyState(
                  icon: Icons.category_outlined,
                  message: 'Belum ada kategori masalah',
                  actionLabel: _teknisi ? 'Tambah Kategori' : null,
                  onAction: _teknisi ? _form : null)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, 100),
                  children: [
                    ResponsiveBody(
                      child: Column(children: [
                        if (!_teknisi)
                          const Padding(
                            padding: EdgeInsets.only(bottom: Gap.s),
                            child: InfoBanner(Icons.visibility_outlined,
                                'Mode baca saja. Perubahan data dilakukan oleh teknisi.'),
                          ),
                        for (final k in _data) _item(k),
                      ]),
                    ),
                  ],
                ),
    );
  }

  Widget _item(Kategori k) => AppCard(
        // Ketuk kartu: teknisi membuka form ubah, karyawan melihat detail.
        onTap: () => _teknisi
            ? _form(k)
            : tampilDetail(context, icon: Icons.category_rounded, judul: k.nama, baris: [
                InfoRow(Icons.notes_rounded, 'Deskripsi',
                    k.deskripsi.isEmpty ? '-' : k.deskripsi),
              ]),
        child: Row(children: [
          IconBubble(Icons.category_rounded, context.cs.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(k.nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: TipeTeks.judulKartu)),
              if (k.deskripsi.isNotEmpty)
                Text(k.deskripsi, style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
            ]),
          ),
          if (_teknisi) ...[
            IconButton.filledTonal(
                tooltip: 'Ubah', onPressed: () => _form(k), icon: const Icon(Icons.edit_rounded)),
            const SizedBox(width: Gap.xs),
            IconButton(
                tooltip: 'Hapus',
                onPressed: () => _hapus(k),
                icon: Icon(Icons.delete_outline_rounded, color: context.cs.error)),
          ] else
            Icon(Icons.chevron_right_rounded, color: context.muted),
        ]),
      );
}

class KategoriFormScreen extends StatefulWidget {
  final Kategori? kategori;
  const KategoriFormScreen({super.key, this.kategori});

  @override
  State<KategoriFormScreen> createState() => _KategoriFormScreenState();
}

class _KategoriFormScreenState extends State<KategoriFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.kategori?.nama);
  late final _deskripsi = TextEditingController(text: widget.kategori?.deskripsi);
  bool _saving = false;

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await AppRepository.instance.saveKategori(
          Kategori(
            id: widget.kategori?.id,
            nama: _nama.text.trim(),
            deskripsi: _deskripsi.text.trim(),
          ),
          AuthController.instance.user!);
      if (mounted) Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) {
        tampilPesan(context, e.message, error: true);
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.kategori != null;
    return Scaffold(
      appBar: AppBar(title: Text(edit ? 'Ubah Kategori' : 'Tambah Kategori')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: ResponsiveBody(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Nama kategori', prefixIcon: Icon(Icons.category_outlined)),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Nama kategori wajib diisi';
                    if (s.length < 3) return 'Minimal 3 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _deskripsi,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Deskripsi (opsional)', alignLabelWithHint: true),
                ),
                const SizedBox(height: Gap.l),
                PrimaryButton(
                    label: 'Simpan',
                    icon: Icons.save_rounded,
                    loading: _saving,
                    onPressed: _simpan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
