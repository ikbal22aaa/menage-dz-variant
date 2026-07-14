enum BookingServiceType { classique, grandNettoyage, apresTravaux }

enum BookingStatus { pending, accepted, inProgress, completed, cancelled }

class BookingModel {
  final String id;
  final String clientId;
  final String clientName;
  final String teamId;
  final String teamName;
  final BookingServiceType serviceType;
  final double surface;
  final int customDuration;
  final DateTime date;
  final String timeSlot;
  final String address;
  final String city;
  final double lat;
  final double lng;
  final BookingStatus status;
  final double price;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    this.teamId = '',
    this.teamName = '',
    required this.serviceType,
    required this.surface,
    this.customDuration = 0,
    required this.date,
    required this.timeSlot,
    required this.address,
    this.city = '',
    this.lat = 0.0,
    this.lng = 0.0,
    this.status = BookingStatus.pending,
    this.price = 0.0,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'pending',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'clientName': clientName,
      'teamId': teamId,
      'teamName': teamName,
      'serviceType': serviceType.name,
      'surface': surface,
      'customDuration': customDuration,
      'date': date.toIso8601String(),
      'timeSlot': timeSlot,
      'address': address,
      'city': city,
      'lat': lat,
      'lng': lng,
      'status': status.name,
      'price': price,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] ?? '',
      clientId: map['clientId'] ?? '',
      clientName: map['clientName'] ?? '',
      teamId: map['teamId'] ?? '',
      teamName: map['teamName'] ?? '',
      serviceType: BookingServiceType.values.firstWhere(
        (e) => e.name == map['serviceType'],
        orElse: () => BookingServiceType.classique,
      ),
      surface: (map['surface'] ?? 0.0).toDouble(),
      customDuration: map['customDuration'] ?? 0,
      date: map['date'] != null
          ? DateTime.parse(map['date'])
          : DateTime.now(),
      timeSlot: map['timeSlot'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.pending,
      ),
      price: (map['price'] ?? 0.0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  BookingModel copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? teamId,
    String? teamName,
    BookingServiceType? serviceType,
    double? surface,
    int? customDuration,
    DateTime? date,
    String? timeSlot,
    String? address,
    String? city,
    double? lat,
    double? lng,
    BookingStatus? status,
    double? price,
    String? paymentMethod,
    String? paymentStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      serviceType: serviceType ?? this.serviceType,
      surface: surface ?? this.surface,
      customDuration: customDuration ?? this.customDuration,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      address: address ?? this.address,
      city: city ?? this.city,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      status: status ?? this.status,
      price: price ?? this.price,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get statusLabel {
    switch (status) {
      case BookingStatus.pending:
        return 'En attente';
      case BookingStatus.accepted:
        return 'Acceptée';
      case BookingStatus.inProgress:
        return 'En cours';
      case BookingStatus.completed:
        return 'Terminée';
      case BookingStatus.cancelled:
        return 'Annulée';
    }
  }

  String get serviceTypeLabel {
    switch (serviceType) {
      case BookingServiceType.classique:
        return 'Classique';
      case BookingServiceType.grandNettoyage:
        return 'Grand Nettoyage';
      case BookingServiceType.apresTravaux:
        return 'Après Travaux';
    }
  }

  bool get isPending => status == BookingStatus.pending;
  bool get isAccepted => status == BookingStatus.accepted;
  bool get isInProgress => status == BookingStatus.inProgress;
  bool get isCompleted => status == BookingStatus.completed;
  bool get isCancelled => status == BookingStatus.cancelled;

  @override
  String toString() {
    return 'BookingModel(id: $id, clientName: $clientName, serviceType: ${serviceType.name}, status: ${status.name})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookingModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
