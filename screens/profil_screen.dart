import 'package:flutter/material.dart';

import '../services/auth_controller.dart';
import '../services/theme_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'profil_edit_screen.dart';

/// Profil: data akun, ubah profil, pilihan tema, dan logout.
/// Sama untuk kedua role. Lupa password tersedia di layar Login.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dibangun ulang saat profil diubah (nama/email/divisi terbaru).
    return ListenableBuilder(
        listenable: AuthController.instance, builder: (context, _) => _isi(context));
  }

  Widget _isi(BuildContext context) {
    final u = AuthController.instance.user;
    if (u == null) return const SizedBox();
    final tema = ThemeController.instance;

    Widget menu(IconData icon, String judul, String sub, Widget page) => AppCard(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
          child: Row(children: [
            IconBubble(icon, context.cs.primary, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(judul, style: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w700)),
                Text(sub, style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: context.muted),
          ]),
        );

    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        HeroHeader(
          role: u.role,
          subtitle: 'Akun saya',
          title: 'Profil',
          trailing: RoleBadge(u, onHeader: true),
          bottom: Row(children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: Colors.white,
              child: Text(u.nama.isEmpty ? '?' : u.nama[0].toUpperCase(),
                  style: TextStyle(
                      fontSize: TipeTeks.display,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.roleColor(u.role))),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.nama,
                    style: const TextStyle(
                        color: Colors.white, fontSize: TipeTeks.judul, fontWeight: FontWeight.w800)),
                Text(u.email, style: const TextStyle(color: Colors.white70)),
              ]),
            ),
          ]),
        ),
        ResponsiveBody(
          child: Padding(
            padding: const EdgeInsets.all(Gap.m),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppCard(
                child: Column(children: [
                  InfoRow(Icons.badge_outlined, 'Role', u.roleLabel),
                  InfoRow(Icons.apartment_rounded, 'Divisi', u.divisiNama ?? '-'),
                ]),
              ),
              const SectionTitle('Akun'),
              menu(Icons.manage_accounts_rounded, 'Ubah Profil', 'Nama, email, dan divisi',
                  const ProfilEditScreen()),
              const SectionTitle('Tampilan'),
              ListenableBuilder(
                listenable: tema,
                builder: (context, _) => AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const Text('Tema', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: Gap.s),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded),
                            label: Text('Otomatis')),
                        ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded),
                            label: Text('Terang')),
                        ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded),
                            label: Text('Gelap')),
                      ],
                      selected: {tema.mode},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => tema.set(s.first),
                    ),
                    const SizedBox(height: Gap.xs),
                    Text('Otomatis: mengikuti pengaturan mode gelap di HP.',
                        style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
                  ]),
                ),
              ),
              const SizedBox(height: Gap.l),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: context.cs.error,
                    side: BorderSide(
                        color: context.cs.error.withValues(alpha: 0.5), width: 1.5)),
                onPressed: () async {
                  final ya = await konfirmasi(context,
                      judul: 'Keluar dari akun?',
                      pesan: 'Anda perlu login lagi untuk membuka aplikasi.',
                      aksi: 'Keluar',
                      icon: Icons.logout_rounded,
                      bahaya: true);
                  if (ya) await AuthController.instance.logout();
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
              const SizedBox(height: Gap.l),
            ]),
          ),
        ),
      ]),
    );
  }
}
