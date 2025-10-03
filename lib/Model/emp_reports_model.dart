class VisitorReport {
  final List<ReportVisitorEntry> visitorEntries;
  final List<ReportPreapprovedEntry> preapprovedEntries;

  VisitorReport({
    required this.visitorEntries,
    required this.preapprovedEntries,
  });

  factory VisitorReport.fromJson(Map<String, dynamic> json) {
    return VisitorReport(
      visitorEntries: List<ReportVisitorEntry>.from(
        (json['visitor_entries'] as List? ?? []).map((x) => ReportVisitorEntry.fromJson(x)),
      ),
      preapprovedEntries: List<ReportPreapprovedEntry>.from(
        (json['preapproved_entries'] as List? ?? []).map((x) => ReportPreapprovedEntry.fromJson(x)),
      ),
    );
  }
}

class ReportVisitorEntry {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String visitorPassNo;
  final String intime;
  final String outtime;
  final String personToVisit;
  final String roomName;
  final String status;
  final int noOfPerson;
  final String vehicleNo;
  final String street1;
  final String street2;
  final String country;
  final String state;
  final String city;
  final String idType;
  final String aadhaarcard;
  final String pancard;
  final String voterId;
  final String other;
  final String natureOfWork;
  final String otpEntered;
  final String photo;

  ReportVisitorEntry({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.visitorPassNo,
    required this.intime,
    required this.outtime,
    required this.personToVisit,
    required this.roomName,
    required this.status,
    required this.noOfPerson,
    required this.vehicleNo,
    required this.street1,
    required this.street2,
    required this.country,
    required this.state,
    required this.city,
    required this.idType,
    required this.aadhaarcard,
    required this.pancard,
    required this.voterId,
    required this.other,
    required this.natureOfWork,
    required this.otpEntered,
    required this.photo,
  });

