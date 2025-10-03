class CurrentlyInsideVisitor {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String intime;
  final String purpose;
  final String status;
  final String? photoUrl;
  final String? personToVisit;
  final String? roomName;
  final String? email;
  final String? visitorPassNo;
  final String? outtime;
  final int? noOfPerson;
  final String? vehicleNo;
  final String? street1;
  final String? street2;
  final String? country;
  final String? state;
  final String? city;
  final String? idType;
  final String? aadhaarcard;
  final String? pancard;
  final String? voterId;
  final String? other;
  final String? otpEntered;

  CurrentlyInsideVisitor({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.intime,
    required this.purpose,
    required this.status,
    this.photoUrl,
    this.personToVisit,
    this.roomName,
    this.email,
    this.visitorPassNo,
    this.outtime,
    this.noOfPerson,
    this.vehicleNo,
    this.street1,
    this.street2,
    this.country,
    this.state,
    this.city,
    this.idType,
    this.aadhaarcard,
    this.pancard,
    this.voterId,
    this.other,
    this.otpEntered,
  });

  factory CurrentlyInsideVisitor.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert any value to String
    String safeString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is bool) return value ? 'true' : 'false';
      if (value is num) return value.toString();
      return value.toString();
    }
    
    // Helper function to safely convert any value to int
    int safeInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is num) return value.toInt();
      return 0;
    }

    return CurrentlyInsideVisitor(
      id: safeInt(json['id']),
      visitNo: safeString(json['visit_no']),
      visitorName: safeString(json['visitor_name']),
      mobile: safeString(json['mobile']),
      intime: safeString(json['intime']),
      purpose: safeString(json['nature_of_work'] ?? json['purpose']),
      status: safeString(json['status']),
      photoUrl: safeString(json['photo']),
      personToVisit: safeString(json['person_to_visit']),
      roomName: safeString(json['room_name']),
      email: safeString(json['email']),
      visitorPassNo: safeString(json['visitor_pass_no']),
      outtime: safeString(json['outtime']),
      noOfPerson: safeInt(json['no_of_person']),
      vehicleNo: safeString(json['vehicle_no']),
      street1: safeString(json['street1']),
      street2: safeString(json['street2']),
      country: safeString(json['country']),
      state: safeString(json['state']),
      city: safeString(json['city']),
      idType: safeString(json['id_type']),
      aadhaarcard: safeString(json['aadhaarcard']),
      pancard: safeString(json['pancard']),
      voterId: safeString(json['voter_id']),
      other: safeString(json['other']),
      otpEntered: safeString(json['otp_entered']),
    );
  }
}
















// //01/09/2025---------------------------------------------------------------------------
// class CurrentlyInsideVisitor {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String intime;
//   final String purpose;
//   final String status;
//   final String? photoUrl;
//   final String? personToVisit;
//   final String? roomName;
//   final String? email;
//   final String? visitorPassNo;
//   final String? outtime;
//   final int? noOfPerson;
//   final String? vehicleNo;
//   final String? street1;
//   final String? street2;
//   final String? country;
//   final String? state;
//   final String? city;
//   final String? idType;
//   final String? aadhaarcard;
//   final String? pancard;
//   final String? voterId;
//   final String? other;
//   final String? otpEntered;

//   CurrentlyInsideVisitor({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.intime,
//     required this.purpose,
//     required this.status,
//     this.photoUrl,
//     this.personToVisit,
//     this.roomName,
//     this.email,
//     this.visitorPassNo,
//     this.outtime,
//     this.noOfPerson,
//     this.vehicleNo,
//     this.street1,
//     this.street2,
//     this.country,
//     this.state,
//     this.city,
//     this.idType,
//     this.aadhaarcard,
//     this.pancard,
//     this.voterId,
//     this.other,
//     this.otpEntered,
//   });

//   factory CurrentlyInsideVisitor.fromJson(Map<String, dynamic> json) {
//     // Helper function to safely convert any value to String
//     String safeString(dynamic value) {
//       if (value == null) return '';
//       if (value is String) return value;
//       if (value is bool) return value ? 'true' : 'false';
//       if (value is num) return value.toString();
//       return value.toString();
//     }
    
//     // Helper function to safely convert any value to int
//     int safeInt(dynamic value) {
//       if (value == null) return 0;
//       if (value is int) return value;
//       if (value is String) return int.tryParse(value) ?? 0;
//       if (value is num) return value.toInt();
//       return 0;
//     }

