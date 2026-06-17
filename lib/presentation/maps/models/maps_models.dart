import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/transaction_entity.dart';

class MapTransactionPin {
  const MapTransactionPin({
    required this.transaction,
    this.category,
  });

  final TransactionEntity transaction;
  final CategoryEntity? category;

  LatLng get position => LatLng(
        transaction.location!.latitude!,
        transaction.location!.longitude!,
      );

  double get markerHue => transaction.isIncome ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueOrange;
}
