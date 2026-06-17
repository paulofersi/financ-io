import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_awesome_currency_api/lib_awesome_currency_api.dart';

import '../../data/repositories/currency_quote_repository_impl.dart';
import '../../data/repositories/firebase/firebase_auth_repository.dart';
import '../../data/repositories/firebase/firebase_salary_repository.dart';
import '../../data/repositories/firebase/firebase_transaction_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/currency_quote_repository.dart';
import '../../domain/repositories/salary_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

final awesomeApiDataSourceProvider = Provider<AwesomeApiDataSource>((ref) => AwesomeApiDataSource());

final currencyQuoteRepositoryProvider = Provider<CurrencyQuoteRepository>(
  (ref) => CurrencyQuoteRepositoryImpl(ref.watch(awesomeApiDataSourceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) => FirebaseAuthRepository());

final transactionRepositoryProvider =
    Provider<TransactionRepository>((ref) => FirebaseTransactionRepository());

final salaryRepositoryProvider = Provider<SalaryRepository>((ref) => FirebaseSalaryRepository());

final authStateProvider = StreamProvider((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
