import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_item.dart';
import '../../domain/usecases/transaction/create_transaction.dart';
import '../../domain/usecases/transaction/get_all_transactions.dart';
import '../../domain/usecases/transaction/get_daily_sales.dart';
import '../../domain/usecases/transaction/get_monthly_sales.dart';
import '../../domain/usecases/transaction/get_transactions_by_date_range.dart';
import '../../domain/usecases/transaction/get_daily_profit.dart';
import '../../domain/usecases/transaction/get_monthly_profit.dart';

import '../../data/repositories/transaction_repository_impl.dart';
import '../../data/datasources/local/transaction_local_datasource.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../core/usecases/usecase.dart'; // Hanya impor dari sini untuk NoParams, DateTimeParams, DateRangeParams
import '../../core/error/failures.dart';

// Database Helper (Dipindahkan ke sini agar mudah diakses oleh provider lain di file ini)
final databaseHelperProvider = Provider((ref) => DatabaseHelper());

// Data Sources
final transactionLocalDataSourceProvider = Provider(
  (ref) => TransactionLocalDataSourceImpl(
    databaseHelper: ref.read(databaseHelperProvider),
  ),
);

// Repositories
final transactionRepositoryProvider = Provider(
  (ref) => TransactionRepositoryImpl(
    localDataSource: ref.read(transactionLocalDataSourceProvider),
  ),
);

// Use Cases
final createTransactionUseCaseProvider = Provider(
  (ref) => CreateTransaction(ref.read(transactionRepositoryProvider)),
);
final getAllTransactionsUseCaseProvider = Provider(
  (ref) => GetAllTransactions(ref.read(transactionRepositoryProvider)),
);
final getDailySalesUseCaseProvider = Provider(
  (ref) => GetDailySales(ref.read(transactionRepositoryProvider)),
);
final getMonthlySalesUseCaseProvider = Provider(
  (ref) => GetMonthlySales(ref.read(transactionRepositoryProvider)),
);
final getTransactionsByDateRangeUseCaseProvider = Provider(
  (ref) => GetTransactionsByDateRange(ref.read(transactionRepositoryProvider)),
);
final getDailyProfitUseCaseProvider = Provider(
  (ref) => GetDailyProfit(ref.read(transactionRepositoryProvider)),
);
final getMonthlyProfitUseCaseProvider = Provider(
  (ref) => GetMonthlyProfit(ref.read(transactionRepositoryProvider)),
);

class TransactionNotifier extends StateNotifier<AsyncValue<List<Transaction>>> {
  final GetAllTransactions _getAllTransactions;
  final CreateTransaction _createTransaction;
  final GetTransactionsByDateRange _getTransactionsByDateRange;

  TransactionNotifier(
    this._getAllTransactions,
    this._createTransaction,
    this._getTransactionsByDateRange,
  ) : super(const AsyncValue.loading()) {
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    state = const AsyncValue.loading();
    final result = await _getAllTransactions(NoParams());
    result.fold(
      (failure) => state = AsyncValue.error(
        _mapFailureToMessage(failure),
        StackTrace.current,
      ),
      (transactions) => state = AsyncValue.data(transactions),
    );
  }

  Future<void> fetchTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    state = const AsyncValue.loading();
    final result = await _getTransactionsByDateRange(
      DateRangeParams(startDate: startDate, endDate: endDate),
    );
    result.fold(
      (failure) => state = AsyncValue.error(
        _mapFailureToMessage(failure),
        StackTrace.current,
      ),
      (transactions) => state = AsyncValue.data(transactions),
    );
  }

  Future<bool> addTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    final result = await _createTransaction(
      CreateTransactionParams(transaction: transaction, items: items),
    );
    return result.fold(
      (failure) {
        state = AsyncValue.error(
          _mapFailureToMessage(failure),
          StackTrace.current,
        );
        return false;
      },
      (newTransaction) {
        fetchTransactions();
        return true;
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case DatabaseFailure f:
        return 'Kesalahan Database: ${f.message}';
      case CacheFailure f:
        return 'Kesalahan Cache: ${f.message}';
      case InvalidInputFailure f:
        return 'Input Tidak Valid: ${f.message}';
      default:
        return 'Terjadi Kesalahan Tidak Diketahui';
    }
  }
}

