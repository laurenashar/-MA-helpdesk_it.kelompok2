import 'package:sqflite/sqflite.dart';

import '../db/database_helper.dart';
import '../models/models.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class AppException implements Exception {
  final String message;
  AppException(this.message);
  @override
  String toString() => message;
}

/// Seluruh akses data ada di sini. Jika nanti ingin pindah ke Firebase
/// (bonus), cukup ganti lapisan ini tanpa mengubah layar.
class AppRepository {
  AppRepository._();
  static final AppRepository instance = AppRepository._();

  Future<Database> get _db => DatabaseHelper.instance.database;

  // Pembatasan hak akses di lapisan data (bukan hanya menyembunyikan tombol).
  void _wajibTeknisi(AppUser a) {
    if (!a.isTeknisi) throw AppException('Aksi ini hanya untuk teknisi');
  }

  void _wajibKaryawan(AppUser a) {
    if (a.isTeknisi) throw AppException('Aksi ini hanya untuk karyawan');
  }

  // ---------------------------------------------------------------- Auth

  static const _userSelect = '''
    SELECT u.id, u.nama, u.email, u.role, u.divisi_id, d.nama AS divisi_nama
    FROM users u LEFT JOIN divisi d ON d.id = u.divisi_id
  ''';

  /// Register hanya membuat role karyawan.
  Future<void> register({
    required String nama,
    required String email,
    required String password,
    required int divisiId,
  }) async {
    final db = await _db;
    final ada = await db.query('users',
        where: 'LOWER(email) = ?', whereArgs: [email.toLowerCase()]);
    if (ada.isNotEmpty) throw AppException('Email sudah terdaftar');
    await db.insert('users', {
      'nama': nama,
      'email': email.toLowerCase(),
      'password_hash': DatabaseHelper.hashPassword(password),
      'role': 'karyawan',
      'divisi_id': divisiId,
    });
  }

  Future<AppUser> login(String email, String password) async {
    final db = await _db;
    final rows = await db.rawQuery(
      '$_userSelect WHERE LOWER(u.email) = ? AND u.password_hash = ?',
      [email.toLowerCase(), DatabaseHelper.hashPassword(password)],
    );
    if (rows.isEmpty) throw AppException('Email atau password salah');
    return AppUser.fromMap(rows.first);
  }

  /// Lupa password (langkah 1): memastikan email dan nama lengkap cocok
  /// dengan akun yang terdaftar. Karena aplikasi offline (tanpa server email),
  /// verifikasi memakai data akun, bukan tautan yang dikirim ke email.
  Future<void> verifikasiReset(String email, String nama) async {
    final db = await _db;
    final rows = await db.query('users',
        where: 'LOWER(email) = ? AND LOWER(TRIM(nama)) = ?',
        whereArgs: [email.trim().toLowerCase(), nama.trim().toLowerCase()]);
    if (rows.isEmpty) {
      throw AppException('Email dan nama lengkap tidak cocok dengan akun mana pun');
    }
  }

