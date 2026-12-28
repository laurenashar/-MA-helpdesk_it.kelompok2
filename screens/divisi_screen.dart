import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';
import '../services/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Data referensi: cukup ditampilkan (tanpa CRUD) untuk kedua role.
class DivisiScreen extends StatelessWidget {
  const DivisiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Divisi'), actions: [RoleBadge(AuthController.instance.user!)]),
      body: FutureBuilder<List<Divisi>>(
        future: AppRepository.instance.getDivisi(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!;
          if (data.isEmpty) {
            return const EmptyState(
                icon: Icons.apartment_rounded, message: 'Belum ada data divisi');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
            children: [
              ResponsiveBody(
                child: Column(children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: Gap.s),
                    child: InfoBanner(Icons.info_outline_rounded,
                        'Data referensi: hanya ditampilkan, tidak dapat diubah.'),
                  ),
                  for (final d in data)
                    AppCard(
                      child: Row(children: [
                        IconBubble(Icons.apartment_rounded, context.cs.primary),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(d.nama,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: TipeTeks.judulKartu)),
                        ),
                        Text('${d.jumlahAset} aset', style: TextStyle(color: context.muted)),
                      ]),
                    ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}
