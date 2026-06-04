import 'package:flutter/material.dart';

/// Model untuk item bahan baku di daftar restock
class RestockItem {
  final String id;
  final String nama;
  final double sisaStok;
  final String satuan;
  int jumlahRestock;
  final bool isFromMenu; // true = dari menu, false = manual entry

  RestockItem({
    required this.id,
    required this.nama,
    required this.sisaStok,
    required this.satuan,
    this.jumlahRestock = 0,
    this.isFromMenu = true,
  });

  RestockItem copyWith({
    String? id,
    String? nama,
    double? sisaStok,
    String? satuan,
    int? jumlahRestock,
    bool? isFromMenu,
  }) {
    return RestockItem(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      sisaStok: sisaStok ?? this.sisaStok,
      satuan: satuan ?? this.satuan,
      jumlahRestock: jumlahRestock ?? this.jumlahRestock,
      isFromMenu: isFromMenu ?? this.isFromMenu,
    );
  }
}

/// Model untuk riwayat restock
class RestockHistory {
  final String id;
  final String namaBahan;
  final int jumlah;
  final String satuan;
  final DateTime tanggal;
  final String dicatatOleh;
  final String sumberItem; // 'menu' atau 'manual'

  const RestockHistory({
    required this.id,
    required this.namaBahan,
    required this.jumlah,
    required this.satuan,
    required this.tanggal,
    required this.dicatatOleh,
    required this.sumberItem,
  });
}

/// Status level stok
enum StokStatus { aman, menipis, kritis }

extension StokStatusExt on StokStatus {
  String get label {
    switch (this) {
      case StokStatus.aman:
        return 'Aman';
      case StokStatus.menipis:
        return 'Menipis';
      case StokStatus.kritis:
        return 'Kritis';
    }
  }

  Color get color {
    switch (this) {
      case StokStatus.aman:
        return const Color(0xFF2E7D32);
      case StokStatus.menipis:
        return const Color(0xFFE65100);
      case StokStatus.kritis:
        return const Color(0xFFB71C1C);
    }
  }

  Color get bgColor {
    switch (this) {
      case StokStatus.aman:
        return const Color(0xFFE8F5E9);
      case StokStatus.menipis:
        return const Color(0xFFFFF3E0);
      case StokStatus.kritis:
        return const Color(0xFFFFEBEE);
    }
  }
}

/// Mock data bahan baku yang tersedia di menu
final List<RestockItem> mockBahanBaku = [
  RestockItem(
    id: '1',
    nama: 'Ayam Original',
    sisaStok: 5,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '2',
    nama: 'Keju',
    sisaStok: 12,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '3',
    nama: 'Nori',
    sisaStok: 20,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '4',
    nama: 'Saus BBQ',
    sisaStok: 8,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '5',
    nama: 'Biji Kopi Arabika',
    sisaStok: 12,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '6',
    nama: 'Susu UHT Full Cream',
    sisaStok: 24,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '7',
    nama: 'Tepung Terigu',
    sisaStok: 30,
    satuan: 'pcs',
  ),
  RestockItem(
    id: '8',
    nama: 'Gula Pasir',
    sisaStok: 15,
    satuan: 'pcs',
  ),
];

/// Mock data riwayat restock
final List<RestockHistory> mockRestockHistory = [
  RestockHistory(
    id: 'r1',
    namaBahan: 'Ayam Original',
    jumlah: 10,
    satuan: 'pcs',
    tanggal: DateTime.now().subtract(const Duration(hours: 3)),
    dicatatOleh: 'Owner',
    sumberItem: 'menu',
  ),
  RestockHistory(
    id: 'r2',
    namaBahan: 'Nori',
    jumlah: 50,
    satuan: 'pcs',
    tanggal: DateTime.now().subtract(const Duration(days: 1)),
    dicatatOleh: 'Owner',
    sumberItem: 'menu',
  ),
  RestockHistory(
    id: 'r3',
    namaBahan: 'Sumpit',
    jumlah: 200,
    satuan: 'pcs',
    tanggal: DateTime.now().subtract(const Duration(days: 2)),
    dicatatOleh: 'Owner',
    sumberItem: 'manual',
  ),
  RestockHistory(
    id: 'r4',
    namaBahan: 'Keju',
    jumlah: 5,
    satuan: 'pcs',
    tanggal: DateTime.now().subtract(const Duration(days: 3)),
    dicatatOleh: 'Owner',
    sumberItem: 'menu',
  ),
  RestockHistory(
    id: 'r5',
    namaBahan: 'Plastik Takeaway',
    jumlah: 100,
    satuan: 'pcs',
    tanggal: DateTime.now().subtract(const Duration(days: 5)),
    dicatatOleh: 'Owner',
    sumberItem: 'manual',
  ),
];
