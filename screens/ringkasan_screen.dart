import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Ringkasan admin (F5). Hanya teknisi; repository juga menolak karyawan.
class RingkasanScreen extends StatefulWidget {
  const RingkasanScreen({super.key});

  @override
  State<RingkasanScreen> createState() => _RingkasanScreenState();
}

class _RingkasanScreenState extends State<RingkasanScreen> {
  AppUser get _user => AuthController.instance.user!;
  late Future<Ringkasan> _future = AppRepository.instance.getRingkasan(_user);

  Future<void> _refresh() async {
    setState(() => _future = AppRepository.instance.getRingkasan(_user));
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Ringkasan>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return const EmptyState(
                icon: Icons.lock_outline_rounded,
                message: 'Halaman ini hanya untuk teknisi');
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final r = snap.data!;
          final selesai = r.perStatus[TiketStatus.selesai] ?? 0;
          final persen = r.totalTiket == 0 ? 0 : (selesai * 100 / r.totalTiket).round();
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(padding: EdgeInsets.zero, children: [
              HeroHeader(
                role: _user.role,
                subtitle: 'Kondisi layanan IT',
                title: 'Ringkasan',
                trailing: RoleBadge(_user, onHeader: true),
                bottom: Row(children: [
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: r.totalTiket),
                    duration: const Duration(milliseconds: 700),
                    builder: (_, v, __) => Text('$v',
                        style: const TextStyle(
                            color: Colors.white, fontSize: TipeTeks.angkaBesar, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Total tiket',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      Text('$persen% sudah selesai',
                          style: const TextStyle(color: Colors.white70)),
                    ]),
                  ),
                ]),
              ),
              ResponsiveBody(
                maxWidth: 720,
                child: Padding(
                  padding: const EdgeInsets.all(Gap.m),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SectionTitle('Tiket per status'),
                    LayoutBuilder(builder: (context, c) {
                      final kartu = [for (final s in TiketStatus.urutan) _status(s, r)];
                      // Responsive: 3 kolom di layar lebar, bertumpuk di HP.
                      if (c.maxWidth >= 560) {
                        return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < kartu.length; i++) ...[
                                Expanded(child: kartu[i]),
                                if (i < kartu.length - 1) const SizedBox(width: Gap.s),
                              ]
                            ]);
                      }
                      return Column(children: kartu);
                    }),
                    const SectionTitle('Data master'),
                    Row(children: [
                      Expanded(child: _tile(Icons.computer_rounded, 'Aset', r.totalAset)),
                      const SizedBox(width: Gap.s),
                      Expanded(
                          child: _tile(Icons.category_rounded, 'Kategori', r.totalKategori)),
                      const SizedBox(width: Gap.s),
                      Expanded(
                          child: _tile(Icons.people_alt_rounded, 'Karyawan', r.totalKaryawan)),
                    ]),
                  ]),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _status(String s, Ringkasan r) {
    final n = r.perStatus[s] ?? 0;
    final persen = r.totalTiket == 0 ? 0.0 : n / r.totalTiket;
    final c = statusColor(s, dark: context.isDark);
    return AppCard(
      child: Row(children: [
        IconBubble(statusIcon(s), c),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(TiketStatus.label(s),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Text('$n',
                  style: TextStyle(fontSize: TipeTeks.judul, fontWeight: FontWeight.w800, color: c)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: persen),
                duration: const Duration(milliseconds: 700),
                builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    color: c,
                    backgroundColor: c.withValues(alpha: 0.14)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _tile(IconData icon, String label, int n) {
    final c = context.cs.primary;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: Gap.m, horizontal: Gap.s),
      child: Column(children: [
        IconBubble(icon, c, size: 40),
        const SizedBox(height: Gap.s),
        Text('$n', style: TextStyle(fontSize: TipeTeks.headline, fontWeight: FontWeight.w800, color: c)),
        Text(label, style: TextStyle(color: context.muted, fontSize: TipeTeks.keterangan)),
      ]),
    );
  }
}
