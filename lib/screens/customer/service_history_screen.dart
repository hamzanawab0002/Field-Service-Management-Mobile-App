import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/job_provider.dart';
import '../../providers/report_provider.dart';
import '../jobs/job_details_screen.dart';

class ServiceHistoryScreen extends StatefulWidget {
  const ServiceHistoryScreen({super.key});

  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  String _filterStatus = 'All';
  final _statusFilters = ['All', 'Completed', 'Pending', 'Accepted', 'In Progress'];

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final reportProvider = Provider.of<ReportProvider>(context);

    final filtered = jobProvider.requests
        .where((j) => _filterStatus == 'All' || j.status == _filterStatus)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('Service History')),
      body: Column(
        children: [
          // Summary strip
          Container(
            color: Theme.of(context).primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statPill('Total', jobProvider.requests.length.toString()),
                _statPill('Completed', jobProvider.completedJobs.length.toString()),
                _statPill('Reports Filed', reportProvider.reports.length.toString()),
              ],
            ),
          ),

          // Status filter chips
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _statusFilters.length,
              separatorBuilder: (context, i) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final s = _statusFilters[i];
                final selected = _filterStatus == s;
                return FilterChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (_) => setState(() => _filterStatus = s),
                  selectedColor: Theme.of(context).primaryColor,
                  labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w500),
                  backgroundColor: Colors.white,
                  checkmarkColor: Colors.white,
                );
              },
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No records found.', style: GoogleFonts.inter(color: Colors.grey)))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    separatorBuilder: (context, i) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final job = filtered[i];
                      final statusColor = job.status == 'Completed'
                          ? Colors.green
                          : job.status == 'In Progress'
                              ? Colors.indigo
                              : Colors.orange;

                      return GestureDetector(
                        onTap: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => JobDetailsScreen(requestId: job.id))),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(job.id, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15)),
                                  const SizedBox(height: 4),
                                  Text(job.customerName, style: GoogleFonts.inter(color: Colors.grey[700], fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text(DateFormat('MMM d, yyyy').format(job.serviceDate),
                                      style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(
                                    job.status == 'Completed' ? Icons.check_circle : Icons.pending,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(job.status,
                                      style: GoogleFonts.inter(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statPill(String label, String value) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