  factory ReportVisitorEntry.fromJson(Map<String, dynamic> json) {
    return ReportVisitorEntry(
      id: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorName: _parseString(json['visitor_name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      visitorPassNo: _parseString(json['visitor_pass_no']),
      intime: _parseString(json['intime']),
      outtime: _parseString(json['outtime']),
      personToVisit: _parseString(json['person_to_visit']),
      roomName: _parseString(json['room_name']),
      status: _parseString(json['status']),
      noOfPerson: _parseInt(json['no_of_person']),
      vehicleNo: _parseString(json['vehicle_no']),
      street1: _parseString(json['street1']),
      street2: _parseString(json['street2']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
      city: _parseString(json['city']),
      idType: _parseString(json['id_type']),
      aadhaarcard: _parseString(json['aadhaarcard']),
      pancard: _parseString(json['pancard']),
      voterId: _parseString(json['voter_id']),
      other: _parseString(json['other']),
      natureOfWork: _parseString(json['nature_of_work']),
      otpEntered: _parseString(json['otp_entered']),
      photo: _parseString(json['photo']),
    );
  }
}

class ReportPreapprovedEntry {
  final int id;
  final String visitNo;
  final String visitorId;
  final String visitorName;
  final String mobile;
  final String email;
  final String fromDate;
  final String toDate;
  final int noOfPerson;
  final String vehicleNo;
  final String street1;
  final String street2;
  final String country;
  final String state;
  final String city;
  final int? personToVisitId;
  final String personToVisitName;
  final String natureOfWork;
  final String visitType;
  final String status;
  final String requestApprovedTime;
  final int? userId;
  final String userName;
  final int? hrEmployeeId;
  final String hrEmployeeName;
  final String qrCode;

  ReportPreapprovedEntry({
    required this.id,
    required this.visitNo,
    required this.visitorId,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.fromDate,
    required this.toDate,
    required this.noOfPerson,
    required this.vehicleNo,
    required this.street1,
    required this.street2,
    required this.country,
    required this.state,
    required this.city,
    this.personToVisitId,
    required this.personToVisitName,
    required this.natureOfWork,
    required this.visitType,
    required this.status,
    required this.requestApprovedTime,
    this.userId,
    required this.userName,
    this.hrEmployeeId,
    required this.hrEmployeeName,
    required this.qrCode,
  });

  factory ReportPreapprovedEntry.fromJson(Map<String, dynamic> json) {
    return ReportPreapprovedEntry(
      id: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorId: _parseString(json['visitor_id']),
      visitorName: _parseString(json['visitor_name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      fromDate: _parseString(json['from_date']),
      toDate: _parseString(json['to_date']),
      noOfPerson: _parseInt(json['no_of_person']),
      vehicleNo: _parseString(json['vehicle_no']),
      street1: _parseString(json['street1']),
      street2: _parseString(json['street2']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
      city: _parseString(json['city']),
      personToVisitId: _parseInt(json['person_to_visit_id']),
      personToVisitName: _parseString(json['person_to_visit_name']),
      natureOfWork: _parseString(json['nature_of_work']),
      visitType: _parseString(json['visit_type']),
      status: _parseString(json['status']),
      requestApprovedTime: _parseString(json['request_approved_time']),
      userId: _parseInt(json['user_id']),
      userName: _parseString(json['user_name']),
      hrEmployeeId: _parseInt(json['hr_employee_id']),
      hrEmployeeName: _parseString(json['hr_employee_name']),
      qrCode: _parseString(json['qr_code']),
    );
  }
}

// Helper functions to handle type conversion
String _parseString(dynamic value) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is bool) return value.toString();
  if (value is int) return value.toString();
  if (value is double) return value.toString();
  return value.toString();
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is bool) return value ? 1 : 0;
  if (value is double) return value.toInt();
  return 0;
}














// class VisitorReport {
//   final List<ReportVisitorEntry> visitorEntries;
//   final List<ReportPreapprovedEntry> preapprovedEntries;

//   VisitorReport({
//     required this.visitorEntries,
//     required this.preapprovedEntries,
//   });

//   factory VisitorReport.fromJson(Map<String, dynamic> json) {
//     return VisitorReport(
//       visitorEntries: List<ReportVisitorEntry>.from(
//         json['visitor_entries'].map((x) => ReportVisitorEntry.fromJson(x)),
//       ),
//       preapprovedEntries: List<ReportPreapprovedEntry>.from(
//         json['preapproved_entries'].map((x) => ReportPreapprovedEntry.fromJson(x)),
//       ),
//     );
//   }
// }

// class ReportVisitorEntry {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo;
//   final String intime;
//   final String outtime;
//   final String personToVisit;
//   final String roomName;
//   final String status;
//   final int noOfPerson;
//   final String vehicleNo;
//   final String street1;
//   final String street2;
//   final String country;
//   final String state;
//   final String city;
//   final String idType;
//   final String aadhaarcard;
//   final String pancard;
//   final String voterId;
//   final String other;
//   final String natureOfWork;
//   final String otpEntered;
//   final String photo;

//   ReportVisitorEntry({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     required this.intime,
//     required this.outtime,
//     required this.personToVisit,
//     required this.roomName,
//     required this.status,
//     required this.noOfPerson,
//     required this.vehicleNo,
//     required this.street1,
//     required this.street2,
//     required this.country,
//     required this.state,
//     required this.city,
//     required this.idType,
//     required this.aadhaarcard,
//     required this.pancard,
//     required this.voterId,
//     required this.other,
//     required this.natureOfWork,
//     required this.otpEntered,
//     required this.photo,
//   });

//   factory ReportVisitorEntry.fromJson(Map<String, dynamic> json) {
//     return ReportVisitorEntry(
//       id: json['id'] ?? 0,
//       visitNo: json['visit_no'] ?? '',
//       visitorName: json['visitor_name'] ?? '',
//       mobile: json['mobile'] ?? '',
//       email: json['email'] ?? '',
//       visitorPassNo: json['visitor_pass_no'] ?? '',
//       intime: json['intime'] ?? '',
//       outtime: json['outtime'] ?? '',
//       personToVisit: json['person_to_visit'] ?? '',
//       roomName: json['room_name'] ?? '',
//       status: json['status'] ?? '',
//       noOfPerson: json['no_of_person'] ?? 0,
//       vehicleNo: json['vehicle_no'] ?? '',
//       street1: json['street1'] ?? '',
//       street2: json['street2'] ?? '',
//       country: json['country'] ?? '',
//       state: json['state'] ?? '',
//       city: json['city'] ?? '',
//       idType: json['id_type'] ?? '',
//       aadhaarcard: json['aadhaarcard'] ?? '',
//       pancard: json['pancard'] ?? '',
//       voterId: json['voter_id'] ?? '',
//       other: json['other'] ?? '',
//       natureOfWork: json['nature_of_work'] ?? '',
//       otpEntered: json['otp_entered'] ?? '',
//       photo: json['photo'] ?? '',
//     );
//   }
// }

// class ReportPreapprovedEntry {
//   final int id;
//   final String visitNo;
//   final String visitorId;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String fromDate;
//   final String toDate;
//   final int noOfPerson;
//   final String vehicleNo;
//   final String street1;
//   final String street2;
//   final String country;
//   final String state;
//   final String city;
//   final int? personToVisitId;
//   final String personToVisitName;
//   final String natureOfWork;
//   final String visitType;
//   final String status;
//   final String requestApprovedTime;
//   final int? userId;
//   final String userName;
//   final int? hrEmployeeId;
//   final String hrEmployeeName;
//   final String qrCode;

//   ReportPreapprovedEntry({
//     required this.id,
//     required this.visitNo,
//     required this.visitorId,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.fromDate,
//     required this.toDate,
//     required this.noOfPerson,
//     required this.vehicleNo,
//     required this.street1,
//     required this.street2,
//     required this.country,
//     required this.state,
//     required this.city,
//     this.personToVisitId,
//     required this.personToVisitName,
//     required this.natureOfWork,
//     required this.visitType,
//     required this.status,
//     required this.requestApprovedTime,
//     this.userId,
//     required this.userName,
//     this.hrEmployeeId,
//     required this.hrEmployeeName,
//     required this.qrCode,
//   });

//   factory ReportPreapprovedEntry.fromJson(Map<String, dynamic> json) {
//     return ReportPreapprovedEntry(
//       id: json['id'] ?? 0,
//       visitNo: json['visit_no'] ?? '',
//       visitorId: json['visitor_id'] ?? '',
//       visitorName: json['visitor_name'] ?? '',
//       mobile: json['mobile'] ?? '',
//       email: json['email'] ?? '',
//       fromDate: json['from_date'] ?? '',
//       toDate: json['to_date'] ?? '',
//       noOfPerson: json['no_of_person'] ?? 0,
//       vehicleNo: json['vehicle_no'] ?? '',
//       street1: json['street1'] ?? '',
//       street2: json['street2'] ?? '',
//       country: json['country'] ?? '',
//       state: json['state'] ?? '',
//       city: json['city'] ?? '',
//       personToVisitId: json['person_to_visit_id'],
//       personToVisitName: json['person_to_visit_name'] ?? '',
//       natureOfWork: json['nature_of_work'] ?? '',
//       visitType: json['visit_type'] ?? '',
//       status: json['status'] ?? '',
//       requestApprovedTime: json['request_approved_time'] ?? '',
//       userId: json['user_id'],
//       userName: json['user_name'] ?? '',
//       hrEmployeeId: json['hr_employee_id'],
//       hrEmployeeName: json['hr_employee_name'] ?? '',
//       qrCode: json['qr_code'] ?? '',
//     );
//   }
// }