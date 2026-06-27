import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/job_provider.dart';

class UpdateJobStatusScreen extends StatefulWidget {
  final String requestId;
  const UpdateJobStatusScreen({super.key, required this.requestId});

  @override
  State<UpdateJobStatusScreen> createState() => _UpdateJobStatusScreenState();
}

class _UpdateJobStatusScreenState extends State<UpdateJobStatusScreen> {
  String? _selectedStatus;
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _statuses = ['Pending', 'Accepted', 'In Progress', 'Completed'];

  @override
  void initState() {
    super.initState();
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final job = jobProvider.getJobById(widget.requestId);
    _selectedStatus = job?.status ?? 'Pending';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _handleUpdate() {
    if (_formKey.currentState!.validate()) {
      Provider.of<JobProvider>(context, listen: false)
          .updateJobStatus(widget.requestId, _selectedStatus!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Job status updated to "$_selectedStatus"')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Update Job Status'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Status', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(),
                  items: _statuses
                      .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedStatus = v),
                  validator: (v) => v == null ? 'Please select a status' : null,
                ),
                const SizedBox(height: 24),
                const Text('Add Notes', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notesController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Add any relevant notes about this status update...',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'Please add a note for this update' : null,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _handleUpdate,
                  child: const Text('Update Status', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
