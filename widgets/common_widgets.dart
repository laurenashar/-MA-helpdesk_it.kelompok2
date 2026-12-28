import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

// Format tanggal berbahasa Indonesia (mis. 10 Des 2026, 09:15).
// Data lokal id_ID diinisialisasi di main.dart.
final DateFormat _fmt = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
final DateFormat _fmtShort = DateFormat('dd MMM, HH:mm', 'id_ID');
String formatTanggal(DateTime d) => _fmt.format(d);
String formatSingkat(DateTime? d) => d == null ? '-' : _fmtShort.format(d);

extension ThemeX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Warna teks sekunder (abu) yang tetap terbaca di mode terang & gelap.
  Color get muted => cs.onSurfaceVariant;
}

// ------------------------------------------------------------- Status

/// Warna status berbeda dari warna role (biru/ungu) agar tidak tertukar.
/// Mode gelap memakai versi yang lebih terang agar kontras.
Color statusColor(String s, {bool dark = false}) {
  switch (s) {
    case TiketStatus.dibuka:
      return dark ? const Color(0xFFFFB74D) : const Color(0xFFE65100); // oranye
    case TiketStatus.ditangani:
      return dark ? const Color(0xFF4DD0E1) : const Color(0xFF00838F); // cyan
    case TiketStatus.selesai:
      return dark ? const Color(0xFF81C784) : const Color(0xFF2E7D32); // hijau
  }
  return Colors.grey;
}

/// Status tidak hanya dibedakan lewat warna, tetapi juga ikon dan teks.
IconData statusIcon(String s) {
  switch (s) {
    case TiketStatus.dibuka:
      return Icons.inbox_rounded;
    case TiketStatus.ditangani:
      return Icons.build_circle_rounded;
    case TiketStatus.selesai:
      return Icons.check_circle_rounded;
  }
  return Icons.circle_outlined;
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status, dark: context.isDark);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(statusIcon(status), size: 14, color: c),
        const SizedBox(width: 4),
        Text(TiketStatus.label(status),
            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: TipeTeks.keterangan)),
      ]),
    );
  }
}

/// Progres tiga tahap: Dibuka -> Ditangani -> Selesai.
class StatusStepper extends StatelessWidget {
  final Tiket tiket;
  const StatusStepper(this.tiket, {super.key});

  @override
  Widget build(BuildContext context) {
    final idx = TiketStatus.urutan.indexOf(tiket.status);
    final tanggal = [tiket.tanggalDibuka, tiket.tanggalDitangani, tiket.tanggalSelesai];
    final grey = context.isDark ? const Color(0xFF39414C) : const Color(0xFFDDE2EA);
    Color warna(int i) => statusColor(TiketStatus.urutan[i], dark: context.isDark);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < TiketStatus.urutan.length; i++)
          Expanded(
            child: Column(children: [
              Row(children: [
                Expanded(
                    child: Container(
                        height: 3,
                        color: i == 0
                            ? Colors.transparent
                            : (i <= idx ? warna(i) : grey))),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      color: i <= idx ? warna(i) : grey, shape: BoxShape.circle),
                  child: Icon(
                      i <= idx ? Icons.check_rounded : statusIcon(TiketStatus.urutan[i]),
                      size: 18,
                      color: Colors.white),
                ),
                Expanded(
                    child: Container(
                        height: 3,
                        color: i == TiketStatus.urutan.length - 1
                            ? Colors.transparent
                            : (i < idx ? warna(i + 1) : grey))),
              ]),
              const SizedBox(height: 6),
              Text(TiketStatus.label(TiketStatus.urutan[i]),
                  style: TextStyle(
                      fontSize: TipeTeks.keterangan,
                      fontWeight: i == idx ? FontWeight.w800 : FontWeight.w500,
                      color: i <= idx ? context.cs.onSurface : context.muted)),
              Text(formatSingkat(tanggal[i]),
                  style: TextStyle(fontSize: TipeTeks.keterangan, color: context.muted)),
            ]),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------ Tombol

