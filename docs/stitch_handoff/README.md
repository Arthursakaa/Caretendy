# Caretendy — Stitch Design Handoff

Paket ini merapikan hasil ekspor Google Stitch menjadi satu folder referensi untuk proyek Flutter Caretendy.

## Cara menggunakan

1. Ekstrak folder `Caretendy_Stitch_Handoff` ke root repository/proyek Caretendy.
2. Buka proyek tersebut di Antigravity.
3. Baca `05_Antigravity_Handoff/ANTIGRAVITY_ASSET_HANDOFF_PROMPT.md`.
4. Minta Antigravity mengaudit isi folder dan memetakan aset ke struktur Flutter.
5. Jangan menghapus folder handoff ini sampai implementasi dan QA visual selesai.

## Struktur folder

- `01_Design_References/`
  - Screenshot referensi layar Light dan Dark dari Stitch.
  - Screenshot Android launcher preview.
- `02_Design_System/`
  - Dokumen token dan aturan desain yang diekspor dari Stitch.
- `03_Assets/`
  - Branding, launcher icon exports, navigation icons, asset illustrations, dan empty states.
- `04_Stitch_HTML_Source/`
  - HTML hasil ekspor Stitch untuk memeriksa detail layout/style jika screenshot tidak cukup.
- `05_Antigravity_Handoff/`
  - Prompt untuk Antigravity.

## Sumber dan pengelompokan

Paket ini menggabungkan tiga ZIP yang diunggah:
- Ekspor Light Theme dengan halaman utama dan ilustrasi.
- Ekspor branding, launcher preview, dan splash screen.
- Ekspor Dark Theme Warm Slate beserta ilustrasi Dark.

File disalin dan dikelompokkan; sumber HTML dan PNG dipertahankan tanpa mengubah isi file.

## Dokumen desain yang perlu diprioritaskan

Untuk implementasi saat ini:
- Light Theme: `02_Design_System/light_caretendy_design.md`
- Dark Theme: `02_Design_System/dark_warm_slate_design.md`

`light_slate_porcelain_design.md` disimpan sebagai referensi historis dari ekspor awal. Jangan menjadikannya sumber warna utama jika bertentangan dengan screenshot Caretendy terbaru dan `light_caretendy_design.md`.

## Catatan penting untuk Flutter

- Screenshot adalah referensi visual, bukan komponen Flutter siap pakai.
- HTML adalah referensi tambahan; jangan menganggapnya sebagai kode Flutter.
- Navigation icons diekspor sebagai PNG 48×48. Gunakan sebagai referensi/asset sementara; jangan diperbesar secara artifisial. Jika tersedia, minta ekspor SVG/vector beresolusi lebih tinggi sebelum finalisasi.
- Ilustrasi kategori diekspor sebagai PNG 1024×1024 dengan alpha channel.
- Periksa transparansi dan tampilan aset pada kedua tema sebelum mengimplementasikannya.
- Jangan mengubah layout wireframe yang sudah disetujui. Fokus pada pemetaan aset, design tokens, dan implementasi visual yang konsisten.
- Jangan menganggap semua file ilustrasi harus dipakai di semua halaman. Pilih sesuai konteks layar.
- Seluruh teks UI di aplikasi tetap menggunakan Bahasa Inggris.

## File yang belum disediakan / perlu diverifikasi

Paket ini tidak menjamin tersedianya semua state interaksi (pressed, focused, error, loading, disabled) dalam bentuk screenshot terpisah. Implementasikan state tersebut sesuai dokumentasi desain dan perilaku Android yang sesuai, lalu lakukan QA.
