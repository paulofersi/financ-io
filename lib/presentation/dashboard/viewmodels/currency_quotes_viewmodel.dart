import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/currency_quote_entity.dart';
import '../../../domain/repositories/currency_quote_repository.dart';

class CurrencyQuotesViewModel extends StateNotifier<AsyncState<List<CurrencyQuoteEntity>>> {
  CurrencyQuotesViewModel(this._repository) : super(const AsyncState()) {
    load();
  }

  final CurrencyQuoteRepository _repository;

  Future<void> load() async {
    state = AsyncState.loading();
    try {
      final quotes = await _repository.getLatestQuotes();
      if (quotes.isEmpty) {
        state = AsyncState.empty();
        return;
      }
      state = AsyncState.success(quotes);
    } catch (e) {
      state = AsyncState.withError(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}

final currencyQuotesViewModelProvider =
    StateNotifierProvider<CurrencyQuotesViewModel, AsyncState<List<CurrencyQuoteEntity>>>((ref) {
  return CurrencyQuotesViewModel(ref.watch(currencyQuoteRepositoryProvider));
});