/// Tombol utama modern: berbentuk pil, bergradasi warna role, ada bayangan
/// lembut, dan mengecil sedikit saat ditekan (microinteraction).
class PrimaryButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  const PrimaryButton(
      {super.key,
      required this.label,
      this.icon,
      required this.onPressed,
      this.loading = false});

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cs.primary;
    final aktif = widget.onPressed != null && !widget.loading;
    final colors = [Color.lerp(c, Colors.white, 0.10)!, Color.lerp(c, Colors.black, 0.18)!];
    return Semantics(
      button: true,
      enabled: aktif,
      label: widget.label,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedOpacity(
          opacity: aktif || widget.loading ? 1 : 0.5,
          duration: const Duration(milliseconds: 200),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                    color: c.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: aktif
                    ? () {
                        HapticFeedback.lightImpact();
                        widget.onPressed!();
                      }
                    : null,
                onHighlightChanged: (v) => setState(() => _down = v),
                child: SizedBox(
                  height: 54,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: widget.loading
                          ? SizedBox(
                              key: const ValueKey('l'),
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: context.cs.onPrimary))
                          : Row(
                              key: const ValueKey('t'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.icon != null) ...[
                                  Icon(widget.icon, color: context.cs.onPrimary, size: 20),
                                  const SizedBox(width: 8),
                                ],
                                Text(widget.label,
                                    style: TextStyle(
                                        color: context.cs.onPrimary,
                                        fontSize: TipeTeks.judulKartu,
                                        fontWeight: FontWeight.w700)),
                              ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------- Input

/// Kolom password dengan tombol mata untuk menampilkan/menyembunyikan sandi.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  const PasswordField(
      {super.key,
      required this.controller,
      this.label = 'Password',
      this.validator,
      this.onChanged,
      this.textInputAction,
      this.onSubmitted});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hide,
      onChanged: widget.onChanged,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          tooltip: _hide ? 'Tampilkan password' : 'Sembunyikan password',
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: Icon(
              _hide ? Icons.visibility_rounded : Icons.visibility_off_rounded,
              key: ValueKey(_hide),
            ),
          ),
          onPressed: () => setState(() => _hide = !_hide),
        ),
      ),
    );
  }
}

/// Indikator kekuatan password (0-3) yang beranimasi saat diketik.
class PasswordStrength extends StatelessWidget {
  final String password;
  const PasswordStrength(this.password, {super.key});

  static int skor(String p) {
    var s = 0;
    if (p.length >= 6) s++;
    if (p.length >= 10) s++;
    if (RegExp(r'[0-9]').hasMatch(p) && RegExp(r'[A-Za-z]').hasMatch(p)) s++;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final s = password.isEmpty ? 0 : skor(password);
    const label = ['Terlalu pendek', 'Lemah', 'Sedang', 'Kuat'];
    final warna = [
      context.cs.error,
      const Color(0xFFE65100),
      const Color(0xFFF9A825),
      const Color(0xFF2E7D32)
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
      child: Row(children: [
        for (var i = 0; i < 3; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 4),
              height: 5,
              decoration: BoxDecoration(
                color: i < s ? warna[s] : context.cs.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        const SizedBox(width: 8),
        Text(password.isEmpty ? 'Kekuatan password' : label[s],
            style: TextStyle(fontSize: TipeTeks.keterangan, color: context.muted)),
      ]),
    );
  }
}

// -------------------------------------------------------------- Umum

/// Membatasi lebar konten agar tetap nyaman dibaca di tablet/landscape
/// (responsive design).
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 600});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}

/// Tampilan daftar kosong (T3), dengan ajakan bertindak bila relevan.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.message,
      this.actionLabel,
      this.onAction});

  @override
  Widget build(BuildContext context) {
    final c = context.cs.primary;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
                color: c.withValues(alpha: 0.10), shape: BoxShape.circle),
            child: Icon(icon, size: 44, color: c),
          ),
          const SizedBox(height: Gap.m),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted, fontSize: TipeTeks.judulKartu, height: 1.4)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: Gap.l),
            SizedBox(
                width: 220,
                child: PrimaryButton(
                    label: actionLabel!, icon: Icons.add_rounded, onPressed: onAction)),
          ],
        ]),
      ),
    );
  }
}

/// Kartu berpermukaan lembut (sudut 20, garis tipis), dengan efek sentuh.
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const AppCard(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(Gap.m)});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Lingkaran ikon berwarna lembut (dipakai di daftar dan menu).
class IconBubble extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconBubble(this.icon, this.color, {super.key, this.size = 46});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: context.isDark ? 0.22 : 0.12),
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      );
}

/// Lencana role di AppBar: warna dan ikon berbeda untuk tiap role.
class RoleBadge extends StatelessWidget {
  final AppUser user;
  final bool onHeader;
  const RoleBadge(this.user, {super.key, this.onHeader = false});

