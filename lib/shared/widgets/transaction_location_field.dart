import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionLocationField extends StatelessWidget {
  const TransactionLocationField({
    super.key,
    required this.addressController,
    required this.location,
    required this.isLoading,
    required this.onUseCurrentLocation,
    required this.onPickOnMap,
    required this.onClear,
  });

  final TextEditingController addressController;
  final TransactionLocation? location;
  final bool isLoading;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onPickOnMap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasCoords = location?.hasLocation == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Localização (opcional)',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : onPickOnMap,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.map_outlined, size: 20),
            label: const Text('Marcar local no mapa'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isLoading ? null : onUseCurrentLocation,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: Color(0xFF2A2A2A)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  )
                : const Icon(Icons.my_location, size: 20),
            label: Text(isLoading ? 'Obtendo localização...' : 'Usar GPS atual'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: addressController,
          style: TextStyle(color: AppColors.textPrimary),
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'Endereço (preenchido pelo mapa ou manual)',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.surface,
            prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
        if (location != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.pin_drop, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        addressController.text.isNotEmpty
                            ? addressController.text
                            : location!.address ?? 'Local definido',
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      ),
                      if (hasCoords)
                        Text(
                          '${location!.latitude!.toStringAsFixed(5)}, ${location!.longitude!.toStringAsFixed(5)}',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClear,
                  icon: Icon(Icons.close, color: AppColors.textSecondary, size: 18),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
