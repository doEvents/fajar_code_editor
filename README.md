# Fajar Code Editor

**Fajar Code Editor** adalah mobile code editor ringan bergaya **VS Code** yang dibangun menggunakan **Flutter** dan dioptimalkan untuk layar lebar/tablet (seperti **Samsung Galaxy Z Fold 7**).

---

## ✨ Fitur Utama

### 1. Syntax Highlighting Multi-Bahasa

Didukung oleh custom `SyntaxTextController` berbasis regex dengan skema warna gelap ala VS Code untuk:

* **PHP** (`.php`)
* **HTML** (`.html`, `.htm`)
* **CSS** (`.css`)
* **JavaScript / TypeScript** (`.js`, `.mjs`, `.ts`)
* **GDScript (Godot)** (`.gd`)
* **C#** (`.cs`)
* **JSON** (`.json`)

### 2. Editor Produktif & Line Gutter Presisi

* **Tab-based Editing:** Buka banyak file sekaligus dengan indikator file belum disimpan (`*`) dan dialog konfirmasi saat menutup tab.
* **Custom Line Gutter:** Penomoran baris akurat (mendukung *Word Wrap* maupun scroll horizontal) dengan dukungan **tap** dan **drag vertikal** untuk menyeleksi rentang baris.
* **Word Wrap & Read-Only Mode:** Kunci keyboard untuk membaca kode dengan aman tanpa tertekan tidak sengaja.
* **Find & Replace:** Pencarian cepat dengan navigasi *Prev/Next*, *Paste* langsung dari clipboard, *Replace* satu per satu, maupun *Replace All*.
* **Undo / Redo & Navigasi Kursor:** Toolbar bawah dilengkapi tombol *Shift*, *Undo/Redo*, *Copy/Paste*, *Select All*, *Tab*, serta panah arah kursor.

### 3. Explorer & Manajemen File Lengkap

* **Tree-view Sidebar:** Navigasi folder lokal dengan fitur pencarian file cepat (`Cari file...`), pengurutan (`nameAsc`, `nameDesc`, `ext`), dan opsi sembunyikan `.uid`.
* **Ikon & Warna Berbeda per Ekstensi:** File `.php`, `.html`, `.css`, `.js`, `.ts`, `.gd`, `.tscn`, `.cs`, `.json`, `.dart`, `.py`, `.md`, gambar, `.sql`, dan lainnya langsung mudah dibedakan di Explorer maupun Tab Bar.
* **Aksi File & Folder Lengkap:**
  * Tambah File & Folder Baru
  * Rename
  * Delete (dengan konfirmasi)
  * Copy & Cut
  * Paste (otomatis mencegah bentrok nama)
  * Duplicate
  * **Share File** (via `share_plus` ke aplikasi lain)

### 4. Tampilan & Pengalaman Pengguna

* **Dark Theme ala VS Code** dengan garis pemisah grup ikon (*toolbar divider*) yang rapi di toolbar atas dan bawah.
* **Splash Screen** dengan ikon aplikasi, nama, dan info versi saat aplikasi pertama dibuka.
* **Settings Dialog:** Pengaturan ukuran font, *Word Wrap*, mode baca, serta bagian **About** berisi informasi aplikasi dan versi.

---

## 🛠️ Teknologi & Dependencies

* **Flutter / Dart** (`sdk: ^3.13.5`)
* `file_picker: ^13.6.3` — memilih folder/file lokal
* `permission_handler: ^13.1.1` — izin akses penyimpanan Android (`MANAGE_EXTERNAL_STORAGE`)
* `path: ^1.9.1` — manipulasi path & ekstensi file
* `shared_preferences: ^2.5.6` — menyimpan riwayat folder, ukuran font, dan *Word Wrap*
* `share_plus: ^13.3.1` — berbagi file langsung dari editor
* `flutter_launcher_icons: ^0.14.3` — generator ikon aplikasi Android

---

## 📁 Struktur Penting Project

```text
fajar_code_editor/
├── assets/
│   └── icon/
│       └── app_icon.png       # Ikon aplikasi (1024x1024 PNG)
├── lib/
│   └── main.dart              # Seluruh logika UI, Syntax Highlighting, Explorer & Editor
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml # Nama aplikasi & izin penyimpanan
├── pubspec.yaml               # Konfigurasi dependency, asset & launcher icon
└── README.md
```

---

## 🚀 Cara Membuka & Melanjutkan Kembali Project

### A. Membuka Project di Komputer Baru (Clone dari GitHub)

1. **Pastikan Flutter & Git sudah terpasang:**

   ```bash
   flutter doctor
   ```
2. **Clone repository ini:**

   ```bash
   git clone https://github.com/doEvents/fajar_code_editor.git
   cd fajar_code_editor
   ```
3. **Install semua dependency:**

   ```bash
   flutter pub get
   ```
4. **Jalankan aplikasi:**

   ```bash
   flutter run
   ```

### B. Membuka Kembali Project di Komputer yang Sama

1. Buka terminal dan masuk ke folder project:

   ```bash
   cd fajar_code_editor
   ```
2. Pastikan sudah sinkron dengan GitHub (tarik perubahan terbaru jika ada):

   ```bash
   git pull origin main
   ```
3. Jika ada perubahan di `pubspec.yaml`, jalankan:

   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi ke perangkat / emulator:

   ```bash
   flutter run
   ```

---

## 📦 Build APK & Update Ikon Aplikasi

### 1. Generate Ulang Ikon Aplikasi

Pastikan file ikon ada di `assets/icon/app_icon.png` (PNG `1024×1024`), lalu jalankan:

```bash
dart run flutter_launcher_icons
```

### 2. Ubah Nama Aplikasi (Android)

Edit file `android/app/src/main/AndroidManifest.xml`:

```xml
android:label="Fajar Code Editor"
```

### 3. Build APK Release

```bash
flutter build apk --release
```

File APK hasil build akan tersedia di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🔄 Menyimpan Perubahan ke GitHub

Setiap selesai melakukan perubahan kode, simpan ke GitHub dengan:

```bash
git add .
git commit -m "Deskripsi perubahan"
git push origin main
```

---

## 📌 Informasi Versi

* **Nama Aplikasi:** Fajar Code Editor
* **Versi:** `1.0.0`
* **Repository:** `https://github.com/doEvents/fajar_code_editor`