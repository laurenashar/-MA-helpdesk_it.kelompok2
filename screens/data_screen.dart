import 'package:flutter/material.dart';

import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'aset_screen.dart';
import 'divisi_screen.dart';
import 'kategori_screen.dart';

/// Menu data master. Karyawan hanya bisa melihat; teknisi bisa mengubah.
class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final u = AuthController.instance.user!;
    final c = context.cs.primary;

    Widget tile(IconData icon, String judul, String sub, String tag, Widget page) =>
        AppCard(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
          child: Row(children: [
            IconBubble(icon, c, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(judul,
                    style: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(color: context.muted, fontSize: TipeTeks.isiKecil)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(tag,
                  style: TextStyle(color: c, fontSize: TipeTeks.keterangan, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: context.muted),
          ]),
        );

    final ubah = u.isTeknisi ? 'Kelola' : 'Lihat';
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        HeroHeader(
          role: u.role,
          subtitle: 'Referensi untuk membuat tiket',
          title: 'Data Master',
          trailing: RoleBadge(u, onHeader: true),
        ),
        ResponsiveBody(
          child: Padding(
            padding: const EdgeInsets.all(Gap.m),
            child: Column(children: [
              InfoBanner(
                  u.isTeknisi ? Icons.edit_note_rounded : Icons.visibility_outlined,
                  u.isTeknisi
                      ? 'Anda dapat menambah, mengubah, dan menghapus kategori dan aset.'
                      : 'Mode baca saja. Perubahan data dilakukan oleh teknisi.'),
              const SizedBox(height: Gap.s),
              tile(Icons.category_rounded, 'Kategori Masalah',
                  'Jenis kendala IT yang dapat dilaporkan', ubah, const KategoriScreen()),
              tile(Icons.computer_rounded, 'Aset', 'Perangkat dan inventaris kantor', ubah,
                  const AsetScreen()),
              tile(Icons.apartment_rounded, 'Divisi', 'Data referensi divisi perusahaan',
                  'Lihat', const DivisiScreen()),
            ]),
          ),
        ),
      ]),
    );
  }
}
