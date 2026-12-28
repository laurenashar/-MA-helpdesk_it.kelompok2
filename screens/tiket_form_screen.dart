import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../services/photo_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Karyawan membuat tiket baru (status awal: dibuka) dan boleh melampirkan
/// foto kendala dari kamera atau galeri (F6). Layar yang sama dipakai untuk
/// mengubah tiket selama statusnya masih Dibuka.
class TiketFormScreen extends StatefulWidget {
  final Tiket? tiket; // null = tiket baru
  const TiketFormScreen({super.key, this.tiket});

  @override
  State<TiketFormScreen> createState() => _TiketFormScreenState();
}

class _TiketFormScreenState extends State<TiketFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _judul = TextEditingController(text: widget.tiket?.judul);
  late final _deskripsi = TextEditingController(text: widget.tiket?.deskripsi);
  bool get _edit => widget.tiket != null;
  List<Kategori> _kategori = [];
  List<Aset> _aset = [];
  late int? _kategoriId = widget.tiket?.kategoriId;
  late int? _asetId = widget.tiket?.asetId;
  late String? _fotoPath = widget.tiket?.fotoPath;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadMaster();
  }

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _loadMaster() async {
    final k = await AppRepository.instance.getKategori();
    final a = await AppRepository.instance.getAset();
    if (mounted) {
      setState(() {
        _kategori = k;
        _aset = a;
        _loading = false;
      });
    }
  }

  Future<void> _pilihFoto(ImageSource source) async {
    try {
      final path = await PhotoService.ambilFoto(source);
      if (path != null && mounted) setState(() => _fotoPath = path);
    } catch (_) {
      if (mounted) {
        tampilPesan(context, 'Gagal mengambil foto. Periksa izin kamera.', error: true);
      }
    }
  }

  void _sheetFoto() {
    Widget opsi(IconData icon, String label, ImageSource src) => Expanded(
          child: AppCard(
            onTap: () {
              Navigator.pop(context);
              _pilihFoto(src);
            },
            padding: const EdgeInsets.symmetric(vertical: Gap.l),
            child: Column(children: [
              IconBubble(icon, context.cs.primary, size: 56),
              const SizedBox(height: Gap.s),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            ]),
          ),
        );
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Lampirkan foto kendala',
                style: TextStyle(fontSize: TipeTeks.subjudul, fontWeight: FontWeight.w800)),
            const SizedBox(height: Gap.m),
            Row(children: [
              opsi(Icons.photo_camera_rounded, 'Kamera', ImageSource.camera),
              const SizedBox(width: Gap.m),
              opsi(Icons.photo_library_rounded, 'Galeri', ImageSource.gallery),
            ]),
          ]),
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = AppRepository.instance;
      final actor = AuthController.instance.user!;
      if (_edit) {
        await repo.updateTiket(
          id: widget.tiket!.id,
          judul: _judul.text.trim(),
          deskripsi: _deskripsi.text.trim(),
          kategoriId: _kategoriId!,
          asetId: _asetId!,
          actor: actor,
          fotoPath: _fotoPath,
        );
      } else {
        await repo.createTiket(
          judul: _judul.text.trim(),
          deskripsi: _deskripsi.text.trim(),
          kategoriId: _kategoriId!,
          asetId: _asetId!,
          actor: actor,
          fotoPath: _fotoPath,
        );
      }
      if (!mounted) return;
      tampilPesan(context,
          _edit ? 'Perubahan tiket disimpan' : 'Tiket berhasil dikirim dengan status Dibuka');
      Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) {
        tampilPesan(context, e.message, error: true);
        setState(() => _saving = false);
      }
    } catch (e) {
      if (mounted) {
        tampilPesan(context, 'Gagal menyimpan tiket', error: true);
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_edit ? 'Ubah Tiket' : 'Buat Tiket'),
          actions: [RoleBadge(AuthController.instance.user!)]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_kategori.isEmpty || _aset.isEmpty)
              ? const EmptyState(
                  icon: Icons.warning_amber_rounded,
                  message:
                      'Data kategori atau aset masih kosong.\nMinta teknisi untuk menambahkannya terlebih dahulu.')
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(Gap.m),
                  child: ResponsiveBody(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _Label('1', 'Apa kendalanya?'),
                          TextFormField(
                            controller: _judul,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                                labelText: 'Judul kendala',
                                hintText: 'Contoh: Printer tidak bisa mencetak',
                                prefixIcon: Icon(Icons.title_rounded)),
                            validator: (v) {
                              final s = v?.trim() ?? '';
                              if (s.isEmpty) return 'Judul wajib diisi';
                              if (s.length < 5) return 'Judul minimal 5 karakter';
                              return null;
                            },
                          ),
                          const SizedBox(height: Gap.m),
                          TextFormField(
                            controller: _deskripsi,
                            maxLines: 4,
                            maxLength: 500,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                                labelText: 'Deskripsi kendala',
                                hintText: 'Jelaskan apa yang terjadi',
                                alignLabelWithHint: true),
                            validator: (v) {
                              final s = v?.trim() ?? '';
                              if (s.isEmpty) return 'Deskripsi wajib diisi';
                              if (s.length < 10) return 'Deskripsi minimal 10 karakter';
                              return null;
                            },
                          ),
                          const _Label('2', 'Kategori & aset'),
                          DropdownButtonFormField<int>(
                            initialValue: _kategoriId,
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(16),
                            decoration: const InputDecoration(
                                labelText: 'Kategori masalah',
                                prefixIcon: Icon(Icons.category_outlined)),
                            items: _kategori
                                .map((k) =>
                                    DropdownMenuItem(value: k.id, child: Text(k.nama)))
                                .toList(),
                            onChanged: (v) => setState(() => _kategoriId = v),
                            validator: (v) => v == null ? 'Pilih kategori' : null,
                          ),
                          const SizedBox(height: Gap.m),
                          DropdownButtonFormField<int>(
                            initialValue: _asetId,
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(16),
                            decoration: const InputDecoration(
                                labelText: 'Aset yang bermasalah',
                                prefixIcon: Icon(Icons.computer_rounded)),
                            items: _aset
                                .map((a) => DropdownMenuItem(
                                    value: a.id,
                                    child: Text('${a.kode} - ${a.nama}',
                                        overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) => setState(() => _asetId = v),
                            validator: (v) => v == null ? 'Pilih aset' : null,
                          ),
                          const _Label('3', 'Foto kendala (opsional)'),
                          _kotakFoto(),
                          const SizedBox(height: Gap.l),
                          PrimaryButton(
                            label: _edit ? 'Simpan Perubahan' : 'Kirim Tiket',
                            icon: _edit ? Icons.save_rounded : Icons.send_rounded,
                            loading: _saving,
                            onPressed: _simpan,
                          ),
                          const SizedBox(height: Gap.m),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _kotakFoto() {
    final c = context.cs.primary;
    if (_fotoPath == null) {
      return InkWell(
        onTap: _sheetFoto,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            color: c.withValues(alpha: context.isDark ? 0.12 : 0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_a_photo_rounded, color: c, size: 34),
            const SizedBox(height: Gap.s),
            Text('Ketuk untuk ambil foto',
                style: TextStyle(color: c, fontWeight: FontWeight.w700)),
            Text('Kamera atau galeri', style: TextStyle(color: context.muted, fontSize: TipeTeks.keterangan)),
          ]),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(children: [
        Image.file(File(_fotoPath!),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
                height: 200,
                color: context.cs.surfaceContainerHighest,
                alignment: Alignment.center,
                child: Icon(Icons.image_not_supported_outlined, color: context.muted))),
        Positioned(
          right: Gap.s,
          top: Gap.s,
          child: Row(children: [
            IconButton.filledTonal(
                tooltip: 'Ganti foto',
                onPressed: _sheetFoto,
                icon: const Icon(Icons.refresh_rounded)),
            const SizedBox(width: Gap.xs),
            IconButton.filledTonal(
                tooltip: 'Hapus foto',
                onPressed: () => setState(() => _fotoPath = null),
                icon: const Icon(Icons.delete_outline_rounded)),
          ]),
        ),
      ]),
    );
  }
}

/// Judul bagian form bernomor (memecah form panjang jadi langkah kecil).
class _Label extends StatelessWidget {
  final String nomor;
  final String teks;
  const _Label(this.nomor, this.teks);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Gap.s, bottom: Gap.m),
        child: Row(children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: context.cs.primary,
            child: Text(nomor,
                style: TextStyle(
                    color: context.cs.onPrimary, fontSize: TipeTeks.keterangan, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: Gap.s),
          Text(teks, style: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w800)),
        ]),
      );
}
