@echo off
REM Menyiapkan proyek Helpdesk IT sekali saja (Windows).
REM Jalankan dari terminal VS Code:  .\setup_windows.bat
cd /d %~dp0
echo 1/5 Membuat folder platform (android, ios, ...)
call flutter create --org com.kelompok2 --project-name helpdesk_it .
echo 2/5 Menghapus file test contoh bawaan
if exist test\widget_test.dart del test\widget_test.dart
echo 3/5 Menambahkan izin kamera
powershell -NoProfile -Command "$m='android\app\src\main\AndroidManifest.xml'; $c=Get-Content $m -Raw; if($c -notmatch 'android.permission.CAMERA'){ $c=$c -replace '<application','<uses-permission android:name=\"android.permission.CAMERA\"/> <application'; Set-Content -Path $m -Value $c -NoNewline }"
echo 4/5 Menyesuaikan pengaturan Gradle (hemat RAM, perbaikan cache Kotlin)
powershell -NoProfile -Command "$g='android\gradle.properties'; if(Test-Path $g){ $c=Get-Content $g -Raw; $c=$c -replace 'org.gradle.jvmargs=.*','org.gradle.jvmargs=-Xmx2G -XX:MaxMetaspaceSize=1G -XX:ReservedCodeCacheSize=256m -XX:+HeapDumpOnOutOfMemoryError'; if($c -notmatch 'kotlin.incremental='){ $c=$c.TrimEnd()+[Environment]::NewLine+'kotlin.incremental=false'+[Environment]::NewLine }; Set-Content -Path $g -Value $c -NoNewline }"
echo 5/5 Mengunduh paket
call flutter pub get
echo Selesai. Pilih perangkat di pojok kanan bawah VS Code lalu tekan F5.
pause
