import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_controller.dart';
import 'services/theme_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID'); // nama bulan berbahasa Indonesia
  await ThemeController.instance.init(); // pilihan terang/gelap
  await AuthController.instance.init(); // pulihkan sesi login (T4)
  runApp(const HelpdeskApp());
}

class HelpdeskApp extends StatelessWidget {
  const HelpdeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.instance;
    final tema = ThemeController.instance;
    // Tema dan layar ikut berganti otomatis saat login/logout, warna tema
    // mengikuti role pengguna, dan mode terang/gelap mengikuti pilihan.
    return ListenableBuilder(
      listenable: Listenable.merge([auth, tema]),
      builder: (context, _) => MaterialApp(
        title: 'Helpdesk IT',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(auth.user?.role, Brightness.light),
        darkTheme: AppTheme.build(auth.user?.role, Brightness.dark),
        themeMode: tema.mode,
        themeAnimationDuration: const Duration(milliseconds: 300),
        // Ukuran huruf mengikuti skala tipografi aplikasi (TipeTeks) dan
        // pengaturan ukuran font di HP, dibatasi 100%-130% agar tata letak
        // tetap rapi dan teks tidak terlalu kecil.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(minScaleFactor: 1.0, maxScaleFactor: 1.3)),
          child: child!,
        ),
        home: const _Root(),
      ),
    );
  }
}

/// Memilih layar awal sesuai sesi: Login bila belum masuk, menu utama bila
/// sudah. Berganti langsung saat login/logout.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthController.instance,
      builder: (context, _) {
        final u = AuthController.instance.user;
        return u == null
            ? const LoginScreen()
            : HomeShell(key: ValueKey('home-${u.id}'));
      },
    );
  }
}
