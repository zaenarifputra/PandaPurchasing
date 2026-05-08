import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../widgets/transaction_card.dart';
import '../widgets/transaction_filter_chip.dart';
import '../widgets/transaction_summary_card.dart';
import '../widgets/transaction_detail_modal.dart';
import '../../../../models/transaction_model.dart';
import '../../widgets/owner_bottom_nav.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  PaymentMethod? _selectedFilter;
  DateTime _selectedDate = DateTime.now();

  // Mock data - nanti akan diganti dengan data dari API
  final List<Transaction> _mockTransactions = [
    Transaction(
      id: '1',
      transactionNumber: '#0042',
      transactionDate: DateTime.now().subtract(const Duration(hours: 2)),
      cashierName: 'Siti',
      paymentMethod: PaymentMethod.tunai,
      status: TransactionStatus.aktif,
      items: [
        const TransactionItem(
          productName: 'Kukus Kecil',
          quantity: 2,
          pricePerItem: 15000,
          totalPrice: 30000,
        ),
        const TransactionItem(
          productName: 'Bakar Pedas',
          quantity: 1,
          pricePerItem: 12000,
          totalPrice: 12000,
        ),
        const TransactionItem(
          productName: 'Es Teh',
          quantity: 3,
          pricePerItem: 5000,
          totalPrice: 15000,
        ),
      ],
      totalAmount: 47000,
    ),
    Transaction(
      id: '2',
      transactionNumber: '#0041',
      transactionDate: DateTime.now().subtract(const Duration(hours: 4)),
      cashierName: 'Siti',
      paymentMethod: PaymentMethod.qris,
      status: TransactionStatus.aktif,
      items: [
        const TransactionItem(
          productName: 'Paket Komplit',
          quantity: 4,
          pricePerItem: 25000,
          totalPrice: 100000,
        ),
        const TransactionItem(
          productName: 'Kerupuk Kaleng',
          quantity: 2,
          pricePerItem: 14250,
          totalPrice: 28500,
        ),
      ],
      totalAmount: 128500,
    ),
    Transaction(
      id: '3',
      transactionNumber: '#0040',
      transactionDate: DateTime.now().subtract(const Duration(hours: 5)),
      cashierName: 'Budi',
      paymentMethod: PaymentMethod.tunai,
      status: TransactionStatus.dibatalkan,
      items: [
        const TransactionItem(
          productName: 'Nasi Goreng Gila',
          quantity: 1,
          pricePerItem: 25000,
          totalPrice: 25000,
        ),
      ],
      totalAmount: 25000,
    ),
    Transaction(
      id: '4',
      transactionNumber: '#0039',
      transactionDate: DateTime.now().subtract(const Duration(hours: 6)),
      cashierName: 'Siti',
      paymentMethod: PaymentMethod.tunai,
      status: TransactionStatus.aktif,
      items: [
        const TransactionItem(
          productName: 'Kukus Besar',
          quantity: 1,
          pricePerItem: 20000,
          totalPrice: 20000,
        ),
        const TransactionItem(
          productName: 'Es Jeruk',
          quantity: 1,
          pricePerItem: 12000,
          totalPrice: 12000,
        ),
      ],
      totalAmount: 32000,
    ),
    Transaction(
      id: '5',
      transactionNumber: '#0038',
      transactionDate: DateTime.now().subtract(const Duration(hours: 7)),
      cashierName: 'Budi',
      paymentMethod: PaymentMethod.qris,
      status: TransactionStatus.aktif,
      items: [
        const TransactionItem(
          productName: 'Sate Maranggi',
          quantity: 10,
          pricePerItem: 4000,
          totalPrice: 40000,
        ),
      ],
      totalAmount: 40000,
    ),
  ];

  List<Transaction> get _filteredTransactions {
    if (_selectedFilter == null) {
      return _mockTransactions;
    }
    return _mockTransactions
        .where((t) => t.paymentMethod == _selectedFilter)
        .toList();
  }

  double get _totalToday {
    return _filteredTransactions
        .where((t) => t.status == TransactionStatus.aktif)
        .fold(0, (sum, t) => sum + t.totalAmount);
  }

  int get _transactionCount {
    return _filteredTransactions
        .where((t) => t.status == TransactionStatus.aktif)
        .length;
  }

  void _showTransactionDetail(Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TransactionDetailModal(transaction: transaction),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('id', 'ID'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFFB71C1C),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
      locale: const Locale('id', 'ID'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFFB71C1C),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder:
          (context) => Container(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Transaksi',
                  style: GoogleFonts.lexend(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 20.h),
                ListTile(
                  leading: const Icon(
                    Icons.calendar_today,
                    color: Color(0xFFB71C1C),
                  ),
                  title: Text(
                    'Filter Berdasarkan Tanggal',
                    style: GoogleFonts.lexend(fontSize: 14.sp),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _selectDate();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFFB71C1C),
                  ),
                  title: Text(
                    'Filter Berdasarkan Bulan',
                    style: GoogleFonts.lexend(fontSize: 14.sp),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _selectMonth();
                  },
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.pink[50],
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                'assets/images/panda_mascot.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Riwayat Transaksi',
              style: GoogleFonts.lexend(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFB71C1C),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                TransactionFilterChip(
                  label: 'Semua',
                  isSelected: _selectedFilter == null,
                  onTap: () {
                    setState(() {
                      _selectedFilter = null;
                    });
                  },
                ),
                SizedBox(width: 8.w),
                TransactionFilterChip(
                  label: 'Tunai',
                  isSelected: _selectedFilter == PaymentMethod.tunai,
                  onTap: () {
                    setState(() {
                      _selectedFilter = PaymentMethod.tunai;
                    });
                  },
                ),
                SizedBox(width: 8.w),
                TransactionFilterChip(
                  label: 'QRIS',
                  isSelected: _selectedFilter == PaymentMethod.qris,
                  onTap: () {
                    setState(() {
                      _selectedFilter = PaymentMethod.qris;
                    });
                  },
                ),
              ],
            ),
          ),

          // Summary Cards
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Expanded(
                  child: TransactionSummaryCard(
                    title: 'Total Hari Ini',
                    value:
                        'Rp ${NumberFormat('#,###', 'id_ID').format(_totalToday)}',
                    valueColor: const Color(0xFFB71C1C),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TransactionSummaryCard(
                    title: 'Transaksi',
                    value: _transactionCount.toString(),
                    valueColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          // Date Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDate),
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      DateFormat('EEEE', 'id_ID').format(_selectedDate),
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    InkWell(
                      onTap: _showFilterOptions,
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB71C1C).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Icon(
                          Icons.filter_list,
                          size: 18.sp,
                          color: const Color(0xFFB71C1C),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Transaction List
          Expanded(
            child:
                _filteredTransactions.isEmpty
                    ? Center(
                      child: Text(
                        'Tidak ada transaksi',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    )
                    : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: _filteredTransactions.length,
                      itemBuilder: (context, index) {
                        final transaction = _filteredTransactions[index];
                        return TransactionCard(
                          transaction: transaction,
                          onTap: () => _showTransactionDetail(transaction),
                        );
                      },
                    ),
          ),
        ],
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 1),
    );
  }
}
