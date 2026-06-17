import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:financ_io/domain/entities/currency_quote_entity.dart';
import 'package:financ_io/domain/repositories/currency_quote_repository.dart';
import 'package:financ_io/presentation/dashboard/viewmodels/currency_quotes_viewmodel.dart';

class _MockCurrencyQuoteRepository extends Mock implements CurrencyQuoteRepository {}

void main() {
  late _MockCurrencyQuoteRepository repository;
  late CurrencyQuotesViewModel viewModel;

  const quotes = [
    CurrencyQuoteEntity(
      code: 'USD',
      name: 'Dólar Americano/Real Brasileiro',
      bid: 5.10,
      pctChange: -0.24,
    ),
  ];

  setUp(() {
    repository = _MockCurrencyQuoteRepository();
  });

  test('load sets success state when repository returns quotes', () async {
    when(() => repository.getLatestQuotes()).thenAnswer((_) async => quotes);
    viewModel = CurrencyQuotesViewModel(repository);

    await Future<void>.delayed(Duration.zero);

    expect(viewModel.state.isSuccess, isTrue);
    expect(viewModel.state.data, quotes);
    verify(() => repository.getLatestQuotes()).called(1);
  });

  test('load sets error state when repository throws', () async {
    when(() => repository.getLatestQuotes()).thenThrow(Exception('Sem conexão'));
    viewModel = CurrencyQuotesViewModel(repository);

    await Future<void>.delayed(Duration.zero);

    expect(viewModel.state.isError, isTrue);
    expect(viewModel.state.error, contains('Sem conexão'));
  });

  test('load sets empty state when repository returns no quotes', () async {
    when(() => repository.getLatestQuotes()).thenAnswer((_) async => []);
    viewModel = CurrencyQuotesViewModel(repository);

    await Future<void>.delayed(Duration.zero);

    expect(viewModel.state.isEmpty, isTrue);
  });

  test('load can be called again after error', () async {
    when(() => repository.getLatestQuotes()).thenThrow(Exception('Erro temporário'));
    viewModel = CurrencyQuotesViewModel(repository);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.state.isError, isTrue);

    when(() => repository.getLatestQuotes()).thenAnswer((_) async => quotes);
    await viewModel.load();

    expect(viewModel.state.isSuccess, isTrue);
    expect(viewModel.state.data, quotes);
    verify(() => repository.getLatestQuotes()).called(2);
  });
}
