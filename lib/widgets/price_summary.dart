import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../config/constants.dart';
import '../models/booking_model.dart';

class PriceSummary extends StatelessWidget {
  final BookingServiceType serviceType;
  final double surface;
  final double price;

  const PriceSummary({
    super.key,
    required this.serviceType,
    required this.surface,
    required this.price,
  });

  double _basePricePerSqm() {
    switch (serviceType) {
      case BookingServiceType.classique:
        return AppConstants.basePrices[AppConstants.serviceClassique] ?? 150.0;
      case BookingServiceType.grandNettoyage:
        return AppConstants.basePrices[AppConstants.serviceGrandNettoyage] ?? 250.0;
      case BookingServiceType.apresTravaux:
        return AppConstants.basePrices[AppConstants.serviceApresTravaux] ?? 350.0;
    }
  }

  String _serviceLabel() {
    switch (serviceType) {
      case BookingServiceType.classique:
        return 'Classique';
      case BookingServiceType.grandNettoyage:
        return 'Grand Nettoyage';
      case BookingServiceType.apresTravaux:
        return 'Après Travaux';
    }
  }

  String _formatPrice(double value) {
    return '${value.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )} DA';
  }

  @override
  Widget build(BuildContext context) {
    final basePrice = _basePricePerSqm();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Récapitulatif',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _buildRow('Type de service', _serviceLabel()),
          const SizedBox(height: 10),
          _buildRow('Surface', '${surface.toStringAsFixed(1)} m²'),
          const SizedBox(height: 10),
          _buildRow('Prix au m²', '${basePrice.toInt()} DA/m²'),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                _formatPrice(price),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
