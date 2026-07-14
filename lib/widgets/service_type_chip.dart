import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../config/constants.dart';

class ServiceTypeChip extends StatelessWidget {
  final String serviceType;
  final bool isSelected;
  final VoidCallback onTap;

  const ServiceTypeChip({
    super.key,
    required this.serviceType,
    required this.isSelected,
    required this.onTap,
  });

  IconData _icon() {
    return AppConstants.serviceIcons[serviceType] ?? Icons.cleaning_services;
  }

  String _label() {
    return AppConstants.serviceLabels[serviceType] ?? serviceType;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.divider,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _icon(),
              size: 20,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              _label(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
