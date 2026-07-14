import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../models/team_model.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/price_summary.dart';
import '../../widgets/custom_button.dart';

class ClientBookScreen extends StatefulWidget {
  final TeamModel team;

  const ClientBookScreen({super.key, required this.team});

  @override
  State<ClientBookScreen> createState() => _ClientBookScreenState();
}

class _ClientBookScreenState extends State<ClientBookScreen> {
  BookingServiceType _selectedServiceType = BookingServiceType.classique;
  final _surfaceController = TextEditingController();
  DateTime? _selectedDate;
  String _selectedTimeSlot = 'Matin (8h-12h)';
  final _addressController = TextEditingController();
  double _calculatedPrice = 0;

  @override
  void initState() {
    super.initState();
    _surfaceController.addListener(_calculatePrice);
  }

  @override
  void dispose() {
    _surfaceController.removeListener(_calculatePrice);
    _surfaceController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _calculatePrice() {
    final surface = double.tryParse(_surfaceController.text) ?? 0;
    String key;
    switch (_selectedServiceType) {
      case BookingServiceType.classique:
        key = AppConstants.serviceClassique;
        break;
      case BookingServiceType.grandNettoyage:
        key = AppConstants.serviceGrandNettoyage;
        break;
      case BookingServiceType.apresTravaux:
        key = AppConstants.serviceApresTravaux;
        break;
    }
    final pricePerSqm = AppConstants.basePrices[key] ?? 150.0;
    setState(() {
      _calculatedPrice = surface * pricePerSqm;
    });
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _createBooking() async {
    if (_surfaceController.text.isEmpty || _selectedDate == null || _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final bookingProvider = context.read<BookingProvider>();

    final booking = BookingModel(
      id: '',
      clientId: '',
      clientName: '',
      teamId: widget.team.id,
      teamName: widget.team.name,
      serviceType: _selectedServiceType,
      surface: double.tryParse(_surfaceController.text) ?? 0,
      customDuration: 0,
      date: _selectedDate!,
      timeSlot: _selectedTimeSlot,
      address: _addressController.text,
      city: widget.team.city,
      lat: 0,
      lng: 0,
      status: BookingStatus.pending,
      price: _calculatedPrice,
      paymentMethod: 'cash',
      paymentStatus: 'pending',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await bookingProvider.createBooking(booking);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation creee avec succes!'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
      Navigator.pop(context);
    }
  }

  Widget _buildServiceCard(String name, IconData icon, BookingServiceType type) {
    final isSelected = _selectedServiceType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedServiceType = type);
          _calculatePrice();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? const Color(0xFF2E7D32) : Colors.grey[300]!,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? const Color(0xFF2E7D32).withValues(alpha: 0.1) : null,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: isSelected ? const Color(0xFF2E7D32) : Colors.grey,
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFF2E7D32) : null,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Reservation'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Type de service',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildServiceCard('Classique', Icons.cleaning_services, BookingServiceType.classique),
                const SizedBox(width: 8),
                _buildServiceCard('Grand Nettoyage', Icons.auto_awesome, BookingServiceType.grandNettoyage),
                const SizedBox(width: 8),
                _buildServiceCard('Apres Travaux', Icons.construction, BookingServiceType.apresTravaux),
              ],
            ),

            const SizedBox(height: 24),
            const Text(
              'Surface (m2)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _surfaceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Ex: 80',
                suffixText: 'm2',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              'Date',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _selectDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate != null
                          ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                          : 'Selectionner une date',
                      style: TextStyle(
                        color: _selectedDate != null ? Colors.black : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              'Creneau horaire',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Matin (8h-12h)',
                'Apres-midi (12h-17h)',
                'Soiree (17h-20h)',
              ].map((slot) {
                final isSelected = _selectedTimeSlot == slot;
                return ChoiceChip(
                  label: Text(slot),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedTimeSlot = slot),
                  selectedColor: const Color(0xFF2E7D32),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            const Text(
              'Adresse',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                hintText: 'Adresse complete',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 24),
            PriceSummary(
              serviceType: _selectedServiceType,
              surface: double.tryParse(_surfaceController.text) ?? 0,
              price: _calculatedPrice,
            ),

            const SizedBox(height: 24),
            Consumer<BookingProvider>(
              builder: (context, bookingProvider, _) {
                return PrimaryButton(
                  label: 'Confirmer la Reservation',
                  onPressed: bookingProvider.isLoading ? null : _createBooking,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
