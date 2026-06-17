import '../entities/currency_quote_entity.dart';

abstract class CurrencyQuoteRepository {
  Future<List<CurrencyQuoteEntity>> getLatestQuotes({List<String>? pairs});
}
