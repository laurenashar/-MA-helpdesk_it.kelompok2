import 'dart:async';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'tiket_detail_screen.dart';
import 'tiket_form_screen.dart';

/// Daftar tiket + pencarian (F4) + riwayat per pengguna (F3).
/// Karyawan hanya menerima tiketnya sendiri (dijamin di repository);
/// teknisi menerima semua tiket.
class TiketListScreen extends StatefulWidget {
  const TiketListScreen({super.key});

  @override
  State<TiketListScreen> createState() => _TiketListScreenState();
}

class _TiketListScreenState extends State<TiketListScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<Tiket> _data = [];
  Map<String, int> _jumlah = {};
  String? _filter; // null = semua
  bool _loading = true;

  AppUser get _user => AuthController.instance.user!;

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
    final repo = AppRepository.instance;
    final semua = await repo.getTiket(actor: _user);
    final data = await repo.getTiket(actor: _user, query: _search.text, status: _filter);
    if (mounted) {
      setState(() {
        _jumlah = {
          for (final s in TiketStatus.urutan) s: semua.where((t) => t.status == s).length
        };
        _data = data;
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String _) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _buka(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final filtering = _search.text.isNotEmpty || _filter != null;
    final namaDepan = _user.nama.split(' ').first;
    return Scaffold(
      floatingActionButton: _user.isTeknisi
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _buka(const TiketFormScreen()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Tiket'),
            ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: HeroHeader(
              role: _user.role,
              subtitle: 'Halo, $namaDepan',
              title: _user.isTeknisi ? 'Semua Tiket' : 'Tiket Saya',
              trailing: RoleBadge(_user, onHeader: true),
              bottom: Row(children: [
                HeaderStat('Dibuka', _jumlah[TiketStatus.dibuka] ?? 0,
                    statusIcon(TiketStatus.dibuka)),
                const SizedBox(width: Gap.s),
                HeaderStat('Ditangani', _jumlah[TiketStatus.ditangani] ?? 0,
                    statusIcon(TiketStatus.ditangani)),
                const SizedBox(width: Gap.s),
                HeaderStat('Selesai', _jumlah[TiketStatus.selesai] ?? 0,
                    statusIcon(TiketStatus.selesai)),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveBody(
              maxWidth: 720,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.m, Gap.m, Gap.m, 0),
                child: Column(children: [
                  TextField(
                    controller: _search,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: _user.isTeknisi
                          ? 'Cari judul, kategori, aset, pelapor'
                          : 'Cari judul, kategori, atau aset',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _search.clear();
                                _load();
                              },
                            ),
                    ),
                  ),
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _chip('Semua', null),
                        for (final s in TiketStatus.urutan)
                          _chip('${TiketStatus.label(s)} (${_jumlah[s] ?? 0})', s),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (_data.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: filtering ? Icons.search_off_rounded : Icons.inbox_rounded,
                message: filtering
                    ? 'Tidak ada tiket yang cocok dengan pencarian'
                    : _user.isTeknisi
                        ? 'Belum ada tiket masuk'
                        : 'Belum ada tiket.\nLaporkan kendala IT Anda sekarang.',
                actionLabel: (!filtering && !_user.isTeknisi) ? 'Buat Tiket' : null,
                onAction: () => _buka(const TiketFormScreen()),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 100),
              sliver: SliverList.builder(
                itemCount: _data.length,
                itemBuilder: (_, i) => ResponsiveBody(
                  maxWidth: 720,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.m),
                    child: _Muncul(index: i, child: _item(_data[i])),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _chip(String label, String? value) {
    final dipilih = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: Gap.s, top: Gap.s, bottom: Gap.s),
      child: ChoiceChip(
        label: Text(label),
        selected: dipilih,
        showCheckmark: false,
        labelStyle: TextStyle(
            fontWeight: FontWeight.w700,
            color: dipilih ? context.cs.onPrimary : context.cs.onSurface),
        onSelected: (_) {
          setState(() => _filter = value);
          _load();
        },
      ),
    );
  }

  Widget _item(Tiket t) {
    final c = statusColor(t.status, dark: context.isDark);
    return AppCard(
      onTap: () => _buka(TiketDetailScreen(tiketId: t.id)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBubble(statusIcon(t.status), c),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(t.kode,
                  style: TextStyle(
                      color: context.muted, fontWeight: FontWeight.w700, fontSize: TipeTeks.keterangan)),
              const Spacer(),
              StatusChip(t.status),
            ]),
            const SizedBox(height: 6),
            Text(t.judul,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${t.kategoriNama} • ${t.asetKode}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
            const SizedBox(height: 8),
            Row(children: [
              Icon(_user.isTeknisi ? Icons.person_outline_rounded : Icons.schedule_rounded,
                  size: 15, color: context.muted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                    _user.isTeknisi
                        ? '${t.pembuatNama} • ${formatTanggal(t.tanggalDibuka)}'
                        : formatTanggal(t.tanggalDibuka),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.muted, fontSize: TipeTeks.keterangan)),
              ),
              Icon(Icons.chevron_right_rounded, color: context.muted),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// Animasi muncul bertahap untuk tiap item daftar (microinteraction).
class _Muncul extends StatelessWidget {
  final int index;
  final Widget child;
  const _Muncul({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 250 + (index.clamp(0, 8) * 40)),
      curve: Curves.easeOut,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}
