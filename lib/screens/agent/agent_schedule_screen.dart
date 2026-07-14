import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/loading_widget.dart';
import '../agent/agent_booking_detail_screen.dart';

class AgentScheduleScreen extends StatefulWidget {
  const AgentScheduleScreen({super.key});

  @override
  State<AgentScheduleScreen> createState() => _AgentScheduleScreenState();
}

class _AgentScheduleScreenState extends State<AgentScheduleScreen> {
  DateTime _currentWeekStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _currentWeekStart = _getWeekStart(DateTime.now());
  }

  DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  void _previousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = List.generate(7, (index) {
      return _currentWeekStart.add(Duration(days: index));
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Planning'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _previousWeek,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  '${_currentWeekStart.day}/${_currentWeekStart.month} - ${weekDays.last.day}/${weekDays.last.month}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _nextWeek,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<BookingProvider>(
              builder: (context, bookingProvider, _) {
                if (bookingProvider.isLoading) {
                  return const LoadingWidget();
                }

                final acceptedBookings = bookingProvider.bookings
                    .where((b) => b.status == BookingStatus.accepted ||
                        b.status == BookingStatus.inProgress)
                    .toList();

                return Row(
                  children: weekDays.map((day) {
                    final dayBookings = acceptedBookings.where((b) =>
                        b.date.year == day.year &&
                        b.date.month == day.month &&
                        b.date.day == day.day).toList();

                    final isToday = day.year == DateTime.now().year &&
                        day.month == DateTime.now().month &&
                        day.day == DateTime.now().day;

                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFF2E7D32).withValues(alpha: 0.05)
                              : null,
                          border: Border(
                            right: BorderSide(color: Colors.grey[300]!),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              color: isToday
                                  ? const Color(0xFF2E7D32)
                                  : Colors.grey[100],
                              child: Column(
                                children: [
                                  Text(
                                    _getDayName(day.weekday),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isToday ? Colors.white : Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isToday ? Colors.white : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: dayBookings.isEmpty
                                  ? Center(
                                      child: Container(
                                        width: double.infinity,
                                        height: double.infinity,
                                        margin: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                            style: BorderStyle.solid,
                                          ),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(4),
                                      itemCount: dayBookings.length,
                                      itemBuilder: (context, index) {
                                        final booking = dayBookings[index];
                                        return GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => AgentBookingDetailScreen(
                                                  booking: booking,
                                                ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.only(bottom: 4),
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: _getServiceColor(booking.serviceType),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              booking.timeSlot.split(' ')[0],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[weekday - 1];
  }

  Color _getServiceColor(BookingServiceType serviceType) {
    switch (serviceType) {
      case BookingServiceType.classique:
        return const Color(0xFF2E7D32);
      case BookingServiceType.grandNettoyage:
        return const Color(0xFF1565C0);
      case BookingServiceType.apresTravaux:
        return const Color(0xFFFF8F00);
      default:
        return Colors.grey;
    }
  }
}
