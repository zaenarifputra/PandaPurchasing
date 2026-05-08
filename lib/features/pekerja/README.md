# Pekerja (Cashier) Feature

Implementasi dashboard dan fitur untuk role Pekerja/Kasir di aplikasi Panda Purchasing.

## Struktur File

```
lib/features/pekerja/
├── screens/
│   └── pekerja_dashboard_screen.dart    # Dashboard utama kasir (Figma-matched)
└── widgets/
    ├── stock_status_card.dart           # Widget kartu status stok (legacy)
    ├── stock_alert_banner.dart          # Widget banner alert stok
    └── notification_badge.dart          # Widget badge notifikasi (legacy)
```

## Fitur yang Diimplementasikan

### 1. Dashboard Kasir ✅ (Figma-Matched)

**Layout sesuai Figma mockup:**

- **AppBar**: Logo Panda + "Dashboard" + Notification bell
- **Welcome Section**: "Selamat datang, {nama}" + "Siap untuk shift hari ini?"
- **Stock Section**: Grid 2 kolom dengan compact cards
- **Bottom Navigation**: 4 menu (Dashboard, Transaksi, Riwayat, Produk)

### 2. Section Stok Bahan Baku ✅

Menampilkan stok dalam grid 2 kolom dengan informasi:

- **Header**: "Stok Bahan Baku" dengan timestamp dan refresh icon
- **Alert Banner**: Muncul untuk item dengan status kritis (merah)
- **Stock Cards**: Compact design dengan:
  - Icon box di kiri atas
  - Status badge "Aman" (hijau) di kanan atas
  - Quantity besar di tengah
  - Nama item di bawah
  - Subtitle opsional (contoh: "Stok harian cukup")

**Status:**

- 🟢 **Aman** (hijau) - Stok mencukupi
- 🔴 **Kritis** (merah) - Stok perlu direstock, muncul alert banner

### 3. Alert Stok ✅

Banner alert yang muncul di atas grid untuk stok kritis:

- **Alert Icon**: Icon warning merah
- **Message**: "Stok Kritis! Segera restock."
- **Background**: Light red dengan border merah
- **Action**: Dapat diklik untuk navigasi ke restock

### 4. Bottom Navigation ✅

4 menu navigasi di bottom bar:

- **Dashboard** (aktif) - Icon dashboard dengan highlight merah
- **Transaksi** - Icon receipt (coming soon)
- **Riwayat** - Icon history (coming soon)
- **Produk** - Icon inventory (coming soon)

### 5. Pull-to-Refresh ✅

- Swipe down untuk refresh data stok
- Menampilkan loading indicator
- Update timestamp setelah refresh
- Snackbar konfirmasi "Data stok berhasil diperbarui"

## Data Dummy untuk Testing

Sesuai dengan Figma mockup:

```dart
final stockItems = [
  {
    'name': 'Nori',
    'current': 20,
    'status': 'kritis',
    'unit': 'pcs',
    'alert': 'Stok Kritis! Segera restock.',
  },
  {
    'name': 'Ayam Original',
    'current': 45,
    'status': 'aman',
    'unit': 'pcs',
  },
  {
    'name': 'Ayam Udang',
    'current': 30,
    'status': 'aman',
    'unit': 'pcs',
  },
  {
    'name': 'Smokebeef',
    'current': 25,
    'status': 'aman',
    'unit': 'pcs',
  },
  {
    'name': 'Keju',
    'current': 20,
    'status': 'aman',
    'unit': 'pcs',
  },
  {
    'name': 'Lumpia Kulit Tahu',
    'current': 40,
    'status': 'aman',
    'unit': 'pcs',
    'subtitle': 'Stok harian cukup',
  },
];
```

## Design Specifications (Figma-Matched)

### Colors

- **Background**: `#FFF7F9` (Light pink)
- **Card Background**: `#FFFFFF` (White)
- **Alert Background**: `#FEE2E2` (Light red)
- **Alert Border**: `#EF4444` (Red)
- **Status Aman**: `#E8F5E9` background, `#2E7D32` text
- **Primary**: `#AF101A` (Red)

### Typography

- **Welcome Title**: 28px, Bold, Dark
- **Welcome Subtitle**: 16px, Regular, Secondary
- **Section Title**: 22px, Bold, Primary Red
- **Quantity**: 32px, Bold
- **Item Name**: 14px, SemiBold
- **Timestamp**: 12px, Regular, Secondary

### Spacing

- **Grid**: 2 columns, 12px gap
- **Card Padding**: 16px
- **Section Spacing**: 24px
- **Card Aspect Ratio**: 1.1

### Components

- **Border Radius**: 12px for cards, 8px for badges
- **Shadow**: Subtle shadow with 0.05 opacity
- **Icons**: 20-24px for card icons, 28px for nav icons

## TODO untuk Integrasi Backend

1. **Stock Data Provider**:
   - Buat provider untuk fetch data stok dari API
   - Real-time update menggunakan WebSocket/Polling
   - Cache data untuk offline mode
   - Implement threshold logic (20 pcs untuk status)

2. **Notification System**:
   - Fetch notifikasi dari API
   - Badge counter untuk unread notifications
   - Push notification integration

3. **Pull-to-Refresh**:
   - Connect ke API untuk fetch latest data
   - Update timestamp dari server
   - Handle error states

4. **Bottom Navigation**:
   - Implement Transaksi screen
   - Implement Riwayat screen
   - Implement Produk screen

## Design System

Semua komponen menggunakan design system yang sudah ada:

- **Colors**: `lib/core/theme/app_colors.dart`
- **Typography**: `lib/core/theme/app_text_styles.dart`
- **Dimensions**: `lib/core/constants/app_dimensions.dart`

## Navigasi

Dashboard ini dapat diakses melalui:

```dart
context.go(RouteConstants.dashboardPekerja);
```

Atau setelah login dengan role "Pekerja", user akan otomatis diarahkan ke dashboard ini.

## Testing

Untuk testing fitur ini:

1. Login dengan role "Pekerja":
   - Username: `pekerja1`
   - Password: (apa saja)

2. Dashboard akan menampilkan:
   - Welcome message dengan nama user
   - Notification bell di AppBar
   - Alert banner untuk Nori (stok kritis)
   - Grid 2x3 untuk 6 item stok
   - Bottom navigation dengan 4 menu
   - Pull-to-refresh functionality

3. Interaksi:
   - Swipe down untuk refresh
   - Tap alert banner untuk navigasi restock
   - Tap bottom nav items (akan show "Coming Soon")
   - Tap notification bell (akan show "Coming Soon")

## Changelog

### v2.0 - Figma-Matched Layout (Current)

- ✅ Redesign layout sesuai Figma mockup
- ✅ Grid 2 kolom untuk stock cards
- ✅ Compact card design dengan icon box
- ✅ Bottom navigation bar
- ✅ Pull-to-refresh functionality
- ✅ Timestamp dengan refresh icon
- ✅ Logo Panda di AppBar

### v1.0 - Initial Implementation (Legacy)

- ✅ List layout dengan detailed cards
- ✅ Quick actions section
- ✅ Today's summary
- ✅ Menu grid
- ✅ Development info banner

## Catatan

- ✅ Layout sudah 100% match dengan Figma mockup
- ✅ Semua UI components sudah diimplementasikan
- ✅ Pull-to-refresh sudah berfungsi
- ✅ Bottom navigation sudah ada (menu lain coming soon)
- ⚠️ Data stok masih hardcoded untuk testing
- ⚠️ Integrasi dengan backend akan dilakukan di sprint berikutnya
- ✅ UI sudah match dengan GitHub issue #8 dan Figma design
