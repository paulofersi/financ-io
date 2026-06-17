import '../../domain/entities/category_entity.dart';

class CategoryConstants {
  CategoryConstants._();

  static const List<CategoryEntity> income = [
    CategoryEntity(
      id: 'income_salario',
      name: 'Salário',
      icon: 'work',
      color: '#FF6B00',
      type: CategoryType.income,
    ),
    CategoryEntity(
      id: 'income_freelance',
      name: 'Freelance',
      icon: 'laptop',
      color: '#4D8DFF',
      type: CategoryType.income,
    ),
    CategoryEntity(
      id: 'income_investimentos',
      name: 'Investimentos',
      icon: 'trending_up',
      color: '#00C853',
      type: CategoryType.income,
    ),
    CategoryEntity(
      id: 'income_comissao',
      name: 'Comissão',
      icon: 'payments',
      color: '#FF8A3D',
      type: CategoryType.income,
    ),
    CategoryEntity(
      id: 'income_venda',
      name: 'Venda',
      icon: 'sell',
      color: '#9C27B0',
      type: CategoryType.income,
    ),
  ];

  static const List<CategoryEntity> expense = [
    CategoryEntity(
      id: 'expense_alimentacao',
      name: 'Alimentação',
      icon: 'restaurant',
      color: '#FF6B00',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_transporte',
      name: 'Transporte',
      icon: 'directions_car',
      color: '#4D8DFF',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_mercado',
      name: 'Mercado',
      icon: 'shopping_cart',
      color: '#00C853',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_saude',
      name: 'Saúde',
      icon: 'medical_services',
      color: '#FF5252',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_educacao',
      name: 'Educação',
      icon: 'school',
      color: '#FF8A3D',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_streaming',
      name: 'Streaming',
      icon: 'movie',
      color: '#9C27B0',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_moradia',
      name: 'Moradia',
      icon: 'home',
      color: '#607D8B',
      type: CategoryType.expense,
    ),
    CategoryEntity(
      id: 'expense_lazer',
      name: 'Lazer',
      icon: 'sports_esports',
      color: '#E91E63',
      type: CategoryType.expense,
    ),
  ];

  static const List<CategoryEntity> all = [...income, ...expense];

  static List<CategoryEntity> byType(CategoryType type) =>
      type == CategoryType.income ? income : expense;

  static CategoryEntity? findById(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
