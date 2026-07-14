import 'package:flutter/material.dart';

enum ServiceType { classique, grandNettoyage, apresTravaux }

extension ServiceTypeExtension on ServiceType {
  String get displayName {
    switch (this) {
      case ServiceType.classique:
        return 'Classique';
      case ServiceType.grandNettoyage:
        return 'Grand Nettoyage';
      case ServiceType.apresTravaux:
        return 'Après Travaux';
    }
  }

  String get description {
    switch (this) {
      case ServiceType.classique:
        return 'Nettoyage régulier de votre espace';
      case ServiceType.grandNettoyage:
        return 'Nettoyage en profondeur complet';
      case ServiceType.apresTravaux:
        return 'Nettoyage après travaux de rénovation';
    }
  }

  double get basePricePerSqm {
    switch (this) {
      case ServiceType.classique:
        return 150.0;
      case ServiceType.grandNettoyage:
        return 250.0;
      case ServiceType.apresTravaux:
        return 350.0;
    }
  }

  IconData get icon {
    switch (this) {
      case ServiceType.classique:
        return Icons.cleaning_services;
      case ServiceType.grandNettoyage:
        return Icons.auto_awesome;
      case ServiceType.apresTravaux:
        return Icons.build;
    }
  }

  String get unit {
    return 'DA/m²';
  }

  String get priceDisplay {
    return '${basePricePerSqm.toInt()} DA/m²';
  }
}

double calculatePrice(ServiceType serviceType, double surface) {
  return serviceType.basePricePerSqm * surface;
}

String formatPrice(double price) {
  return '${price.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      )} DA';
}
