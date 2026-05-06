# Settings Feature

Implementasi halaman pengaturan akun untuk aplikasi Panda Purchasing.

## Struktur File

```
lib/features/settings/
├── screens/
│   ├── settings_screen.dart          # Halaman utama pengaturan
│   ├── change_password_screen.dart   # Halaman ubah password
│   └── forgot_password_screen.dart   # Halaman reset password via email
└── widgets/
    ├── profile_card.dart             # Widget kartu profil user
    ├── settings_section.dart         # Widget header section
    ├── settings_item.dart            # Widget item setting dengan navigasi
    └── settings_toggle.dart          # Widget toggle switch untuk setting
```

## Fitur yang Diimplementasikan

### 1. Halaman Profil Pekerja (Profile Card)

- Menampilkan avatar user
- Nama lengkap
- Role dan posisi (contoh: "Dimsum Bakaran • Kasir")
- ID Pekerja (contoh: "RK-2024-0812")
- Email

### 2. Security Section

- **Ubah Password**: Navigasi ke halaman change password
  - Input password saat ini
  - Input password baru
  - Konfirmasi password baru
  - Validasi minimal 8 karakter
  - Validasi password match
- **Lupa Password**: Navigasi ke halaman reset password
  - Input email
  - Validasi format email
  - Kirim link reset ke email
  - Feedback sukses setelah email terkirim

### 3. Pengaturan Dasar

- **Notifikasi Pesanan**: Toggle switch untuk enable/disable notifikasi
- **Bahasa**: Dropdown untuk memilih bahasa (Indonesia/English)

### 4. Actions

- **Simpan Perubahan**: Button untuk menyimpan semua perubahan setting
- **Keluar Sesi**: Button untuk logout dengan konfirmasi dialog

## Cara Menggunakan

### Navigasi ke Settings Screen

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const SettingsScreen(),
  ),
);
```

### Atau menggunakan named route (sudah dikonfigurasi di main.dart)

```dart
Navigator.pushNamed(context, '/settings');
```

## Design System

Semua komponen menggunakan design system yang sudah ada:

- **Colors**: `lib/core/theme/app_colors.dart`
- **Typography**: `lib/core/theme/app_text_styles.dart` (Lexend font)
- **Dimensions**: `lib/core/constants/app_dimensions.dart`

## TODO untuk Integrasi Backend

1. **Profile Data**: Ganti data hardcoded dengan data dari API/state management
2. **Change Password**: Implementasi API call untuk ubah password
3. **Forgot Password**: Implementasi API call untuk kirim email reset
4. **Save Settings**: Implementasi API call untuk simpan preferensi user
5. **Logout**: Implementasi clear session dan redirect ke login
6. **Language**: Implementasi i18n untuk multi-language support

## Catatan

- Saat ini menggunakan data dummy untuk testing
- Semua action menampilkan SnackBar sebagai placeholder
- Validasi form sudah diimplementasikan di client-side
- UI sudah match dengan design Figma
