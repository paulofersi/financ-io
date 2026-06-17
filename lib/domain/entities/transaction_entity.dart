enum TransactionType { income, expense }

enum PaymentMethod {
  pix,
  card,
  cash,
  transfer;

  static const expenseFormOptions = [pix, card, cash];

  String get label => switch (this) {
        pix => 'PIX',
        card => 'Cartão',
        cash => 'Dinheiro',
        transfer => 'Transferência',
      };
}

class TransactionLocation {
  const TransactionLocation({this.latitude, this.longitude, this.address});

  final double? latitude;
  final double? longitude;
  final String? address;

  bool get hasLocation => latitude != null && longitude != null;
}

class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.description,
    this.paymentMethod,
    this.location,
    this.createdAt,
  });

  final String id;
  final TransactionType type;
  final String title;
  final double amount;
  final String categoryId;
  final String? description;
  final DateTime date;
  final PaymentMethod? paymentMethod;
  final TransactionLocation? location;
  final DateTime? createdAt;

  bool get isIncome => type == TransactionType.income;
}
