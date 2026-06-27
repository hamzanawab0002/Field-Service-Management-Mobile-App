import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/job_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);

    // Build dynamic notifications from job data
    final notifications = <Map<String, dynamic>>[];

    for (final job in jobProvider.pendingJobs) {
      notifications.add({
        'icon': Icons.assignment,
        'title': 'New Job Assigned',
        'description': '${job.id} — ${job.serviceType} for ${job.customerName}',
        'color': Colors.blue,
        'time': 'Just now',
      });
    }

    for (final job in jobProvider.assignedJobs) {
      notifications.add({
        'icon': Icons.update,
        'title': 'Job Status Update',
        'description': '${job.id} is now "${job.status}"',
        'color': Colors.indigo,
        'time': 'Recently',
      });
    }

    for (final job in jobProvider.completedJobs) {
      notifications.add({
        'icon': Icons.check_circle,
        'title': 'Job Completed',
        'description': '${job.id} — ${job.serviceType} has been marked completed.',
        'color': Colors.green,
        'time': 'Earlier today',
      });
    }

    // Static reminders
    notifications.add({
      'icon': Icons.notifications_active,
      'title': 'Reminder',
      'description': 'Review your schedule and pending service requests.',
      'color': Colors.orange,
      'time': '1h ago',
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('Notifications')),
      body: SafeArea(
        child: notifications.isEmpty
            ? Center(child: Text('No notifications.', style: GoogleFonts.inter(color: Colors.grey)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                separatorBuilder: (context, i) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final n = notifications[i];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (n['color'] as Color).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(n['icon'] as IconData, color: n['color'] as Color),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(n['title'] as String, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text(n['time'] as String, style: GoogleFonts.inter(color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(n['description'] as String, style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
