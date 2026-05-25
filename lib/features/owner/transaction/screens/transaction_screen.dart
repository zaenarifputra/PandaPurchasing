import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../widgets/transaction_card.dart';
import '../widgets/transaction_filter_chip.dart';
import '../widgets/transaction_summary_card.dart';
import '../widgets/transaction_detail_modal.dart';
import '../../../../models/transaction_model.dart';
import '../../../../providers/transaction_provider.dart';
import '../../widgets/owner_bottom_nav.dart';
import '../../widgets/owner_app_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({super.key});

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen> {
  PaymentMethod? _selectedFilter;
  DateTime _selectedDate = DateTime.now();
  bool _isMonthFilter = false;
  RealtimeChannel? _transactionChannel;

  @override
  void initState() {
    super.initState();
    _setupRealtime();
  }

  void _setupRealtime() {
    _transactionChannel = Supabase.instance.client
        .channel('public:transaction_screen')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transaksi',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allTransactionsProvider);
              ref.invalidate(filteredTransactionsProvider);
              ref.invalidate(todayRevenueProvider);
              ref.invalidate(thisMonthRevenueProvider);
              ref.invalidate(thisYearRevenueProvider);
              ref.invalidate(todayTransactionCountProvider);
            }
          },
        );
    _transactionChannel?.subscribe();
  }

  @override
  void dispose() {
    _transactionChannel?.unsubscribe();
    super.dispose();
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
        _isMonthFilter = false;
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
        _isMonthFilter = true;
      });
    }
  }

  bool _matchesSelectedPeriod(DateTime date) {
    final localDate = date.toLocal();
    if (_isMonthFilter) {
      return localDate.year == _selectedDate.year &&
          localDate.month == _selectedDate.month;
    }

    return localDate.year == _selectedDate.year &&
        localDate.month == _selectedDate.month &&
        localDate.day == _selectedDate.day;
  }

  List<Transaction> _visibleTransactions(List<Transaction> transactions) {
    return transactions.where((transaction) {
      final matchesPeriod = _matchesSelectedPeriod(transaction.transactionDate);
      final matchesPayment =
          _selectedFilter == null ||
          transaction.paymentMethod == _selectedFilter;
      return matchesPeriod && matchesPayment;
    }).toList();
  }

  int _sumActiveRevenue(List<Transaction> transactions) {
    return transactions
        .where((transaction) => transaction.status == TransactionStatus.aktif)
        .fold<int>(0, (sum, transaction) => sum + transaction.totalAmount);
  }

  int _countActiveTransactions(List<Transaction> transactions) {
    return transactions
        .where((transaction) => transaction.status == TransactionStatus.aktif)
        .length;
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
    // Watch transaction data from Supabase
    final transactionsAsync = ref.watch(allTransactionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: const OwnerAppBar(title: 'Riwayat Transaksi'),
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
                    setState(() => _selectedFilter = null);
                    ref.read(transactionFilterProvider.notifier).state = null;
                  },
                ),
                SizedBox(width: 8.w),
                TransactionFilterChip(
                  label: 'Tunai',
                  isSelected: _selectedFilter == PaymentMethod.tunai,
                  onTap: () {
                    setState(() => _selectedFilter = PaymentMethod.tunai);
                    ref.read(transactionFilterProvider.notifier).state =
                        PaymentMethod.tunai;
                  },
                ),
                SizedBox(width: 8.w),
                TransactionFilterChip(
                  label: 'QRIS',
                  isSelected: _selectedFilter == PaymentMethod.qris,
                  onTap: () {
                    setState(() => _selectedFilter = PaymentMethod.qris);
                    ref.read(transactionFilterProvider.notifier).state =
                        PaymentMethod.qris;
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
                  child: transactionsAsync.when(
                    data: (transactions) {
                      final visibleTransactions = _visibleTransactions(
                        transactions,
                      );
                      final revenue = _sumActiveRevenue(visibleTransactions);
                      return TransactionSummaryCard(
                        title: 'Total Hari Ini',
                        value:
                            'Rp ${NumberFormat('#,###', 'id_ID').format(revenue)}',
                        valueColor: const Color(0xFFB71C1C),
                      );
                    },
                    loading:
                        () => TransactionSummaryCard(
                          title: 'Total Hari Ini',
                          value: '...',
                          valueColor: const Color(0xFFB71C1C),
                        ),
                    error:
                        (_, __) => TransactionSummaryCard(
                          title: 'Total Hari Ini',
                          value: 'Rp 0',
                          valueColor: const Color(0xFFB71C1C),
                        ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: transactionsAsync.when(
                    data: (transactions) {
                      final visibleTransactions = _visibleTransactions(
                        transactions,
                      );
                      final count = _countActiveTransactions(
                        visibleTransactions,
                      );
                      return TransactionSummaryCard(
                        title: 'Transaksi',
                        value: count.toString(),
                        valueColor: Colors.black,
                      );
                    },
                    loading:
                        () => TransactionSummaryCard(
                          title: 'Transaksi',
                          value: '...',
                          valueColor: Colors.black,
                        ),
                    error:
                        (_, __) => TransactionSummaryCard(
                          title: 'Transaksi',
                          value: '0',
                          valueColor: Colors.black,
                        ),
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
                  _isMonthFilter
                      ? DateFormat('MMMM yyyy', 'id_ID').format(_selectedDate)
                      : DateFormat(
                        'dd MMM yyyy',
                        'id_ID',
                      ).format(_selectedDate),
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Row(
                  children: [
                    if (!_isMonthFilter)
                      Text(
                        DateFormat('EEEE', 'id_ID').format(_selectedDate),
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    if (!_isMonthFilter) SizedBox(width: 8.w),
                    InkWell(
                      onTap: _showFilterOptions,
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB71C1C).withValues(alpha: 0.1),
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

          // Transaction List from Supabase
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(allTransactionsProvider);
                ref.invalidate(filteredTransactionsProvider);
                ref.invalidate(todayRevenueProvider);
                ref.invalidate(thisMonthRevenueProvider);
                ref.invalidate(thisYearRevenueProvider);
                ref.invalidate(todayTransactionCountProvider);
              },
              color: const Color(0xFFB71C1C),
              child: transactionsAsync.when(
                data: (transactions) {
                  final visibleTransactions = _visibleTransactions(
                    transactions,
                  );

                  if (visibleTransactions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48.sp,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'Belum ada transaksi',
                            style: GoogleFonts.lexend(
                              fontSize: 14.sp,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: visibleTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = visibleTransactions[index];
                      return TransactionCard(
                        transaction: transaction,
                        onTap: () => _showTransactionDetail(transaction),
                      );
                    },
                  );
                },
                loading:
                    () => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFB71C1C),
                      ),
                    ),
                error:
                    (error, _) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48.sp,
                            color: Colors.red[300],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'Gagal memuat transaksi',
                            style: GoogleFonts.lexend(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          TextButton(
                            onPressed: () {
                              ref.invalidate(allTransactionsProvider);
                            },
                            child: Text(
                              'Coba Lagi',
                              style: GoogleFonts.lexend(
                                color: const Color(0xFFB71C1C),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 1),
    );
  }
}
