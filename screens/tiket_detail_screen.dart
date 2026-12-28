import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'tiket_form_screen.dart';

/// Detail tiket: foto kendala (F6), progres status, riwayat, dan tombol aksi
/// untuk teknisi (mengubah status satu tahap, F3).
/// Data kontak pelapor hanya tampil untuk teknisi.
class TiketDetailScreen extends StatefulWidget {
  final int tiketId;
  const TiketDetailScreen({super.key, required this.tiketId});

  @override
  State<TiketDetailScreen> createState() => _TiketDetailScreenState();
}

class _TiketDetailScreenState extends State<TiketDetailScreen> {
  Tiket? _tiket;
  List<TiketLog> _log = [];
  bool _loading = true;
  bool _busy = false;

  AppUser get _user => AuthController.instance.user!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await AppRepository.instance.getTiketById(widget.tiketId, _user);
    final l = await AppRepository.instance.getLog(widget.tiketId, _user);
    if (mounted) {
      setState(() {
        _tiket = t;
        _log = l;
        _loading = false;
      });
    }
  }

  Future<void> _majukan() async {
    final t = _tiket!;
    final berikut = TiketStatus.berikutnya(t.status)!;
    final catatan = TextEditingController();
    final c = statusColor(berikut, dark: context.isDark);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: IconBubble(statusIcon(berikut), c, size: 56),
        title: Text('Ubah status ke "${TiketStatus.label(berikut)}"?',
            textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Status hanya bisa maju satu tahap dan tidak bisa dikembalikan.',
              textAlign: TextAlign.center, style: TextStyle(color: ctx.muted)),
          const SizedBox(height: Gap.m),
          TextField(
            controller: catatan,
            maxLines: 3,
            decoration: const InputDecoration(
                labelText: 'Catatan teknisi (opsional)', alignLabelWithHint: true),
          ),
        ]),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: OutlinedButton.styleFrom(minimumSize: const Size(110, 46)),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(minimumSize: const Size(110, 46)),
              child: const Text('Ubah')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await AppRepository.instance
          .majukanStatus(tiketId: t.id, teknisi: _user, catatan: catatan.text);
      HapticFeedback.mediumImpact();
      await _load();
      if (mounted) tampilPesan(context, 'Status diubah menjadi ${TiketStatus.label(berikut)}');
    } on AppException catch (e) {
      if (mounted) tampilPesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _ubah() async {
    final hasil = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => TiketFormScreen(tiket: _tiket)));
    if (hasil == true) _load();
  }

  Future<void> _batalkan() async {
    final ya = await konfirmasi(context,
        judul: 'Batalkan tiket?',
        pesan: 'Tiket "${_tiket!.judul}" akan dihapus dan tidak bisa dikembalikan.',
        aksi: 'Batalkan',
        icon: Icons.delete_outline_rounded,
        bahaya: true);
    if (!ya) return;
    setState(() => _busy = true);
    try {
      await AppRepository.instance.deleteTiket(_tiket!.id, _user);
      if (!mounted) return;
      tampilPesan(context, 'Tiket dibatalkan');
      Navigator.pop(context);
    } on AppException catch (e) {
      if (mounted) {
        tampilPesan(context, e.message, error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _tiket;
    return Scaffold(
      appBar: AppBar(title: Text(t?.kode ?? 'Detail Tiket'), actions: [RoleBadge(_user)]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : t == null
              ? const EmptyState(
                  icon: Icons.lock_outline_rounded,
                  message: 'Tiket tidak ditemukan atau Anda tidak memiliki akses')
              : ListView(
                  padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
                  children: [
                    ResponsiveBody(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _isi(t)),
                    ),
                  ],
                ),
      bottomNavigationBar: (t == null) ? null : _aksi(t),
    );
  }

  List<Widget> _isi(Tiket t) => [
        AppCard(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.m, Gap.m, Gap.l),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(t.judul,
                    style: const TextStyle(fontSize: TipeTeks.judul, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: Gap.s),
              StatusChip(t.status),
            ]),
            const SizedBox(height: Gap.l),
            StatusStepper(t),
          ]),
        ),
        _foto(t),
        AppCard(
          child: Column(children: [
            InfoRow(Icons.category_outlined, 'Kategori', t.kategoriNama),
            InfoRow(Icons.computer_rounded, 'Aset', '${t.asetKode} - ${t.asetNama}'),
            InfoRow(Icons.person_outline_rounded, 'Pelapor', t.pembuatNama),
            InfoRow(Icons.engineering_outlined, 'Teknisi',
                t.teknisiNama ?? 'Belum ditangani'),
          ]),
        ),
        // Hanya terlihat oleh teknisi (privasi data pelapor).
        if (_user.isTeknisi)
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: context.cs.primary),
                const SizedBox(width: 6),
                Text('Kontak pelapor (hanya terlihat teknisi)',
                    style: TextStyle(
                        color: context.cs.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: TipeTeks.keterangan)),
              ]),
              InfoRow(Icons.email_outlined, 'Email', t.pembuatEmail ?? '-'),
              InfoRow(Icons.apartment_rounded, 'Divisi', t.pembuatDivisi ?? '-'),
            ]),
          ),
        const SectionTitle('Deskripsi'),
        AppCard(child: Text(t.deskripsi, style: const TextStyle(height: 1.5))),
        if (t.catatan.isNotEmpty) ...[
          const SectionTitle('Catatan teknisi'),
          InfoBanner(Icons.sticky_note_2_outlined, t.catatan,
              color: statusColor(TiketStatus.selesai, dark: context.isDark)),
        ],
        const SectionTitle('Riwayat status'),
        AppCard(
          child: Column(children: [
            for (var i = 0; i < _log.length; i++) _timeline(_log[i], i == _log.length - 1),
          ]),
        ),
        const SizedBox(height: Gap.l),
      ];

  Widget _timeline(TiketLog l, bool terakhir) {
    final c = statusColor(l.status, dark: context.isDark);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Column(children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: c.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(statusIcon(l.status), size: 16, color: c),
          ),
          if (!terakhir)
            Expanded(child: Container(width: 2, color: context.cs.outlineVariant)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: terakhir ? 0 : Gap.m, top: 3),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(TiketStatus.label(l.status),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('${l.userNama} • ${formatTanggal(l.tanggal)}',
                  style: TextStyle(color: context.muted, fontSize: TipeTeks.keterangan)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget? _aksi(Tiket t) {
    final berikut = TiketStatus.berikutnya(t.status);
    if (_user.isTeknisi) {
      if (berikut == null) return null; // sudah selesai: tombol hilang
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.m),
          child: PrimaryButton(
            label: TiketStatus.aksiLabel(t.status),
            icon: berikut == TiketStatus.selesai
                ? Icons.check_circle_rounded
                : Icons.build_circle_rounded,
            loading: _busy,
            onPressed: _majukan,
          ),
        ),
      );
    }
    // Karyawan: selama masih Dibuka, tiket boleh diubah atau dibatalkan.
    if (t.status == TiketStatus.dibuka) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.m),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: context.cs.error,
                    side: BorderSide(
                        color: context.cs.error.withValues(alpha: 0.5), width: 1.5)),
                onPressed: _busy ? null : _batalkan,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Batalkan'),
              ),
            ),
            const SizedBox(width: Gap.s),
            Expanded(
              child: PrimaryButton(
                  label: 'Ubah Tiket', icon: Icons.edit_rounded, onPressed: _ubah),
            ),
          ]),
        ),
      );
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.m),
        child: InfoBanner(
            berikut == null ? Icons.verified_rounded : Icons.info_outline_rounded,
            berikut == null
                ? 'Tiket Anda sudah selesai ditangani.'
                : 'Tiket sedang ditangani teknisi, tidak bisa diubah lagi.'),
      ),
    );
  }

  Widget _foto(Tiket t) {
    final path = t.fotoPath;
    final ada = path != null && File(path).existsSync();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ada
          ? InkWell(
              onTap: () => showDialog(
                context: context,
                builder: (_) => Dialog(
                  clipBehavior: Clip.antiAlias,
                  child: InteractiveViewer(child: Image.file(File(path))),
                ),
              ),
              child: Image.file(File(path),
                  height: 220, width: double.infinity, fit: BoxFit.cover),
            )
          : SizedBox(
              height: 110,
              width: double.infinity,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.image_not_supported_outlined, size: 34, color: context.muted),
                const SizedBox(height: 6),
                Text(path == null ? 'Tidak ada foto kendala' : 'Foto tidak ditemukan',
                    style: TextStyle(color: context.muted)),
              ]),
            ),
    );
  }
}
