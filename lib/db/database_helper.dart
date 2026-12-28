import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Membuka dan menyiapkan database SQLite lokal (offline).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async => _db ??= await _init();

  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'helpdesk_it.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE divisi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL UNIQUE
      )''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL CHECK (role IN ('teknisi','karyawan')),
        divisi_id INTEGER,
        FOREIGN KEY (divisi_id) REFERENCES divisi(id)
      )''');

    await db.execute('''
      CREATE TABLE kategori_masalah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL UNIQUE,
        deskripsi TEXT
      )''');

    await db.execute('''
      CREATE TABLE aset (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode TEXT NOT NULL UNIQUE,
        nama TEXT NOT NULL,
        keterangan TEXT,
        divisi_id INTEGER NOT NULL,
        FOREIGN KEY (divisi_id) REFERENCES divisi(id)
      )''');

    await db.execute('''
      CREATE TABLE tiket (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        kategori_id INTEGER NOT NULL,
        aset_id INTEGER NOT NULL,
        pembuat_id INTEGER NOT NULL,
        teknisi_id INTEGER,
        status TEXT NOT NULL DEFAULT 'dibuka'
          CHECK (status IN ('dibuka','ditangani','selesai')),
        foto_path TEXT,
        catatan_teknisi TEXT,
        tanggal_dibuka TEXT NOT NULL,
        tanggal_ditangani TEXT,
        tanggal_selesai TEXT,
        FOREIGN KEY (kategori_id) REFERENCES kategori_masalah(id),
        FOREIGN KEY (aset_id) REFERENCES aset(id),
        FOREIGN KEY (pembuat_id) REFERENCES users(id),
        FOREIGN KEY (teknisi_id) REFERENCES users(id)
      )''');

    await db.execute('''
      CREATE TABLE tiket_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tiket_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        user_id INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        FOREIGN KEY (tiket_id) REFERENCES tiket(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )''');

    await _seed(db);
  }

  /// Data awal. Akun teknisi (admin) dibuat langsung di database,
  /// sesuai ketentuan tugas: register hanya untuk role karyawan.
  Future<void> _seed(Database db) async {
    const divisi = ['IT', 'Keuangan', 'HRD', 'Marketing', 'Operasional'];
    for (final d in divisi) {
      await db.insert('divisi', {'nama': d});
    }

    await db.insert('users', {
      'nama': 'Teknisi IT',
      'email': 'teknisi@helpdesk.com',
      'password_hash': hashPassword('admin123'),
      'role': 'teknisi',
      'divisi_id': 1,
    });

    final kategori = {
      'Jaringan / Internet': 'Wi-Fi, LAN, VPN, koneksi lambat atau putus',
      'Perangkat Keras': 'Laptop, PC, monitor, keyboard, mouse rusak',
      'Perangkat Lunak': 'Instalasi, error aplikasi, lisensi',
      'Printer & Scanner': 'Printer macet, tinta habis, scanner tidak terdeteksi',
      'Akun & Akses': 'Lupa password, akses sistem, email',
    };
    for (final e in kategori.entries) {
      await db.insert(
          'kategori_masalah', {'nama': e.key, 'deskripsi': e.value});
    }

    final aset = [
      ['LPT-001', 'Laptop Dell Latitude 5420', 'Laptop kerja staf', 2],
      ['LPT-002', 'Laptop Lenovo ThinkPad E14', 'Laptop kerja staf', 3],
      ['PRN-001', 'Printer Epson L3210', 'Printer lantai 1', 5],
      ['PC-001', 'PC Desktop HP ProDesk', 'PC administrasi', 4],
      ['RTR-001', 'Router TP-Link Archer', 'Router ruang server', 1],
    ];
    for (final a in aset) {
      await db.insert('aset', {
        'kode': a[0],
        'nama': a[1],
        'keterangan': a[2],
        'divisi_id': a[3],
      });
    }
  }
}
