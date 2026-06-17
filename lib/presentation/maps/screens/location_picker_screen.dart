import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/constants/map_config.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/map_styles.dart';
import '../../../domain/entities/transaction_entity.dart';

class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({super.key, this.initialLocation});

  final TransactionLocation? initialLocation;

  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  GoogleMapController? _mapController;
  LatLng? _selected;
  String? _address;
  bool _initializing = true;
  bool _gpsLoading = false;
  bool _resolvingAddress = false;

  @override
  void initState() {
    super.initState();
    _initCenter();
  }

  Future<void> _initCenter() async {
    final center = await ref.read(locationServiceProvider).resolveMapCenter(
          seed: widget.initialLocation,
        );
    if (!mounted) return;
    setState(() {
      _selected = center;
      _address = widget.initialLocation?.address;
      _initializing = false;
    });
    if (widget.initialLocation?.hasLocation == true) {
      _reverseGeocode(center);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() => _resolvingAddress = true);
    try {
      final loc = await ref.read(locationServiceProvider).resolveCoordinates(
            point.latitude,
            point.longitude,
          );
      if (mounted) setState(() => _address = loc.address);
    } finally {
      if (mounted) setState(() => _resolvingAddress = false);
    }
  }

  Future<void> _onMapTap(LatLng point) async {
    setState(() => _selected = point);
    await _reverseGeocode(point);
  }

  Future<void> _useGps() async {
    setState(() => _gpsLoading = true);
    try {
      final loc = await ref.read(locationServiceProvider).getCurrentLocation();
      final point = LatLng(loc.latitude!, loc.longitude!);
      if (!mounted) return;
      setState(() {
        _selected = point;
        _address = loc.address;
      });
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(point, MapConfig.pickerZoom),
      );
    } catch (e) {
      if (!mounted) return;
      context.showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _gpsLoading = false);
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_selected == null) return;
    context.pop(
      TransactionLocation(
        latitude: _selected!.latitude,
        longitude: _selected!.longitude,
        address: _address,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Marcar no mapa'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        actions: [
          TextButton(onPressed: _selected == null ? null : _confirm, child: const Text('Confirmar')),
        ],
      ),
      body: _initializing || _selected == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _selected!,
                    zoom: MapConfig.pickerZoom,
                  ),
                  style: MapStyles.dark,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: {
                    Marker(
                      markerId: const MarkerId('picked'),
                      position: _selected!,
                      draggable: true,
                      onDragEnd: _onMapTap,
                    ),
                  },
                  onMapCreated: (controller) => _mapController = controller,
                  onTap: _onMapTap,
                ),
                if (_gpsLoading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x88000000),
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    ),
                  ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: 16,
                  child: Material(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.touch_app, color: AppColors.primary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Toque no mapa ou arraste o pin para marcar o local',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _gpsLoading ? null : _useGps,
                          icon: const Icon(Icons.my_location),
                          label: const Text('Ir para minha localização'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            backgroundColor: AppColors.card,
                            side: const BorderSide(color: Color(0xFF2A2A2A)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on, color: AppColors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _resolvingAddress
                                    ? Text('Buscando endereço...', style: TextStyle(color: AppColors.textSecondary))
                                    : Text(
                                        _address ?? 'Coordenadas selecionadas',
                                        style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
