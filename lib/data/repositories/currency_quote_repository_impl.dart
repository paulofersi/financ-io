import 'package:lib_awesome_currency_api/lib_awesome_currency_api.dart';

import '../../domain/entities/currency_quote_entity.dart';
import '../../domain/repositories/currency_quote_repository.dart';

class CurrencyQuoteRepositoryImpl implements CurrencyQuoteRepository {
  CurrencyQuoteRepositoryImpl(this._dataSource);

  final AwesomeApiDataSource _dataSource;

  @override
  Future<List<CurrencyQuoteEntity>> getLatestQuotes({
    List<String>? pairs,
  }) async {
    final quotes = await _dataSource.fetchLatestQuotes(pairs ?? AwesomeApiConstants.defaultCurrencyPairs);
    return quotes.map(_toEntity).toList();
  }

  CurrencyQuoteEntity _toEntity(CurrencyQuote quote) => CurrencyQuoteEntity(
        code: quote.code,
        name: quote.name,
        bid: quote.bid,
        pctChange: quote.pctChange,
        updatedAt: quote.updatedAt,
      );
}
