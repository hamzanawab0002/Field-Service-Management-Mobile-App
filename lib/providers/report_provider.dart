import 'package:flutter/material.dart';
import '../models/service_report.dart';

class ReportProvider with ChangeNotifier {
  final List<ServiceReport> _reports = [];

  List<ServiceReport> get reports => _reports;

  void addReport(ServiceReport report) {
    _reports.add(report);
    notifyListeners();
  }

  List<ServiceReport> getReportsForCustomer(String serviceRequestId) {
    // In a real app, you might map this through the job, but for now we filter by requestId
    return _reports.where((r) => r.serviceRequestId == serviceRequestId).toList();
  }
}