  @override
  Widget build(BuildContext context) {
    final c = onHeader ? Colors.white : context.cs.primary;
    return Semantics(
      label: 'Masuk sebagai ${user.roleLabel}',
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.withValues(alpha: onHeader ? 0.2 : 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(user.isTeknisi ? Icons.engineering_rounded : Icons.person_rounded,
              size: 16, color: c),
          const SizedBox(width: 4),
          Text(user.isTeknisi ? 'Teknisi' : 'Karyawan',
              style: TextStyle(color: c, fontSize: TipeTeks.keterangan, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, Gap.l, 4, Gap.s),
        child: Row(children: [
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w800)),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const InfoRow(this.icon, this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: context.muted),
          const SizedBox(width: 12),
          SizedBox(
              width: 80, child: Text(label, style: TextStyle(color: context.muted))),
          Expanded(
              child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}

/// Pita informasi singkat (misalnya penjelasan hak akses).
class InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const InfoBanner(this.icon, this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.cs.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: c.withValues(alpha: context.isDark ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(icon, color: c),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: TextStyle(color: context.cs.onSurface))),
      ]),
    );
  }
}

/// Header bergradasi warna role dengan sudut bawah melengkung. Dipakai
/// sebagai bagian atas tiap tab utama (hierarki visual yang jelas).
class HeroHeader extends StatelessWidget {
  final String? role;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? bottom;
  const HeroHeader(
      {super.key,
      required this.role,
      required this.title,
      this.subtitle,
      this.trailing,
      this.bottom});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: AppTheme.headerGradient(role),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.m, Gap.l),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(color: Colors.white70, fontSize: TipeTeks.isi)),
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: TipeTeks.headline,
                          fontWeight: FontWeight.w800,
                          height: 1.2)),
                ]),
              ),
              if (trailing != null) trailing!,
            ]),
            if (bottom != null) ...[const SizedBox(height: Gap.m), bottom!],
          ]),
        ),
      ),
    );
  }
}

/// Angka ringkas di dalam header (jumlah tiket per status).
class HeaderStat extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const HeaderStat(this.label, this.value, this.icon, {super.key});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: value),
                  duration: const Duration(milliseconds: 600),
                  builder: (_, v, __) => Text('$v',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: TipeTeks.subjudul)),
                ),
                Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: TipeTeks.keterangan)),
              ]),
            ),
          ]),
        ),
      );
}

// ------------------------------------------------------------ Dialog

Future<bool> konfirmasi(BuildContext context,
    {required String judul,
    required String pesan,
    String aksi = 'Ya',
    IconData icon = Icons.help_outline_rounded,
    bool bahaya = false}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final c = bahaya ? ctx.cs.error : ctx.cs.primary;
      return AlertDialog(
        icon: IconBubble(icon, c, size: 56),
        title: Text(judul, textAlign: TextAlign.center),
        content: Text(pesan, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: OutlinedButton.styleFrom(minimumSize: const Size(110, 46)),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                  backgroundColor: c, minimumSize: const Size(110, 46)),
              child: Text(aksi)),
        ],
      );
    },
  );
  return hasil ?? false;
}

/// Lembar bawah berisi detail data (dipakai karyawan saat mengetuk
/// kategori atau aset, karena mode baca saja).
Future<void> tampilDetail(BuildContext context,
    {required IconData icon, required String judul, required List<InfoRow> baris}) {
  return showModalBottomSheet(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          IconBubble(icon, ctx.cs.primary, size: 56),
          const SizedBox(height: Gap.s),
          Text(judul,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: TipeTeks.subjudul, fontWeight: FontWeight.w800)),
          const SizedBox(height: Gap.m),
          ...baris,
          const SizedBox(height: Gap.s),
          Text('Mode baca saja. Perubahan data dilakukan oleh teknisi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: ctx.muted, fontSize: TipeTeks.isiKecil)),
        ]),
      ),
    ),
  );
}

/// Snackbar dengan ikon: hijau untuk berhasil, merah untuk gagal.
void tampilPesan(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
            color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(pesan)),
      ]),
      backgroundColor: error ? const Color(0xFFC62828) : const Color(0xFF2E7D32),
    ));
}

/// Validator email yang dipakai di login, register, dan lupa password.
String? validasiEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Email wajib diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
    return 'Format email tidak valid';
  }
  return null;
}

String? validasiPasswordBaru(String? v) {
  if (v == null || v.isEmpty) return 'Password wajib diisi';
  if (v.length < 6) return 'Password minimal 6 karakter';
  return null;
}
