import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/category_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/repositories/transaction_repository.dart';

class TransactionViewModel extends StateNotifier<AsyncState<List<TransactionEntity>>> {
  TransactionViewModel(this._txRepo, this._locationService) : super(const AsyncState()) {
    load();
  }

  final TransactionRepository _txRepo;
  final LocationService _locationService;
  final _uuid = const Uuid();

  bool isFetchingLocation = false;

  List<CategoryEntity> get categories => CategoryConstants.all;

  TransactionType? filterType;
  String searchQuery = '';

  Future<void> load({TransactionType? type}) async {
    filterType = type;
    state = AsyncState.loading();
    try {
      final list = await _txRepo.getTransactions(type: type);
      state = list.isEmpty ? AsyncState.empty() : AsyncState.success(_applySearch(list));
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }

  List<TransactionEntity> _applySearch(List<TransactionEntity> list) {
    if (searchQuery.isEmpty) return list;
    return list.where((t) => t.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();
  }

  void setSearch(String query) {
    searchQuery = query;
    if (state.data != null) {
      state = AsyncState.success(_applySearch(state.data!));
    }
  }

  TransactionEntity? findById(String id) {
    final list = state.data;
    if (list == null) return null;
    for (final tx in list) {
      if (tx.id == id) return tx;
    }
    return null;
  }

  Future<TransactionEntity?> getById(String id) async {
    final cached = findById(id);
    if (cached != null) return cached;
    try {
      return await _txRepo.getById(id);
    } catch (_) {
      return null;
    }
  }

  Future<void> create({
    required TransactionType type,
    required String title,
    required double amount,
    required String categoryId,
    String? description,
    DateTime? date,
    PaymentMethod? paymentMethod,
    TransactionLocation? location,
  }) async {
    state = AsyncState.loading();
    try {
      await _txRepo.create(TransactionEntity(
        id: _uuid.v4(),
        type: type,
        title: title,
        amount: amount,
        categoryId: categoryId,
        description: description,
        date: date ?? DateTime.now(),
        paymentMethod: paymentMethod,
        location: location,
      ));
      await load(type: filterType);
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }

  Future<void> update({
    required String id,
    required TransactionType type,
    required String title,
    required double amount,
    required String categoryId,
    String? description,
    required DateTime date,
    PaymentMethod? paymentMethod,
    TransactionLocation? location,
    DateTime? createdAt,
  }) async {
    state = AsyncState.loading();
    try {
      await _txRepo.update(TransactionEntity(
        id: id,
        type: type,
        title: title,
        amount: amount,
        categoryId: categoryId,
        description: description,
        date: date,
        paymentMethod: paymentMethod,
        location: location,
        createdAt: createdAt,
      ));
      await load(type: filterType);
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }

  Future<void> delete(String id) async {
    try {
      await _txRepo.delete(id);
      await load(type: filterType);
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }

  Future<TransactionLocation> fetchCurrentLocation() async {
    isFetchingLocation = true;
    try {
      return await _locationService.getCurrentLocation();
    } finally {
      isFetchingLocation = false;
    }
  }

  TransactionLocation? resolveLocation({
    TransactionLocation? gpsLocation,
    required String addressText,
  }) {
    return _locationService.buildLocation(existing: gpsLocation, addressText: addressText);
  }

  CategoryEntity? getCategory(String id) => CategoryConstants.findById(id);
}

final transactionViewModelProvider =
    StateNotifierProvider<TransactionViewModel, AsyncState<List<TransactionEntity>>>((ref) {
  return TransactionViewModel(
    ref.watch(transactionRepositoryProvider),
    ref.watch(locationServiceProvider),
  );
});
