class CurrencyQuoteEntity {
  const CurrencyQuoteEntity({
    required this.code,
    required this.name,
    required this.bid,
    required this.pctChange,
    this.updatedAt,
  });

  final String code;
  final String name;
  final double bid;
  final double pctChange;
  final DateTime? updatedAt;

  bool get isPositiveChange => pctChange >= 0;
}
