import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/job_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/service_report.dart';

class ServiceReportScreen extends StatefulWidget {
  final String requestId;
  const ServiceReportScreen({super.key, required this.requestId});

  @override
  State<ServiceReportScreen> createState() => _ServiceReportScreenState();
}

class _ServiceReportScreenState extends State<ServiceReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _findingsController = TextEditingController();
  final _actionsController = TextEditingController();
  final _remarksController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _findingsController.dispose();
    _actionsController.dispose();
    _remarksController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 800));

      final reportId =
          'REP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      final report = ServiceReport(
        reportId: reportId,
        serviceRequestId: widget.requestId,
        findings: _findingsController.text.trim(),
        actionsTaken: _actionsController.text.trim(),
        completionNotes: _remarksController.text.trim(),
        timestamp: DateTime.now(),
      );

      if (mounted) {
        Provider.of<ReportProvider>(context, listen: false).addReport(report);
        Provider.of<JobProvider>(context, listen: false)
            .updateJobStatus(widget.requestId, 'Completed');

        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service report submitted. Job marked as Completed!')),
        );
        // Pop back to job details (or all the way home)
        Navigator.pop(context);
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportId =
        'REP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final timestamp = DateFormat('MMM d, yyyy — HH:mm').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Service Report'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Meta info
                _readOnlyField('Report ID', reportId),
                const SizedBox(height: 12),
                _readOnlyField('Service Request Reference', widget.requestId),
                const SizedBox(height: 12),
                _readOnlyField('Timestamp', timestamp),
                const SizedBox(height: 20),

                const Text('Issue Findings', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _findingsController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Describe what you found on site...'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Findings are required' : null,
                ),
                const SizedBox(height: 16),

                const Text('Actions Taken', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _actionsController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Describe actions performed to resolve the issue...'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Actions taken are required' : null,
                ),
                const SizedBox(height: 16),

                const Text('Completion Remarks', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _remarksController,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'Any additional completion remarks...'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Completion remarks are required' : null,
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Technician Signature',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      const Text('Enter your password to confirm and sign this report.',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Enter password',
                          prefixIcon: Icon(Icons.lock_outline),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password is required to sign';
                          if (v.length < 6) return 'Password must be at least 6 characters';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit Report', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _readOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(value, style: const TextStyle(color: Colors.black87)),
        ),
      ],
    );
  }
}
