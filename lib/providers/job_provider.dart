import 'package:flutter/material.dart';
import '../models/service_request.dart';

class JobProvider with ChangeNotifier {
  final List<ServiceRequest> _requests = [
    ServiceRequest(
      id: 'REQ-124',
      customerName: 'John Doe',
      serviceType: 'AC Repair',
      issueDescription: 'The AC unit is not cooling the room properly. It is making a weird noise when turned on. Needs inspection and repair.',
      status: 'Pending',
      assignedTechnician: 'Tech 1',
      serviceDate: DateTime.now().subtract(const Duration(days: 1)),
      customerContact: '+1 123 456 7890',
      customerAddress: '123 Main St, Springfield, IL',
    ),
    ServiceRequest(
      id: 'REQ-125',
      customerName: 'Jane Smith',
      serviceType: 'Plumbing',
      issueDescription: 'Leaky faucet in the kitchen sink.',
      status: 'Pending',
      assignedTechnician: 'Tech 1',
      serviceDate: DateTime.now(),
      customerContact: '+1 987 654 3210',
      customerAddress: '456 Elm St, Springfield, IL',
    ),
    ServiceRequest(
      id: 'REQ-126',
      customerName: 'Bob Builder',
      serviceType: 'Electrical',
      issueDescription: 'Power outlet not working in the living room.',
      status: 'Completed',
      assignedTechnician: 'Tech 1',
      serviceDate: DateTime.now().subtract(const Duration(days: 2)),
      customerContact: '+1 555 123 4567',
      customerAddress: '789 Oak Ave, Springfield, IL',
    ),
  ];

  List<ServiceRequest> get requests => _requests;

  List<ServiceRequest> get pendingJobs => _requests.where((r) => r.status == 'Pending').toList();
  List<ServiceRequest> get assignedJobs => _requests.where((r) => r.status == 'Accepted' || r.status == 'In Progress').toList();
  List<ServiceRequest> get completedJobs => _requests.where((r) => r.status == 'Completed').toList();

  void updateJobStatus(String id, String newStatus) {
    final index = _requests.indexWhere((r) => r.id == id);
    if (index != -1) {
      _requests[index].status = newStatus;
      notifyListeners();
    }
  }

  ServiceRequest? getJobById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }
}
