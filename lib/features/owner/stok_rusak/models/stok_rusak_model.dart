class StokRusakItem {
  final String id;
  final String nama;
  final String kategori; // e.g., 'KADALUARSA', 'PECAH'
  final int jumlah;
  final String satuan; // e.g., 'Karton', 'Butir'
  final DateTime tanggal;
  final String alasan;

  StokRusakItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.jumlah,
    required this.satuan,
    required this.tanggal,
    required this.alasan,
  });
}

// Mock Data
final List<StokRusakItem> mockStokRusakData = [
  StokRusakItem(
    id: 'DMG-00421',
    nama: 'Susu UHT Full Cream',
    kategori: 'KADALUARSA',
    jumlah: 5,
    satuan: 'Karton',
    tanggal: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    alasan: 'Sudah melewati tanggal kedaluwarsa.',
  ),
  StokRusakItem(
    id: 'DMG-00418',
    nama: 'Telur Ayam Kampung',
    kategori: 'PECAH',
    jumlah: 12,
    satuan: 'Butir',
    tanggal: DateTime.now().subtract(const Duration(days: 3, hours: 5)),
    alasan: 'Pecah saat pengiriman.',
  ),
  StokRusakItem(
    id: 'DMG-00412',
    nama: 'Minyak Goreng',
    kategori: 'TUMPAH',
    jumlah: 2,
    satuan: 'Jerigen',
    tanggal: DateTime.now().subtract(const Duration(days: 5, hours: 1)),
    alasan: 'Kemasan bocor dan tumpah.',
  ),
];
