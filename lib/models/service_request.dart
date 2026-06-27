class ServiceRequest {
  final String id;
  final String customerName;
  final String serviceType;
  final String issueDescription;
  String status; // e.g., 'Pending', 'Accepted', 'In Progress', 'Completed'
  final String assignedTechnician;
  final DateTime serviceDate;
  final String customerContact;
  final String customerAddress;

  ServiceRequest({
    required this.id,
    required this.customerName,
    required this.serviceType,
    required this.issueDescription,
    required this.status,
    required this.assignedTechnician,
    required this.serviceDate,
    required this.customerContact,
    required this.customerAddress,
  });
}
