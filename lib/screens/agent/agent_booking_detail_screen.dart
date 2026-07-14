import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';

class AgentBookingDetailScreen extends StatelessWidget {
  final BookingModel booking;

  const AgentBookingDetailScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final serviceName = AppConstants.serviceTypes[booking.serviceType]?['name'] ?? booking.serviceType;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail de la Mission'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusTimeline(booking.status),
            const SizedBox(height: 24),

            _buildSection(
              'Client',
              [
                _buildDetailRow(Icons.person, 'Nom', booking.clientName),
                _buildDetailRow(Icons.location_on, 'Adresse', booking.address),
                _buildDetailRow(Icons.location_city, 'Ville', booking.city),
              ],
            ),

            _buildSection(
              'Service',
              [
                _buildDetailRow(Icons.cleaning_services, 'Type', serviceName),
                _buildDetailRow(Icons.square_foot, 'Surface', '${booking.surface} m2'),
                _buildDetailRow(Icons.attach_money, 'Prix', '${booking.price.toStringAsFixed(0)} DA'),
              ],
            ),

            _buildSection(
              'Planning',
              [
                _buildDetailRow(Icons.calendar_today, 'Date',
                    '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
                _buildDetailRow(Icons.access_time, 'Heure', booking.timeSlot),
              ],
            ),

            const SizedBox(height: 24),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTimeline(BookingStatus status) {
    final steps = [
      ('En attente', BookingStatus.pending),
      ('Acceptee', BookingStatus.accepted),
      ('En cours', BookingStatus.inProgress),
      ('Terminee', BookingStatus.completed),
    ];

    final currentIndex = steps.indexWhere((s) => s.$2 == status);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(steps.length, (index) {
            final step = steps[index];
            final isActive = index <= currentIndex;
            final isCurrent = index == currentIndex;

            return Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? const Color(0xFF2E7D32) : Colors.grey[300],
                  ),
                  child: isCurrent
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Text(
                  step.$1,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? Colors.black : Colors.grey,
                  ),
                ),
                if (index < steps.length - 1) ...[
                  const Spacer(),
                  Container(
                    width: 2,
                    height: 20,
                    color: index < currentIndex
                        ? const Color(0xFF2E7D32)
                        : Colors.grey[300],
                  ),
                  const Spacer(),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey[600])),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    switch (booking.status) {
      case BookingStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _updateStatus(context, BookingStatus.cancelled),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Refuser', style: TextStyle(color: Colors.red)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _updateStatus(context, BookingStatus.accepted),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Accepter'),
              ),
            ),
          ],
        );

      case BookingStatus.accepted:
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => _updateStatus(context, BookingStatus.inProgress),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Demarrer la mission', style: TextStyle(fontSize: 16)),
          ),
        );

      case BookingStatus.inProgress:
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => _updateStatus(context, BookingStatus.completed),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Terminer la mission', style: TextStyle(fontSize: 16)),
          ),
        );

      case BookingStatus.completed:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Mission terminee',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

      default:
        return const SizedBox();
    }
  }

  Future<void> _updateStatus(BuildContext context, BookingStatus newStatus) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer'),
        content: Text('Voulez-vous vraiment ${newStatus == BookingStatus.cancelled ? "refuser" : "modifier le statut"}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<BookingProvider>().updateBookingStatus(booking.id, newStatus);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Statut mis a jour'),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
      }
    }
  }
}