final transactionNotifierProvider =
    StateNotifierProvider<TransactionNotifier, AsyncValue<List<Transaction>>>((
      ref,
    ) {
      return TransactionNotifier(
        ref.read(getAllTransactionsUseCaseProvider),
        ref.read(createTransactionUseCaseProvider),
        ref.read(getTransactionsByDateRangeUseCaseProvider),
      );
    });

final dailySalesProvider = FutureProvider.family<double, DateTime>((
  ref,
  date,
) async {
  ref.watch(transactionNotifierProvider);
  final getDailySales = ref.read(getDailySalesUseCaseProvider);
  final result = await getDailySales(DateTimeParams(date: date));
  return result.fold(
    (failure) => throw Exception(_mapFailureToMessageStatic(failure)),
    (total) => total,
  );
});

final monthlySalesProvider = FutureProvider.family<double, DateTime>((
  ref,
  date,
) async {
  ref.watch(transactionNotifierProvider);
  final getMonthlySales = ref.read(getMonthlySalesUseCaseProvider);
  final result = await getMonthlySales(DateTimeParams(date: date));
  return result.fold(
    (failure) => throw Exception(_mapFailureToMessageStatic(failure)),
    (total) => total,
  );
});

final dailyProfitProvider = FutureProvider.family<double, DateTime>((
  ref,
  date,
) async {
  ref.watch(transactionNotifierProvider);
  final getDailyProfit = ref.read(getDailyProfitUseCaseProvider);
  final result = await getDailyProfit(DateTimeParams(date: date));
  return result.fold(
    (failure) => throw Exception(_mapFailureToMessageStatic(failure)),
    (total) => total,
  );
});

final monthlyProfitProvider = FutureProvider.family<double, DateTime>((
  ref,
  date,
) async {
  ref.watch(transactionNotifierProvider);
  final getMonthlyProfit = ref.read(getMonthlyProfitUseCaseProvider);
  final result = await getMonthlyProfit(DateTimeParams(date: date));
  return result.fold(
    (failure) => throw Exception(_mapFailureToMessageStatic(failure)),
    (total) => total,
  );
});

String _mapFailureToMessageStatic(Failure failure) {
  switch (failure) {
    case DatabaseFailure f:
      return 'Kesalahan Database: ${f.message}';
    case CacheFailure f:
      return 'Kesalahan Cache: ${f.message}';
    case InvalidInputFailure f:
      return 'Input Tidak Valid: ${f.message}';
    default:
      return 'Terjadi Kesalahan Tidak Diketahui';
  }
}

/// Returns a list of 7 daily sales totals for the current week (Mon-Sun).
final weeklySalesProvider = FutureProvider<List<double>>((ref) async {
  ref.watch(transactionNotifierProvider);
  final getDailySales = ref.read(getDailySalesUseCaseProvider);
  final now = DateTime.now();
  // Find the Monday of this week
  final monday = now.subtract(Duration(days: now.weekday - 1));

  final List<double> weeklySales = [];
  for (int i = 0; i < 7; i++) {
    final day = DateTime(monday.year, monday.month, monday.day + i);
    final result = await getDailySales(DateTimeParams(date: day));
    weeklySales.add(result.fold((_) => 0.0, (total) => total));
  }
  return weeklySales;
});

/// Returns a list of monthly profit totals for the last 5 months.
final monthlyProfitListProvider = FutureProvider<List<double>>((ref) async {
  ref.watch(transactionNotifierProvider);
  final getMonthlyProfit = ref.read(getMonthlyProfitUseCaseProvider);
  final now = DateTime.now();

  final List<double> monthlyProfits = [];
  for (int i = 4; i >= 0; i--) {
    final month = DateTime(now.year, now.month - i, 1);
    final result = await getMonthlyProfit(DateTimeParams(date: month));
    monthlyProfits.add(result.fold((_) => 0.0, (total) => total));
  }
  return monthlyProfits;
});

