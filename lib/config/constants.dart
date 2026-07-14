import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'MénageDz';
  static const String appVersion = '1.0.0';
  static const String defaultCity = 'Alger';
  static const String defaultDistrict = '';

  // Service Types
  static const String serviceClassique = 'classique';
  static const String serviceGrandNettoyage = 'grand_nettoyage';
  static const String serviceApresTravaux = 'apres_travaux';

  // Status Labels
  static const Map<String, String> statusLabels = {
    'pending': 'En attente',
    'accepted': 'Acceptée',
    'in_progress': 'En cours',
    'completed': 'Terminée',
    'cancelled': 'Annulée',
  };

  // Status Colors
  static const Map<String, Color> statusColors = {
    'pending': Color(0xFFFFB300),       // Amber
    'accepted': Color(0xFF42A5F5),      // Blue
    'in_progress': Color(0xFF66BB6A),   // Green
    'completed': Color(0xFF2E7D32),     // Dark Green
    'cancelled': Color(0xFFEF5350),     // Red
  };

  // Payment Methods
  static const String paymentCash = 'cash';
  static const String paymentCib = 'cib';
  static const String paymentEdahabia = 'edahabia';

  static const Map<String, String> paymentMethods = {
    'cash': 'Espèces',
    'cib': 'CIB',
    'edahabia': 'Edahabia',
  };

  // Service Icons
  static const Map<String, IconData> serviceIcons = {
    serviceClassique: Icons.cleaning_services,
    serviceGrandNettoyage: Icons.auto_awesome,
    serviceApresTravaux: Icons.build,
  };

  // Base Prices (DA per m²)
  static const Map<String, double> basePrices = {
    serviceClassique: 150.0,
    serviceGrandNettoyage: 250.0,
    serviceApresTravaux: 350.0,
  };

  // Service Labels
  static const Map<String, String> serviceLabels = {
    serviceClassique: 'Classique',
    serviceGrandNettoyage: 'Grand Nettoyage',
    serviceApresTravaux: 'Après Travaux',
  };

  // Algerian Wilayas
  static const List<Map<String, String>> wilayas = [
    {'code': '01', 'name': 'Adrar'},
    {'code': '02', 'name': 'Chlef'},
    {'code': '03', 'name': 'Laghouat'},
    {'code': '04', 'name': 'Oum El Bouaghi'},
    {'code': '05', 'name': 'Batna'},
    {'code': '06', 'name': 'Béjaïa'},
    {'code': '07', 'name': 'Biskra'},
    {'code': '08', 'name': 'Béchar'},
    {'code': '09', 'name': 'Blida'},
    {'code': '10', 'name': 'Bouira'},
    {'code': '11', 'name': 'Tamanrasset'},
    {'code': '12', 'name': 'Tébessa'},
    {'code': '13', 'name': 'Tlemcen'},
    {'code': '14', 'name': 'Tiaret'},
    {'code': '15', 'name': 'Tizi Ouzou'},
    {'code': '16', 'name': 'Alger'},
    {'code': '17', 'name': 'Djelfa'},
    {'code': '18', 'name': 'Jijel'},
    {'code': '19', 'name': 'Sétif'},
    {'code': '20', 'name': 'Saïda'},
    {'code': '21', 'name': 'Skikda'},
    {'code': '22', 'name': 'Sidi Bel Abbès'},
    {'code': '23', 'name': 'Annaba'},
    {'code': '24', 'name': 'Guelma'},
    {'code': '25', 'name': 'Constantine'},
    {'code': '26', 'name': 'Médéa'},
    {'code': '27', 'name': 'Mostaganem'},
    {'code': '28', 'name': 'M\'Sila'},
    {'code': '29', 'name': 'Mascara'},
    {'code': '30', 'name': 'Ouargla'},
    {'code': '31', 'name': 'Oran'},
    {'code': '32', 'name': 'El Bayadh'},
    {'code': '33', 'name': 'Illizi'},
    {'code': '34', 'name': 'Bordj Bou Arréridj'},
    {'code': '35', 'name': 'Boumerdès'},
    {'code': '36', 'name': 'El Tarf'},
    {'code': '37', 'name': 'Tindouf'},
    {'code': '38', 'name': 'Tissemsilt'},
    {'code': '39', 'name': 'El Oued'},
    {'code': '40', 'name': 'Khenchela'},
    {'code': '41', 'name': 'Souk Ahras'},
    {'code': '42', 'name': 'Tipaza'},
    {'code': '43', 'name': 'Mila'},
    {'code': '44', 'name': 'Aïn Defla'},
    {'code': '45', 'name': 'Naâma'},
    {'code': '46', 'name': 'Aïn Témouchent'},
    {'code': '47', 'name': 'Ghardaïa'},
    {'code': '48', 'name': 'Relizane'},
    {'code': '49', 'name': 'El M\'Ghair'},
    {'code': '50', 'name': 'El Meniaa'},
    {'code': '51', 'name': 'Ouled Djellal'},
    {'code': '52', 'name': 'Bordj Badji Mokhtar'},
    {'code': '53', 'name': 'Béni Abbès'},
    {'code': '54', 'name': 'Timimoun'},
    {'code': '55', 'name': 'Touggourt'},
    {'code': '56', 'name': 'Djanet'},
    {'code': '57', 'name': 'In Salah'},
    {'code': '58', 'name': 'In Guezzam'},
  ];

  // Duration Options
  static const List<Map<String, dynamic>> durationOptions = [
    {'hours': 2, 'label': '2 heures'},
    {'hours': 3, 'label': '3 heures'},
    {'hours': 4, 'label': '4 heures'},
    {'hours': 5, 'label': '5 heures'},
    {'hours': 6, 'label': '6 heures'},
    {'hours': 8, 'label': '8 heures'},
  ];

  // Time Slots
  static const List<String> timeSlots = [
    '08:00 - 10:00',
    '10:00 - 12:00',
    '12:00 - 14:00',
    '14:00 - 16:00',
    '16:00 - 18:00',
    '18:00 - 20:00',
  ];

  // Service Types with details
  static const Map<String, Map<String, dynamic>> serviceTypes = {
    'classique': {
      'name': 'Classique',
      'description': 'Nettoyage regular',
      'icon': Icons.cleaning_services,
      'pricePerSqm': 150,
    },
    'grand_nettoyage': {
      'name': 'Grand Nettoyage',
      'description': 'Nettoyage en profondeur',
      'icon': Icons.auto_awesome,
      'pricePerSqm': 250,
    },
    'apres_travaux': {
      'name': 'Apres Travaux',
      'description': 'Nettoyage post-renovation',
      'icon': Icons.build,
      'pricePerSqm': 350,
    },
  };

  // Rating Range
  static const double minRating = 1.0;
  static const double maxRating = 5.0;
}
