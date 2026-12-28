// Kumpulan model data aplikasi Helpdesk IT.

class TiketStatus {
  static const dibuka = 'dibuka';
  static const ditangani = 'ditangani';
  static const selesai = 'selesai';

  /// Urutan status. Status hanya boleh maju satu tahap sesuai urutan ini.
  static const urutan = [dibuka, ditangani, selesai];

  static String label(String s) {
    switch (s) {
      case dibuka:
        return 'Dibuka';
      case ditangani:
        return 'Ditangani';
      case selesai:
        return 'Selesai';
    }
    return s;
  }

  /// Status berikutnya, atau null jika sudah status terakhir.
  static String? berikutnya(String s) {
    final i = urutan.indexOf(s);
    if (i < 0 || i >= urutan.length - 1) return null;
    return urutan[i + 1];
  }

  static String aksiLabel(String s) {
    switch (s) {
      case dibuka:
        return 'Tangani Tiket';
      case ditangani:
        return 'Tandai Selesai';
    }
    return '';
  }
}

class AppUser {
  final int id;
  final String nama;
  final String email;
  final String role; // 'teknisi' atau 'karyawan'
  final int? divisiId;
  final String? divisiNama;

  AppUser({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.divisiId,
    this.divisiNama,
  });

  bool get isTeknisi => role == 'teknisi';
  String get roleLabel => isTeknisi ? 'Teknisi (Admin)' : 'Karyawan';

  factory AppUser.fromMap(Map<String, Object?> m) => AppUser(
        id: m['id'] as int,
        nama: m['nama'] as String,
        email: m['email'] as String,
        role: m['role'] as String,
        divisiId: m['divisi_id'] as int?,
        divisiNama: m['divisi_nama'] as String?,
      );
}

class Divisi {
  final int id;
  final String nama;
  final int jumlahAset;
  Divisi({required this.id, required this.nama, this.jumlahAset = 0});

  factory Divisi.fromMap(Map<String, Object?> m) => Divisi(
        id: m['id'] as int,
        nama: m['nama'] as String,
        jumlahAset: (m['jumlah_aset'] as int?) ?? 0,
      );
}

class Kategori {
  final int? id;
  final String nama;
  final String deskripsi;
  Kategori({this.id, required this.nama, this.deskripsi = ''});

  factory Kategori.fromMap(Map<String, Object?> m) => Kategori(
        id: m['id'] as int,
        nama: m['nama'] as String,
        deskripsi: (m['deskripsi'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {'nama': nama, 'deskripsi': deskripsi};
}

class Aset {
  final int? id;
  final String kode;
  final String nama;
  final String keterangan;
  final int divisiId;
  final String? divisiNama;

  Aset({
    this.id,
    required this.kode,
    required this.nama,
    this.keterangan = '',
    required this.divisiId,
    this.divisiNama,
  });

  factory Aset.fromMap(Map<String, Object?> m) => Aset(
        id: m['id'] as int,
        kode: m['kode'] as String,
        nama: m['nama'] as String,
        keterangan: (m['keterangan'] as String?) ?? '',
        divisiId: m['divisi_id'] as int,
        divisiNama: m['divisi_nama'] as String?,
      );

  Map<String, Object?> toMap() => {
        'kode': kode,
        'nama': nama,
        'keterangan': keterangan,
        'divisi_id': divisiId,
      };
}

class Tiket {
  final int id;
  final String judul;
  final String deskripsi;
  final int kategoriId;
  final String kategoriNama;
  final int asetId;
  final String asetNama;
  final String asetKode;
  final int pembuatId;
  final String pembuatNama;
  final String? pembuatEmail;
  final String? pembuatDivisi;
  final int? teknisiId;
  final String? teknisiNama;
  final String status;
  final String? fotoPath;
  final DateTime tanggalDibuka;
  final DateTime? tanggalDitangani;
  final DateTime? tanggalSelesai;
  final String catatan;

  Tiket({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.kategoriId,
    required this.kategoriNama,
    required this.asetId,
    required this.asetNama,
    required this.asetKode,
    required this.pembuatId,
    required this.pembuatNama,
    this.pembuatEmail,
    this.pembuatDivisi,
    this.teknisiId,
    this.teknisiNama,
    required this.status,
    this.fotoPath,
    required this.tanggalDibuka,
    this.tanggalDitangani,
    this.tanggalSelesai,
    this.catatan = '',
  });

  String get kode => 'TKT-${id.toString().padLeft(4, '0')}';

  factory Tiket.fromMap(Map<String, Object?> m) {
    DateTime? d(Object? v) => v == null ? null : DateTime.parse(v as String);
    return Tiket(
      id: m['id'] as int,
      judul: m['judul'] as String,
      deskripsi: m['deskripsi'] as String,
      kategoriId: m['kategori_id'] as int,
      kategoriNama: m['kategori_nama'] as String,
      asetId: m['aset_id'] as int,
      asetNama: m['aset_nama'] as String,
      asetKode: m['aset_kode'] as String,
      pembuatId: m['pembuat_id'] as int,
      pembuatNama: m['pembuat_nama'] as String,
      pembuatEmail: m['pembuat_email'] as String?,
      pembuatDivisi: m['pembuat_divisi'] as String?,
      teknisiId: m['teknisi_id'] as int?,
      teknisiNama: m['teknisi_nama'] as String?,
      status: m['status'] as String,
      fotoPath: m['foto_path'] as String?,
      tanggalDibuka: DateTime.parse(m['tanggal_dibuka'] as String),
      tanggalDitangani: d(m['tanggal_ditangani']),
      tanggalSelesai: d(m['tanggal_selesai']),
      catatan: (m['catatan_teknisi'] as String?) ?? '',
    );
  }
}

class TiketLog {
  final String status;
  final String userNama;
  final DateTime tanggal;
  TiketLog({required this.status, required this.userNama, required this.tanggal});

  factory TiketLog.fromMap(Map<String, Object?> m) => TiketLog(
        status: m['status'] as String,
        userNama: m['user_nama'] as String,
        tanggal: DateTime.parse(m['tanggal'] as String),
      );
}

class Ringkasan {
  final int totalTiket;
  final Map<String, int> perStatus;
  final int totalAset;
  final int totalKategori;
  final int totalKaryawan;
  Ringkasan({
    required this.totalTiket,
    required this.perStatus,
    required this.totalAset,
    required this.totalKategori,
    required this.totalKaryawan,
  });
}
