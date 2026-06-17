import 'package:flutter/material.dart';

class IconHelper {
  IconHelper._();

  static IconData fromName(String name) {
    const map = {
      'restaurant': Icons.restaurant,
      'directions_car': Icons.directions_car,
      'shopping_cart': Icons.shopping_cart,
      'medical_services': Icons.medical_services,
      'school': Icons.school,
      'movie': Icons.movie,
      'home': Icons.home,
      'sports_esports': Icons.sports_esports,
      'work': Icons.work,
      'laptop': Icons.laptop_mac,
      'trending_up': Icons.trending_up,
      'payments': Icons.payments,
      'sell': Icons.sell,
      'category': Icons.category,
    };
    return map[name] ?? Icons.category;
  }

  static Color colorFromHex(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}
