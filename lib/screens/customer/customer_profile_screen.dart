import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/job_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/service_request.dart';
import '../jobs/job_details_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  final String requestId;
  const CustomerProfileScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final job = Provider.of<JobProvider>(context).getJobById(requestId);
    final reports = Provider.of<ReportProvider>(context).getReportsForCustomer(requestId);

    if (job == null) {
      return Scaffold(appBar: AppBar(title: const Text('Customer Profile')), body: const Center(child: Text('Not found')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Customer Profile'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 14),
                      Text(job.customerName,
                          style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Info Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _infoCard(Icons.phone, 'Contact', job.customerContact),
                    const SizedBox(height: 12),
                    _infoCard(Icons.location_on, 'Service Location', job.customerAddress),
                    const SizedBox(height: 24),

                    // Service Request History for this customer
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Service Request History',
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),

                    // Show the current request as history
                    _requestHistoryCard(context, job),

                    const SizedBox(height: 20),

                    // Service Reports
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Service Reports (${reports.length})',
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
                    reports.isEmpty
                        ? Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                            child: Center(child: Text('No reports submitted yet.', style: GoogleFonts.inter(color: Colors.grey))),
                          )
                        : Column(
                            children: reports
                                .map((r) => Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                          color: Colors.white, borderRadius: BorderRadius.circular(12),
                                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)]),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(r.reportId, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 6),
                                          Text('Findings: ${r.findings}',
                                              style: GoogleFonts.inter(color: Colors.grey[700], fontSize: 13)),
                                          const SizedBox(height: 4),
                                          Text(DateFormat('MMM d, yyyy HH:mm').format(r.timestamp),
                                              style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),

                    const SizedBox(height: 24),

                    // Call Button
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      icon: const Icon(Icons.call),
                      label: const Text('Call Customer', style: TextStyle(fontSize: 16)),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Calling ${job.customerName}...')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
            child: Icon(icon, color: Colors.black87),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
                const SizedBox(height: 4),
                Text(content, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _requestHistoryCard(BuildContext context, ServiceRequest job) {
    Color statusColor = job.status == 'Completed' ? Colors.green : Colors.orange;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailsScreen(requestId: job.id))),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(job.id, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              Text(job.serviceType, style: GoogleFonts.inter(color: Colors.grey[700], fontSize: 13)),
            ]),
            Row(children: [
              Icon(job.status == 'Completed' ? Icons.check_circle : Icons.pending, color: statusColor),
              const SizedBox(width: 6),
              Text(job.status, style: GoogleFonts.inter(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ],
        ),
      ),
    );
  }
}
