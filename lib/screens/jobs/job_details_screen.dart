import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/job_provider.dart';
import '../customer/customer_profile_screen.dart';
import 'update_job_status_screen.dart';
import 'service_report_screen.dart';

class JobDetailsScreen extends StatelessWidget {
  final String requestId;
  const JobDetailsScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final job = jobProvider.getJobById(requestId);

    if (job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: const Center(child: Text('Job not found.')),
      );
    }

    final statusColor = _statusColor(job.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(job.id),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(job.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Customer Information
              _sectionCard(
                title: 'Customer Information',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => CustomerProfileScreen(requestId: requestId))),
                      child: Text(
                        job.customerName,
                        style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4A90E2),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _iconRow(Icons.phone, job.customerContact),
                    const SizedBox(height: 6),
                    _iconRow(Icons.location_on, job.customerAddress),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Service Details
              _sectionCard(
                title: 'Service Details',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _labelValue('Service Type', job.serviceType),
                    const SizedBox(height: 8),
                    _labelValue('Service Date', _formatDate(job.serviceDate)),
                    const SizedBox(height: 8),
                    _labelValue('Assigned Technician', job.assignedTechnician),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Service Location Map Placeholder
              _sectionCard(
                title: 'Service Location',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.customerAddress, style: GoogleFonts.inter(color: Colors.grey[700])),
                    const SizedBox(height: 12),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.location_on, size: 40, color: Colors.redAccent),
                            SizedBox(height: 8),
                            Text('Map Placeholder'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Issue Description
              _sectionCard(
                title: 'Issue Description',
                content: Text(
                  job.issueDescription,
                  style: GoogleFonts.inter(color: Colors.grey[700], height: 1.6, fontSize: 14),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              if (job.status == 'Pending') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        icon: const Icon(Icons.check),
                        label: const Text('Accept Job'),
                        onPressed: () {
                          jobProvider.updateJobStatus(requestId, 'Accepted');
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job Accepted!')));
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        icon: const Icon(Icons.close),
                        label: const Text('Reject Job'),
                        onPressed: () {
                          jobProvider.updateJobStatus(requestId, 'Rejected');
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job Rejected.')));
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],

              if (job.status == 'Accepted') ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Work'),
                  onPressed: () {
                    jobProvider.updateJobStatus(requestId, 'In Progress');
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Work started!')));
                  },
                ),
              ],

              if (job.status == 'In Progress') ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  icon: const Icon(Icons.update),
                  label: const Text('Update Status'),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => UpdateJobStatusScreen(requestId: requestId))),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Mark as Completed'),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ServiceReportScreen(requestId: requestId))),
                ),
              ],

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget content}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _iconRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: GoogleFonts.inter(color: Colors.grey[700], fontSize: 14))),
      ],
    );
  }

  Widget _labelValue(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 140, child: Text('$label:', style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 13))),
        Expanded(child: Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13))),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed': return Colors.green;
      case 'Accepted': return Colors.blue;
      case 'In Progress': return Colors.indigo;
      case 'Rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _formatDate(DateTime d) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}