  /// Lupa password (langkah 2): menyimpan password baru (di-hash).
  Future<void> resetPassword({
    required String email,
    required String nama,
    required String passwordBaru,
  }) async {
    await verifikasiReset(email, nama);
    final db = await _db;
    await db.update(
      'users',
      {'password_hash': DatabaseHelper.hashPassword(passwordBaru)},
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
  }

  /// Ubah profil sendiri (nama, email, divisi). Berlaku untuk kedua role.
  Future<void> updateProfil({
    required AppUser actor,
    required String nama,
    required String email,
    required int? divisiId,
  }) async {
    final db = await _db;
    final dup = await db.query('users',
        where: 'LOWER(email) = ? AND id != ?',
        whereArgs: [email.trim().toLowerCase(), actor.id]);
    if (dup.isNotEmpty) throw AppException('Email sudah dipakai akun lain');
    await db.update(
        'users',
        {
          'nama': nama.trim(),
          'email': email.trim().toLowerCase(),
          'divisi_id': divisiId,
        },
        where: 'id = ?',
        whereArgs: [actor.id]);
  }

  Future<AppUser?> getUser(int id) async {
    final db = await _db;
    final rows = await db.rawQuery('$_userSelect WHERE u.id = ?', [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  // -------------------------------------------------------------- Divisi

  Future<List<Divisi>> getDivisi() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT d.id, d.nama, COUNT(a.id) AS jumlah_aset
      FROM divisi d LEFT JOIN aset a ON a.divisi_id = d.id
      GROUP BY d.id ORDER BY d.nama
    ''');
    return rows.map(Divisi.fromMap).toList();
  }

  // ------------------------------------------------------------ Kategori

  Future<List<Kategori>> getKategori() async {
    final db = await _db;
    final rows = await db.query('kategori_masalah', orderBy: 'nama');
    return rows.map(Kategori.fromMap).toList();
  }

  Future<void> saveKategori(Kategori k, AppUser actor) async {
    _wajibTeknisi(actor);
    final db = await _db;
    final dup = await db.query('kategori_masalah',
        where: 'LOWER(nama) = ? AND id != ?',
        whereArgs: [k.nama.toLowerCase(), k.id ?? -1]);
    if (dup.isNotEmpty) throw AppException('Nama kategori sudah ada');
    if (k.id == null) {
      await db.insert('kategori_masalah', k.toMap());
    } else {
      await db.update('kategori_masalah', k.toMap(),
          where: 'id = ?', whereArgs: [k.id]);
    }
  }

  Future<void> deleteKategori(int id, AppUser actor) async {
    _wajibTeknisi(actor);
    final db = await _db;
    final dipakai = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM tiket WHERE kategori_id = ?', [id])) ??
        0;
    if (dipakai > 0) {
      throw AppException(
          'Kategori dipakai oleh $dipakai tiket sehingga tidak bisa dihapus');
    }
    await db.delete('kategori_masalah', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------- Aset

  Future<List<Aset>> getAset({String query = ''}) async {
    final db = await _db;
    final q = '%${query.trim().toLowerCase()}%';
    final rows = await db.rawQuery('''
      SELECT a.*, d.nama AS divisi_nama
      FROM aset a JOIN divisi d ON d.id = a.divisi_id
      WHERE LOWER(a.nama) LIKE ? OR LOWER(a.kode) LIKE ?
         OR LOWER(d.nama) LIKE ?
      ORDER BY a.kode
    ''', [q, q, q]);
    return rows.map(Aset.fromMap).toList();
  }

  Future<void> saveAset(Aset a, AppUser actor) async {
    _wajibTeknisi(actor);
    final db = await _db;
    final dup = await db.query('aset',
        where: 'LOWER(kode) = ? AND id != ?',
        whereArgs: [a.kode.toLowerCase(), a.id ?? -1]);
    if (dup.isNotEmpty) throw AppException('Kode aset sudah dipakai');
    if (a.id == null) {
      await db.insert('aset', a.toMap());
    } else {
      await db.update('aset', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
    }
  }

  Future<void> deleteAset(int id, AppUser actor) async {
    _wajibTeknisi(actor);
    final db = await _db;
    final dipakai = Sqflite.firstIntValue(await db
            .rawQuery('SELECT COUNT(*) FROM tiket WHERE aset_id = ?', [id])) ??
        0;
    if (dipakai > 0) {
      throw AppException(
          'Aset dipakai oleh $dipakai tiket sehingga tidak bisa dihapus');
    }
    await db.delete('aset', where: 'id = ?', whereArgs: [id]);
  }

  // --------------------------------------------------------------- Tiket

  static const _tiketSelect = '''
    SELECT t.*, k.nama AS kategori_nama, a.nama AS aset_nama,
           a.kode AS aset_kode, u.nama AS pembuat_nama,
           u.email AS pembuat_email, ud.nama AS pembuat_divisi,
           tk.nama AS teknisi_nama
    FROM tiket t
    JOIN kategori_masalah k ON k.id = t.kategori_id
    JOIN aset a ON a.id = t.aset_id
    JOIN users u ON u.id = t.pembuat_id
    LEFT JOIN divisi ud ON ud.id = u.divisi_id
    LEFT JOIN users tk ON tk.id = t.teknisi_id
  ''';

  /// Karyawan otomatis hanya mendapat tiket miliknya sendiri, apa pun
  /// yang dikirim dari layar. Teknisi mendapat semua tiket.
  Future<List<Tiket>> getTiket({
    required AppUser actor,
    String query = '',
    String? status,
  }) async {
    final db = await _db;
    final where = <String>[];
    final args = <Object?>[];
    if (!actor.isTeknisi) {
      where.add('t.pembuat_id = ?');
      args.add(actor.id);
    }
    if (status != null) {
      where.add('t.status = ?');
      args.add(status);
    }
    if (query.trim().isNotEmpty) {
      final q = '%${query.trim().toLowerCase()}%';
      where.add('''(LOWER(t.judul) LIKE ? OR LOWER(k.nama) LIKE ?
                    OR LOWER(a.nama) LIKE ? OR LOWER(u.nama) LIKE ?)''');
      args.addAll([q, q, q, q]);
    }
    final sql = '$_tiketSelect '
        '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
        'ORDER BY t.id DESC';
    final rows = await db.rawQuery(sql, args);
    return rows.map(Tiket.fromMap).toList();
  }

  Future<Tiket?> getTiketById(int id, AppUser actor) async {
    final db = await _db;
    final rows = await db.rawQuery('$_tiketSelect WHERE t.id = ?', [id]);
    if (rows.isEmpty) return null;
    final t = Tiket.fromMap(rows.first);
    // Karyawan tidak boleh membuka tiket milik karyawan lain.
    if (!actor.isTeknisi && t.pembuatId != actor.id) return null;
    return t;
  }

  Future<int> createTiket({
    required String judul,
    required String deskripsi,
    required int kategoriId,
    required int asetId,
    required AppUser actor,
    String? fotoPath,
  }) async {
    _wajibKaryawan(actor); // tiket hanya dibuat oleh karyawan
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    return db.transaction((txn) async {
      final id = await txn.insert('tiket', {
        'judul': judul,
        'deskripsi': deskripsi,
        'kategori_id': kategoriId,
        'aset_id': asetId,
        'pembuat_id': actor.id,
        'status': TiketStatus.dibuka,
        'foto_path': fotoPath,
        'tanggal_dibuka': now,
      });
      await txn.insert('tiket_log', {
        'tiket_id': id,
        'status': TiketStatus.dibuka,
        'user_id': actor.id,
        'tanggal': now,
      });
      return id;
    });
  }

  /// Karyawan mengambil tiket miliknya yang masih Dibuka (untuk diubah
  /// atau dibatalkan). Setelah ditangani teknisi, tiket tidak bisa diubah.
  Future<Map<String, Object?>> _tiketMilikDibuka(
      DatabaseExecutor db, int id, AppUser actor) async {
    _wajibKaryawan(actor);
    final rows = await db.query('tiket', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) throw AppException('Tiket tidak ditemukan');
    final t = rows.first;
    if (t['pembuat_id'] != actor.id) {
      throw AppException('Anda hanya boleh mengubah tiket milik sendiri');
    }
    if (t['status'] != TiketStatus.dibuka) {
      throw AppException('Tiket sudah ditangani teknisi sehingga tidak bisa diubah');
    }
    return t;
  }

  /// Ubah isi tiket (judul, deskripsi, kategori, aset, foto) selama Dibuka.
  Future<void> updateTiket({
    required int id,
    required String judul,
    required String deskripsi,
    required int kategoriId,
    required int asetId,
    required AppUser actor,
    String? fotoPath,
  }) async {
    final db = await _db;
    await _tiketMilikDibuka(db, id, actor);
    await db.update(
        'tiket',
        {
          'judul': judul,
          'deskripsi': deskripsi,
          'kategori_id': kategoriId,
          'aset_id': asetId,
          'foto_path': fotoPath,
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  /// Batalkan (hapus) tiket selama Dibuka. Riwayat ikut terhapus (CASCADE).
  Future<void> deleteTiket(int id, AppUser actor) async {
    final db = await _db;
    await _tiketMilikDibuka(db, id, actor);
    await db.delete('tiket', where: 'id = ?', whereArgs: [id]);
  }

  /// Memajukan status tiket tepat satu tahap (dibuka -> ditangani -> selesai).
  /// Hanya dipanggil oleh teknisi.
  Future<void> majukanStatus({
    required int tiketId,
    required AppUser teknisi,
    String catatan = '',
  }) async {
    if (!teknisi.isTeknisi) {
      throw AppException('Hanya teknisi yang boleh mengubah status tiket');
    }
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn
          .query('tiket', where: 'id = ?', whereArgs: [tiketId], limit: 1);
      if (rows.isEmpty) throw AppException('Tiket tidak ditemukan');
      final sekarang = rows.first['status'] as String;
      final berikut = TiketStatus.berikutnya(sekarang);
      if (berikut == null) {
        throw AppException('Tiket sudah selesai, status tidak bisa diubah');
      }
      final now = DateTime.now().toIso8601String();
      final values = <String, Object?>{'status': berikut};
      if (berikut == TiketStatus.ditangani) {
        values['teknisi_id'] = teknisi.id;
        values['tanggal_ditangani'] = now;
      } else if (berikut == TiketStatus.selesai) {
        values['tanggal_selesai'] = now;
      }
      if (catatan.trim().isNotEmpty) {
        values['catatan_teknisi'] = catatan.trim();
      }
      await txn.update('tiket', values, where: 'id = ?', whereArgs: [tiketId]);
      await txn.insert('tiket_log', {
        'tiket_id': tiketId,
        'status': berikut,
        'user_id': teknisi.id,
        'tanggal': now,
      });
    });
  }

  Future<List<TiketLog>> getLog(int tiketId, AppUser actor) async {
    if (await getTiketById(tiketId, actor) == null) return [];
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT l.status, l.tanggal, u.nama AS user_nama
      FROM tiket_log l JOIN users u ON u.id = l.user_id
      WHERE l.tiket_id = ? ORDER BY l.id
    ''', [tiketId]);
    return rows.map(TiketLog.fromMap).toList();
  }

  // ------------------------------------------------------------ Ringkasan

  Future<Ringkasan> getRingkasan(AppUser actor) async {
    _wajibTeknisi(actor);
    final db = await _db;
    Future<int> count(String sql, [List<Object?>? a]) async =>
        Sqflite.firstIntValue(await db.rawQuery(sql, a)) ?? 0;

    final perStatus = <String, int>{};
    for (final s in TiketStatus.urutan) {
      perStatus[s] =
          await count('SELECT COUNT(*) FROM tiket WHERE status = ?', [s]);
    }
    return Ringkasan(
      totalTiket: await count('SELECT COUNT(*) FROM tiket'),
      perStatus: perStatus,
      totalAset: await count('SELECT COUNT(*) FROM aset'),
      totalKategori: await count('SELECT COUNT(*) FROM kategori_masalah'),
      totalKaryawan:
          await count("SELECT COUNT(*) FROM users WHERE role = 'karyawan'"),
    );
  }
}
