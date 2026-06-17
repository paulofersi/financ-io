import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/constants/map_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/map_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../shared/widgets/async_widgets.dart';
import '../../../shared/widgets/transaction_map_bottom_sheet.dart';
import '../../transactions/viewmodels/transaction_viewmodel.dart';
import '../models/maps_models.dart';

class MapsScreen extends ConsumerStatefulWidget {
  const MapsScreen({super.key});

  @override
  ConsumerState<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends ConsumerState<MapsScreen> {
  GoogleMapController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  List<MapTransactionPin> _buildPins(List<TransactionEntity> transactions) {
    final vm = ref.read(transactionViewModelProvider.notifier);
    return transactions
        .where((t) => t.location?.hasLocation == true)
        .map((t) => MapTransactionPin(transaction: t, category: vm.getCategory(t.categoryId)))
        .toList();
  }

  Set<Marker> _buildMarkers(List<MapTransactionPin> pins) {
    return pins
        .map(
          (pin) => Marker(
            markerId: MarkerId(pin.transaction.id),
            position: pin.position,
            icon: BitmapDescriptor.defaultMarkerWithHue(pin.markerHue),
            onTap: () => showTransactionMapBottomSheet(
              context,
              transaction: pin.transaction,
              category: pin.category,
            ),
          ),
        )
        .toSet();
  }

  Future<void> _fitBounds(List<MapTransactionPin> pins) async {
    if (pins.isEmpty || _controller == null) return;
    if (pins.length == 1) {
      await _controller!.animateCamera(
        CameraUpdate.newLatLngZoom(pins.first.position, MapConfig.pickerZoom),
      );
      return;
    }

    var minLat = pins.first.position.latitude;
    var maxLat = minLat;
    var minLng = pins.first.position.longitude;
    var maxLng = minLng;

    for (final pin in pins) {
      final lat = pin.position.latitude;
      final lng = pin.position.longitude;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    await _controller!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 64));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mapa financeiro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(transactionViewModelProvider.notifier).load(),
          ),
        ],
      ),
      body: AsyncBuilder(
        state: state,
        onRetry: () => ref.read(transactionViewModelProvider.notifier).load(),
        builder: (transactions) {
          final pins = _buildPins(transactions);
          final markers = _buildMarkers(pins);

          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: const CameraPosition(
                        target: MapConfig.defaultCenter,
                        zoom: MapConfig.mapTabZoom,
                      ),
                      style: MapStyles.dark,
                      markers: markers,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      zoomControlsEnabled: false,
                      onMapCreated: (controller) async {
                        _controller = controller;
                        await _fitBounds(pins);
                      },
                    ),
                    if (pins.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.map_outlined, size: 48, color: AppColors.textSecondary),
                              SizedBox(height: 12),
                              Text(
                                'Nenhuma transação com localização',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Marque o local ao cadastrar uma transação',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (pins.isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.3),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: pins.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final pin = pins[index];
                      final tx = pin.transaction;
                      return _MapListChip(
                        pin: pin,
                        onTap: () {
                          _controller?.animateCamera(
                            CameraUpdate.newLatLngZoom(pin.position, MapConfig.pickerZoom),
                          );
                          showTransactionMapBottomSheet(
                            context,
                            transaction: tx,
                            category: pin.category,
                          );
                        },
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MapListChip extends StatelessWidget {
  const _MapListChip({required this.pin, required this.onTap});
  final MapTransactionPin pin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tx = pin.transaction;
    final color = tx.isIncome ? AppColors.success : AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  Formatters.currency(tx.amount),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (tx.location?.address?.isNotEmpty == true) ...[
              const SizedBox(height: 6),
              Text(
                tx.location!.address!,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
