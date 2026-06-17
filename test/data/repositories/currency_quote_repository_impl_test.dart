import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lib_awesome_currency_api/lib_awesome_currency_api.dart';

import 'package:financ_io/data/repositories/currency_quote_repository_impl.dart';

import '../../helpers/awesome_api_fixtures.dart';

void main() {
  group('CurrencyQuoteRepositoryImpl', () {
    test('getLatestQuotes maps API models to domain entities', () async {
      final repository = CurrencyQuoteRepositoryImpl(
        AwesomeApiDataSource(
          client: MockClient((_) async => http.Response(awesomeApiSuccessBody, 200)),
        ),
      );

      final quotes = await repository.getLatestQuotes();

      expect(quotes.length, 2);
      expect(quotes.first.code, isNotEmpty);
      expect(quotes.first.bid, greaterThan(0));
      expect(quotes.first.updatedAt, isNotNull);
    });

    test('getLatestQuotes uses custom currency pairs', () async {
      final repository = CurrencyQuoteRepositoryImpl(
        AwesomeApiDataSource(
          client: MockClient((request) async {
            expect(request.url.path, contains('USD-BRL'));
            return http.Response(
              '''
{
  "USDBRL": {
    "code": "USD",
    "name": "Dólar Americano/Real Brasileiro",
    "bid": "5.2000",
    "pctChange": "0.50",
    "create_date": "2026-06-16 12:00:00"
  }
}
''',
              200,
            );
          }),
        ),
      );

      final quotes = await repository.getLatestQuotes(pairs: ['USD-BRL']);

      expect(quotes.length, 1);
      expect(quotes.single.code, 'USD');
      expect(quotes.single.bid, 5.2);
    });
  });
}
