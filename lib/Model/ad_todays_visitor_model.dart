class VisitorEntry {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String visitorPassNo;
  final String inTime;
  final String outTime;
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

  VisitorEntry({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.visitorPassNo,
    required this.inTime,
    required this.outTime,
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

  factory VisitorEntry.fromJson(Map<String, dynamic> json) {
    return VisitorEntry(
      id: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorName: _parseString(json['visitor_name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      visitorPassNo: _parseString(json['visitor_pass_no']),
      inTime: _parseString(json['intime']),
      outTime: _parseString(json['outtime']),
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

class PreapprovedEntry {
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
  final int personToVisitId;
  final String personToVisitName;
  final String natureOfWork;
  final String visitType;
  final String status;
  final String requestApprovedTime;
  final int userId;
  final String userName;
  final int hrEmployeeId;
  final String hrEmployeeName;
  final String qrCode;

  PreapprovedEntry({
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
    required this.personToVisitId,
    required this.personToVisitName,
    required this.natureOfWork,
    required this.visitType,
    required this.status,
    required this.requestApprovedTime,
    required this.userId,
    required this.userName,
    required this.hrEmployeeId,
    required this.hrEmployeeName,
    required this.qrCode,
  });

  factory PreapprovedEntry.fromJson(Map<String, dynamic> json) {
    return PreapprovedEntry(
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

class VisitorListResponse {
  final String status;
  final String? message;
  final List<VisitorEntry> visitorEntries;
  final List<PreapprovedEntry> preapprovedEntries;

  VisitorListResponse({
    required this.status,
    this.message,
    required this.visitorEntries,
    required this.preapprovedEntries,
  });

  factory VisitorListResponse.fromJson(Map<String, dynamic> json) {
    return VisitorListResponse(
      status: _parseString(json['status']),
      message: json['message'] != null ? _parseString(json['message']) : null,
      visitorEntries: (json['visitor_entries'] as List? ?? [])
          .map((item) => VisitorEntry.fromJson(item))
          .toList(),
      preapprovedEntries: (json['preapproved_entries'] as List? ?? [])
          .map((item) => PreapprovedEntry.fromJson(item))
          .toList(),
    );
  }
}

// Helper functions to handle type conversion safely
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
  if (value is double) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  return 0;
}






















// class VisitorEntry {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo;
//   final String inTime;
//   final String outTime;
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

//   VisitorEntry({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     required this.inTime,
//     required this.outTime,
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

//   factory VisitorEntry.fromJson(Map<String, dynamic> json) {
//     return VisitorEntry(
//       id: _parseInt(json['id']),
//       visitNo: _parseString(json['visit_no']),
//       visitorName: _parseString(json['visitor_name']),
//       mobile: _parseString(json['mobile']),
//       email: _parseString(json['email']),
//       visitorPassNo: _parseString(json['visitor_pass_no']),
//       inTime: _parseString(json['intime']),
//       outTime: _parseString(json['outtime']),
//       personToVisit: _parseString(json['person_to_visit']),
//       roomName: _parseString(json['room_name']),
//       status: _parseString(json['status']),
//       noOfPerson: _parseInt(json['no_of_person']),
//       vehicleNo: _parseString(json['vehicle_no']),
//       street1: _parseString(json['street1']),
//       street2: _parseString(json['street2']),
//       country: _parseString(json['country']),
//       state: _parseString(json['state']),
//       city: _parseString(json['city']),
//       idType: _parseString(json['id_type']),
//       aadhaarcard: _parseString(json['aadhaarcard']),
//       pancard: _parseString(json['pancard']),
//       voterId: _parseString(json['voter_id']),
//       other: _parseString(json['other']),
//       natureOfWork: _parseString(json['nature_of_work']),
//       otpEntered: _parseString(json['otp_entered']),
//       photo: _parseString(json['photo']),
//     );
//   }
// }

// class PreapprovedEntry {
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
//   final int personToVisitId;
//   final String personToVisitName;
//   final String natureOfWork;
//   final String visitType;
//   final String status;
//   final String requestApprovedTime;
//   final int userId;
//   final String userName;
//   final int hrEmployeeId;
//   final String hrEmployeeName;
//   final String qrCode;

//   PreapprovedEntry({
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
//     required this.personToVisitId,
//     required this.personToVisitName,
//     required this.natureOfWork,
//     required this.visitType,
//     required this.status,
//     required this.requestApprovedTime,
//     required this.userId,
//     required this.userName,
//     required this.hrEmployeeId,
//     required this.hrEmployeeName,
//     required this.qrCode,
//   });

//   factory PreapprovedEntry.fromJson(Map<String, dynamic> json) {
//     return PreapprovedEntry(
//       id: _parseInt(json['id']),
//       visitNo: _parseString(json['visit_no']),
//       visitorId: _parseString(json['visitor_id']),
//       visitorName: _parseString(json['visitor_name']),
//       mobile: _parseString(json['mobile']),
//       email: _parseString(json['email']),
//       fromDate: _parseString(json['from_date']),
//       toDate: _parseString(json['to_date']),
//       noOfPerson: _parseInt(json['no_of_person']),
//       vehicleNo: _parseString(json['vehicle_no']),
//       street1: _parseString(json['street1']),
//       street2: _parseString(json['street2']),
//       country: _parseString(json['country']),
//       state: _parseString(json['state']),
//       city: _parseString(json['city']),
//       personToVisitId: _parseInt(json['person_to_visit_id']),
//       personToVisitName: _parseString(json['person_to_visit_name']),
//       natureOfWork: _parseString(json['nature_of_work']),
//       visitType: _parseString(json['visit_type']),
//       status: _parseString(json['status']),
//       requestApprovedTime: _parseString(json['request_approved_time']),
//       userId: _parseInt(json['user_id']),
//       userName: _parseString(json['user_name']),
//       hrEmployeeId: _parseInt(json['hr_employee_id']),
//       hrEmployeeName: _parseString(json['hr_employee_name']),
//       qrCode: _parseString(json['qr_code']),
//     );
//   }
// }

// class VisitorListResponse {
//   final String status;
//   final String? message;
//   final List<VisitorEntry> visitorEntries;
//   final List<PreapprovedEntry> preapprovedEntries;

//   VisitorListResponse({
//     required this.status,
//     this.message,
//     required this.visitorEntries,
//     required this.preapprovedEntries,
//   });

//   factory VisitorListResponse.fromJson(Map<String, dynamic> json) {
//     return VisitorListResponse(
//       status: _parseString(json['status']),
//       message: json['message'] != null ? _parseString(json['message']) : null,
//       visitorEntries: (json['visitor_entries'] as List? ?? [])
//           .map((item) => VisitorEntry.fromJson(item))
//           .toList(),
//       preapprovedEntries: (json['preapproved_entries'] as List? ?? [])
//           .map((item) => PreapprovedEntry.fromJson(item))
//           .toList(),
//     );
//   }
// }

// // Helper functions to handle type conversion safely
// String _parseString(dynamic value) {
//   if (value == null) return '';
//   if (value is String) return value;
//   if (value is bool) return value.toString();
//   if (value is int) return value.toString();
//   if (value is double) return value.toString();
//   return value.toString();
// }

// int _parseInt(dynamic value) {
//   if (value == null) return 0;
//   if (value is int) return value;
//   if (value is String) return int.tryParse(value) ?? 0;
//   if (value is double) return value.toInt();
//   if (value is bool) return value ? 1 : 0;
//   return 0;
// }