//     return CurrentlyInsideVisitor(
//       id: safeInt(json['id']),
//       visitNo: safeString(json['visit_no']),
//       visitorName: safeString(json['visitor_name']),
//       mobile: safeString(json['mobile']),
//       intime: safeString(json['intime']),
//       purpose: safeString(json['nature_of_work'] ?? json['purpose']),
//       status: safeString(json['status']),
//       photoUrl: safeString(json['photo']),
//       personToVisit: safeString(json['person_to_visit']),
//       roomName: safeString(json['room_name']),
//       email: safeString(json['email']),
//       visitorPassNo: safeString(json['visitor_pass_no']),
//       outtime: safeString(json['outtime']),
//       noOfPerson: safeInt(json['no_of_person']),
//       vehicleNo: safeString(json['vehicle_no']),
//       street1: safeString(json['street1']),
//       street2: safeString(json['street2']),
//       country: safeString(json['country']),
//       state: safeString(json['state']),
//       city: safeString(json['city']),
//       idType: safeString(json['id_type']),
//       aadhaarcard: safeString(json['aadhaarcard']),
//       pancard: safeString(json['pancard']),
//       voterId: safeString(json['voter_id']),
//       other: safeString(json['other']),
//       otpEntered: safeString(json['otp_entered']),
//     );
//   }
// }





















// class CurrentlyInsideVisitor {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String intime;
//   final String purpose;
//   final String status;
//   final String? photoUrl;
//   final String? personToVisit;
//   final String? roomName;
//   final String? email;
//   final String? visitorPassNo;
//   final String? outtime;
//   final int? noOfPerson;
//   final String? vehicleNo;
//   final String? street1;
//   final String? street2;
//   final String? country;
//   final String? state;
//   final String? city;
//   final String? idType;
//   final String? aadhaarcard;
//   final String? pancard;
//   final String? voterId;
//   final String? other;
//   final String? otpEntered;

//   CurrentlyInsideVisitor({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.intime,
//     required this.purpose,
//     required this.status,
//     this.photoUrl,
//     this.personToVisit,
//     this.roomName,
//     this.email,
//     this.visitorPassNo,
//     this.outtime,
//     this.noOfPerson,
//     this.vehicleNo,
//     this.street1,
//     this.street2,
//     this.country,
//     this.state,
//     this.city,
//     this.idType,
//     this.aadhaarcard,
//     this.pancard,
//     this.voterId,
//     this.other,
//     this.otpEntered,
//   });

//   factory CurrentlyInsideVisitor.fromJson(Map<String, dynamic> json) {
//     return CurrentlyInsideVisitor(
//       id: json['id'] ?? 0,
//       visitNo: json['visit_no'] ?? '',
//       visitorName: json['visitor_name'] ?? '',
//       mobile: json['mobile'] ?? '',
//       intime: json['intime'] ?? '',
//       purpose: json['nature_of_work'] ?? '',
//       status: json['status'] ?? '',
//       photoUrl: json['photo'],
//       personToVisit: json['person_to_visit'] ?? '',
//       roomName: json['room_name'] ?? '',
//       email: json['email'] ?? '',
//       visitorPassNo: json['visitor_pass_no'] ?? '',
//       outtime: json['outtime'] ?? '',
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
//       otpEntered: json['otp_entered'] ?? '',
//     );
//   }
// }






//working with without data-----------------------------------------------------------------------------
// class CurrentlyInsideVisitor {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String intime;
//   final String purpose;
//   final String status;
//   final String? photoUrl;
//   final String? personToVisit;
//   final String? roomName;

//   CurrentlyInsideVisitor({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.intime,
//     required this.purpose,
//     required this.status,
//     this.photoUrl,
//     this.personToVisit,
//     this.roomName,
//   });

//   factory CurrentlyInsideVisitor.fromJson(Map<String, dynamic> json) {
//     return CurrentlyInsideVisitor(
//       id: json['id'],
//       visitNo: json['visit_no'] ?? '',
//       visitorName: json['visitor_name'] ?? '',
//       mobile: json['mobile'] ?? '',
//       intime: json['intime'] ?? '',
//       purpose: json['nature_of_work'] ?? '',
//       status: json['status'] ?? '',
//       photoUrl: json['photo'],
//       personToVisit: json['person_to_visit'] ?? '',
//       roomName: json['room_name'] ?? '',
//     );
//   }
// }