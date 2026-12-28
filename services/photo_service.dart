import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Fitur perangkat (F6): ambil foto dari kamera atau galeri, lalu salin
/// ke folder aplikasi agar tetap ada setelah aplikasi ditutup.
class PhotoService {
  static final ImagePicker _picker = ImagePicker();

  /// Mengembalikan path file tersimpan, atau null jika dibatalkan.
  static Future<String?> ambilFoto(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (picked == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'foto_tiket'));
    if (!await folder.exists()) await folder.create(recursive: true);

    final nama =
        'tiket_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
    final tersimpan = await File(picked.path).copy(p.join(folder.path, nama));
    return tersimpan.path;
  }
}
