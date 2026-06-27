class ServiceReport {
  final String reportId;
  final String serviceRequestId;
  final String findings;
  final String actionsTaken;
  final String completionNotes;
  final DateTime timestamp;

  ServiceReport({
    required this.reportId,
    required this.serviceRequestId,
    required this.findings,
    required this.actionsTaken,
    required this.completionNotes,
    required this.timestamp,
  });
}
