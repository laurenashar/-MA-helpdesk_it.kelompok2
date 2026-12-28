#!/bin/bash
# Menyiapkan proyek Helpdesk IT sekali saja (macOS / Linux).
# Jalankan dari terminal VS Code:  bash setup_mac_linux.sh
set -e
cd "$(dirname "$0")"

echo "1/5 Membuat folder platform (android, ios, ...)"
flutter create --org com.kelompok2 --project-name helpdesk_it .

echo "2/5 Menghapus file test contoh bawaan"
rm -f test/widget_test.dart

echo "3/5 Menambahkan izin kamera dan galeri"
M=android/app/src/main/AndroidManifest.xml
if [ -f "$M" ] && ! grep -q "android.permission.CAMERA" "$M"; then
  perl -0pi -e 's/<application/<uses-permission android:name="android.permission.CAMERA"\/>\n    <application/' "$M"
fi
P=ios/Runner/Info.plist
if [ -f "$P" ] && ! grep -q "NSCameraUsageDescription" "$P"; then
  perl -0pi -e 's/<\/dict>\s*<\/plist>/\t<key>NSCameraUsageDescription<\/key>\n\t<string>Untuk memotret kendala IT<\/string>\n\t<key>NSPhotoLibraryUsageDescription<\/key>\n\t<string>Untuk memilih foto kendala dari galeri<\/string>\n<\/dict>\n<\/plist>/' "$P"
fi

echo "4/5 Menyesuaikan pengaturan Gradle (hemat RAM, perbaikan cache Kotlin)"
G=android/gradle.properties
if [ -f "$G" ]; then
  sed -i.bak 's/^org.gradle.jvmargs=.*/org.gradle.jvmargs=-Xmx2G -XX:MaxMetaspaceSize=1G -XX:ReservedCodeCacheSize=256m -XX:+HeapDumpOnOutOfMemoryError/' "$G" && rm -f "$G.bak"
  grep -q "^kotlin.incremental=" "$G" || echo "kotlin.incremental=false" >> "$G"
fi

echo "5/5 Mengunduh paket"
flutter pub get

echo "Selesai. Pilih perangkat di pojok kanan bawah VS Code lalu tekan F5."
