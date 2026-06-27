import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/job_provider.dart';
import '../../models/service_request.dart';
import 'job_details_screen.dart';

class JobsListScreen extends StatefulWidget {
  const JobsListScreen({super.key});

  @override
  State<JobsListScreen> createState() => _JobsListScreenState();
}

class _JobsListScreenState extends State<JobsListScreen> {
  String _searchQuery = '';
  String _filterStatus = 'All';
  final _statuses = ['All', 'Pending', 'Accepted', 'In Progress', 'Completed'];

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final allJobs = jobProvider.requests;

    final filtered = allJobs.where((j) {
      final matchSearch = j.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          j.customerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          j.serviceType.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchStatus = _filterStatus == 'All' || j.status == _filterStatus;
      return matchSearch && matchStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('Jobs')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search by ID, customer or service type...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          // Status filter chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _statuses.length,
              separatorBuilder: (context, i) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final s = _statuses[i];
                final selected = _filterStatus == s;
                return FilterChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (_) => setState(() => _filterStatus = s),
                  selectedColor: Theme.of(context).primaryColor,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  backgroundColor: Colors.white,
                  checkmarkColor: Colors.white,
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Jobs list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text('No jobs found.', style: GoogleFonts.inter(color: Colors.grey)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    separatorBuilder: (context, i) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _buildJobCard(context, filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, ServiceRequest job) {
    final statusColor = _statusColor(job.status);
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => JobDetailsScreen(requestId: job.id))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(job.id, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
                _buildStatusBadge(job.status, statusColor),
              ],
            ),
            const SizedBox(height: 12),
            _infoRow('Customer Name', job.customerName),
            const SizedBox(height: 6),
            _infoRow('Service Type', job.serviceType),
            const SizedBox(height: 6),
            _infoRow('Date', _formatDate(job.serviceDate)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: GoogleFonts.inter(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 120, child: Text('$label:', style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 13))),
        Expanded(child: Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13))),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed': return Colors.green;
      case 'Accepted': return Colors.blue;
      case 'In Progress': return Colors.indigo;
      default: return Colors.orange;
    }
  }

  String _formatDate(DateTime d) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}
