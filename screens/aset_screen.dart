import 'dart:async';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// CRUD data master 2: Aset, lengkap dengan pencarian (F4).
class AsetScreen extends StatefulWidget {
  const AsetScreen({super.key});

  @override
  State<AsetScreen> createState() => _AsetScreenState();
}

class _AsetScreenState extends State<AsetScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<Aset> _data = [];
  bool _loading = true;

  bool get _teknisi => AuthController.instance.user!.isTeknisi;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final d = await AppRepository.instance.getAset(query: _search.text);
    if (mounted) {
      setState(() {
        _data = d;
        _loading = false;
      });
    }
  }

  Future<void> _form([Aset? a]) async {
    final hasil = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => AsetFormScreen(aset: a)));
    if (hasil == true) {
      _load();
      if (mounted) tampilPesan(context, a == null ? 'Aset ditambahkan' : 'Aset diperbarui');
    }
  }

  Future<void> _hapus(Aset a) async {
    final ya = await konfirmasi(context,
        judul: 'Hapus aset?',
        pesan: 'Aset "${a.nama}" akan dihapus permanen.',
        aksi: 'Hapus',
        icon: Icons.delete_outline_rounded,
        bahaya: true);
    if (!ya) return;
    try {
      await AppRepository.instance.deleteAset(a.id!, AuthController.instance.user!);
      _load();
      if (mounted) tampilPesan(context, 'Aset dihapus');
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Aset'), actions: [RoleBadge(AuthController.instance.user!)]),
      floatingActionButton: _teknisi
          ? FloatingActionButton.extended(
              onPressed: _form,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'))
          : null,
      body: Column(children: [
        ResponsiveBody(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.s),
            child: Column(children: [
              if (!_teknisi)
                const Padding(
                  padding: EdgeInsets.only(bottom: Gap.s),
                  child: InfoBanner(Icons.visibility_outlined,
                      'Mode baca saja. Perubahan data dilakukan oleh teknisi.'),
                ),
              TextField(
                controller: _search,
                onChanged: (_) {
                  setState(() {});
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 300), _load);
                },
                decoration: InputDecoration(
                  hintText: 'Cari kode, nama, atau divisi',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            _load();
                          }),
                ),
              ),
            ]),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _data.isEmpty
                  ? EmptyState(
                      icon: _search.text.isEmpty
                          ? Icons.computer_rounded
                          : Icons.search_off_rounded,
                      message: _search.text.isEmpty
                          ? 'Belum ada data aset'
                          : 'Aset tidak ditemukan')
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(Gap.m, Gap.xs, Gap.m, 100),
                      children: [
                        ResponsiveBody(
                            child: Column(children: [for (final a in _data) _item(a)])),
                      ],
                    ),
        ),
      ]),
    );
  }

  Widget _item(Aset a) => AppCard(
        // Ketuk kartu: teknisi membuka form ubah, karyawan melihat detail.
        onTap: () => _teknisi
            ? _form(a)
            : tampilDetail(context, icon: Icons.computer_rounded, judul: a.nama, baris: [
                InfoRow(Icons.qr_code_rounded, 'Kode', a.kode),
                InfoRow(Icons.apartment_rounded, 'Divisi', a.divisiNama ?? '-'),
                InfoRow(Icons.notes_rounded, 'Keterangan',
                    a.keterangan.isEmpty ? '-' : a.keterangan),
              ]),
        child: Row(children: [
          IconBubble(Icons.computer_rounded, context.cs.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: TipeTeks.judulKartu)),
              Text('${a.kode} • ${a.divisiNama ?? '-'}',
                  style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
            ]),
          ),
          if (_teknisi) ...[
            IconButton.filledTonal(
                tooltip: 'Ubah', onPressed: () => _form(a), icon: const Icon(Icons.edit_rounded)),
            const SizedBox(width: Gap.xs),
            IconButton(
                tooltip: 'Hapus',
                onPressed: () => _hapus(a),
                icon: Icon(Icons.delete_outline_rounded, color: context.cs.error)),
          ] else
            Icon(Icons.chevron_right_rounded, color: context.muted),
        ]),
      );
}

class AsetFormScreen extends StatefulWidget {
  final Aset? aset;
  const AsetFormScreen({super.key, this.aset});

  @override
  State<AsetFormScreen> createState() => _AsetFormScreenState();
}

class _AsetFormScreenState extends State<AsetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _kode = TextEditingController(text: widget.aset?.kode);
  late final _nama = TextEditingController(text: widget.aset?.nama);
  late final _ket = TextEditingController(text: widget.aset?.keterangan);
  List<Divisi> _divisi = [];
  int? _divisiId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _divisiId = widget.aset?.divisiId;
    AppRepository.instance.getDivisi().then((d) {
      if (mounted) setState(() => _divisi = d);
    });
  }

  @override
  void dispose() {
    _kode.dispose();
    _nama.dispose();
    _ket.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await AppRepository.instance.saveAset(
          Aset(
            id: widget.aset?.id,
            kode: _kode.text.trim().toUpperCase(),
            nama: _nama.text.trim(),
            keterangan: _ket.text.trim(),
            divisiId: _divisiId!,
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
    final edit = widget.aset != null;
    return Scaffold(
      appBar: AppBar(title: Text(edit ? 'Ubah Aset' : 'Tambah Aset')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.m),
        child: ResponsiveBody(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _kode,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                      labelText: 'Kode aset',
                      hintText: 'Contoh: LPT-003',
                      prefixIcon: Icon(Icons.qr_code_rounded)),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Kode aset wajib diisi';
                    if (!RegExp(r'^[A-Za-z0-9\-]{3,15}$').hasMatch(s)) {
                      return 'Gunakan 3-15 huruf, angka, atau tanda -';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _nama,
                  decoration: const InputDecoration(
                      labelText: 'Nama aset', prefixIcon: Icon(Icons.computer_rounded)),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Nama aset wajib diisi';
                    if (s.length < 3) return 'Minimal 3 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: Gap.m),
                DropdownButtonFormField<int>(
                  initialValue: _divisiId,
                  borderRadius: BorderRadius.circular(16),
                  decoration: const InputDecoration(
                      labelText: 'Divisi', prefixIcon: Icon(Icons.apartment_rounded)),
                  items: _divisi
                      .map((d) => DropdownMenuItem(value: d.id, child: Text(d.nama)))
                      .toList(),
                  onChanged: (v) => setState(() => _divisiId = v),
                  validator: (v) => v == null ? 'Pilih divisi' : null,
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _ket,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Keterangan (opsional)', alignLabelWithHint: true),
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
