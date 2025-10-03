// // // // //Here the list api and details api and Approve/Reject api is working, QR Code working and data fetching properly----------------------------------
class PreApprovedEntry {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String purpose;
  final String status;
  final String fromDate;
  final String toDate;
  final dynamic noOfPerson;
  final String vehicleNo;
  final String personToVisitName;
  final String visitType;
  final String? city;
  final String? country;
  final String? state;

  PreApprovedEntry({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.purpose,
    required this.status,
    required this.fromDate,
    required this.toDate,
    required this.noOfPerson,
    required this.vehicleNo,
    required this.personToVisitName,
    required this.visitType,
    this.city,
    this.country,
    this.state,
  });

  factory PreApprovedEntry.fromJson(Map<String, dynamic> json) {
    return PreApprovedEntry(
      id: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorName: _parseString(json['visitor_name'] ?? json['visitor_id']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      purpose: _parseString(json['nature_of_work']),
      status: _parseString(json['status']),
      fromDate: _parseString(json['from_date']),
      toDate: _parseString(json['to_date']),
      noOfPerson: json['no_of_person'] ?? 0,
      vehicleNo: _parseString(json['vehicle_no']),
      personToVisitName: _parseString(json['person_to_visit_name']),
      visitType: _parseString(json['visit_type']),
      city: _parseString(json['city']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
    );
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}























