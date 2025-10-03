
// // All data properly fetching whenever data is Created,working approve/reject button added
import 'package:visitor_management_system/Controller/app_constants.dart';

class VisitorEntry {
  final int visitorEntryId;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String visitorPassNo;
  final String? inTime;
  final String? outTime;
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
  final bool otpEntered;
  final String photoUrl;
  final String? requestApprovedTime;
  final String? totalTime;

  VisitorEntry({
    required this.visitorEntryId,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.visitorPassNo,
    this.inTime,
    this.outTime,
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
    required this.photoUrl,
    this.requestApprovedTime,
    this.totalTime,
  });

  factory VisitorEntry.fromJson(Map<String, dynamic> json) {
    return VisitorEntry(
      visitorEntryId: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorName: _parseString(json['visitor_name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      visitorPassNo: _parseString(json['visitor_pass_no']),
      inTime: _parseString(json['intime']),
      outTime: _parseString(json['outtime']),
      personToVisit: _parseString(json['person_to_visit_name'] ?? json['person_to_visit']),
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
      otpEntered: _parseBool(json['otp_entered']),
      photoUrl: _parsePhotoUrl(json['photo']),
      requestApprovedTime: _parseString(json['request_approved_time']),
      totalTime: _parseString(json['total_time']),
    );
  }

  static String _parseString(dynamic value) => value?.toString().trim() ?? '';
  
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is int) return value != 0;
    return false;
  }

  static String _parsePhotoUrl(dynamic value) {
    if (value == null) return '';
    if (value is String && value.isNotEmpty) {
      if (value.startsWith('/web/image')) {
        return '${AppConstants.baseUrl}$value';
      }
      return value;
    }
    return '';
  }

  Map<String, dynamic> toJson() => {
    'id': visitorEntryId,
    'visit_no': visitNo,
    'visitor_name': visitorName,
    'mobile': mobile,
    'email': email,
    'visitor_pass_no': visitorPassNo,
    'intime': inTime,
    'outtime': outTime,
    'person_to_visit_name': personToVisit,
    'room_name': roomName,
    'status': status,
    'no_of_person': noOfPerson,
    'vehicle_no': vehicleNo,
    'street1': street1,
    'street2': street2,
    'country': country,
    'state': state,
    'city': city,
    'id_type': idType,
    'aadhaarcard': aadhaarcard,
    'pancard': pancard,
    'voter_id': voterId,
    'other': other,
    'nature_of_work': natureOfWork,
    'otp_entered': otpEntered,
    'photo': photoUrl,
    'request_approved_time': requestApprovedTime,
    'total_time': totalTime,
  };

  @override
  String toString() {
    return 'VisitorEntry(visitorEntryId: $visitorEntryId, visitorName: $visitorName, status: $status)';
  }
}










// // // All data properly fetching whenever data is Created,working approve/reject button added
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class VisitorEntry {
//   final int visitorEntryId;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo;
//   final String? inTime;
//   final String? outTime;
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
//   final bool otpEntered;
//   final String photoUrl;
//   final String? requestApprovedTime;
//   final String? totalTime;

//   VisitorEntry({
//     required this.visitorEntryId,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     this.inTime,
//     this.outTime,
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
//     required this.photoUrl,
//     this.requestApprovedTime,
//     this.totalTime,
//   });

//   factory VisitorEntry.fromJson(Map<String, dynamic> json) {
//     return VisitorEntry(
//       visitorEntryId: _parseInt(json['id']),
//       visitNo: _parseString(json['visit_no']),
//       visitorName: _parseString(json['visitor_name']),
//       mobile: _parseString(json['mobile']),
//       email: _parseString(json['email']),
//       visitorPassNo: _parseString(json['visitor_pass_no']),
//       inTime: _parseString(json['intime']),
//       outTime: _parseString(json['outtime']),
//       personToVisit: _parseString(json['person_to_visit_name'] ?? json['person_to_visit']),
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
//       otpEntered: _parseBool(json['otp_entered']),
//       photoUrl: _parsePhotoUrl(json['photo']),
//       requestApprovedTime: _parseString(json['request_approved_time']),
//       totalTime: _parseString(json['total_time']),
//     );
//   }

//   static String _parseString(dynamic value) => value?.toString().trim() ?? '';
  
//   static int _parseInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is String) return int.tryParse(value) ?? 0;
//     return 0;
//   }

//   static bool _parseBool(dynamic value) {
//     if (value == null) return false;
//     if (value is bool) return value;
//     if (value is String) return value.toLowerCase() == 'true';
//     if (value is int) return value != 0;
//     return false;
//   }

//   static String _parsePhotoUrl(dynamic value) {
//     if (value == null) return '';
//     if (value is String && value.isNotEmpty) {
//       if (value.startsWith('/web/image')) {
//         return '${AppConstants.baseUrl}$value';
//       }
//       return value;
//     }
//     return '';
//   }

//   Map<String, dynamic> toJson() => {
//     'id': visitorEntryId,
//     'visit_no': visitNo,
//     'visitor_name': visitorName,
//     'mobile': mobile,
//     'email': email,
//     'visitor_pass_no': visitorPassNo,
//     'intime': inTime,
//     'outtime': outTime,
//     'person_to_visit_name': personToVisit,
//     'room_name': roomName,
//     'status': status,
//     'no_of_person': noOfPerson,
//     'vehicle_no': vehicleNo,
//     'street1': street1,
//     'street2': street2,
//     'country': country,
//     'state': state,
//     'city': city,
//     'id_type': idType,
//     'aadhaarcard': aadhaarcard,
//     'pancard': pancard,
//     'voter_id': voterId,
//     'other': other,
//     'nature_of_work': natureOfWork,
//     'otp_entered': otpEntered,
//     'photo': photoUrl,
//     'request_approved_time': requestApprovedTime,
//     'total_time': totalTime,
//   };

//   @override
//   String toString() {
//     return 'VisitorEntry(visitorEntryId: $visitorEntryId, visitorName: $visitorName, status: $status)';
//   }
// }








// //working approve/reject button added
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class VisitorEntry {
//   final int visitorEntryId;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo;
//   final String? inTime;
//   final String? outTime;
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
//   final bool otpEntered;
//   final String photoUrl;
//   final String? requestApprovedTime;
//   final String? totalTime;

//   VisitorEntry({
//     required this.visitorEntryId,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     this.inTime,
//     this.outTime,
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
//     required this.photoUrl,
//     this.requestApprovedTime,
//     this.totalTime,
//   });

//   factory VisitorEntry.fromJson(Map<String, dynamic> json) {
//     return VisitorEntry(
//       visitorEntryId: _parseInt(json['id']),
//       visitNo: _parseString(json['visit_no']),
//       visitorName: _parseString(json['visitor_name']),
//       mobile: _parseString(json['mobile']),
//       email: _parseString(json['email']),
//       visitorPassNo: _parseString(json['visitor_pass_no']),
//       inTime: _parseString(json['intime']),
//       outTime: _parseString(json['outtime']),
//       personToVisit: _parseString(json['person_to_visit_name'] ?? json['person_to_visit']),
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
//       otpEntered: _parseBool(json['otp_entered']),
//       photoUrl: _parsePhotoUrl(json['photo']),
//       requestApprovedTime: _parseString(json['request_approved_time']),
//       totalTime: _parseString(json['total_time']),
//     );
//   }

//   static String _parseString(dynamic value) => value?.toString().trim() ?? '';
  
//   static int _parseInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is String) return int.tryParse(value) ?? 0;
//     return 0;
//   }

//   static bool _parseBool(dynamic value) {
//     if (value == null) return false;
//     if (value is bool) return value;
//     if (value is String) return value.toLowerCase() == 'true';
//     if (value is int) return value != 0;
//     return false;
//   }

//   static String _parsePhotoUrl(dynamic value) {
//     if (value == null) return '';
//     if (value is String && value.isNotEmpty) {
//       if (value.startsWith('/web/image')) {
//         return '${AppConstants.baseUrl}$value';
//       }
//       return value;
//     }
//     return '';
//   }

//   Map<String, dynamic> toJson() => {
//     'id': visitorEntryId,
//     'visit_no': visitNo,
//     'visitor_name': visitorName,
//     'mobile': mobile,
//     'email': email,
//     'visitor_pass_no': visitorPassNo,
//     'intime': inTime,
//     'outtime': outTime,
//     'person_to_visit_name': personToVisit,
//     'room_name': roomName,
//     'status': status,
//     'no_of_person': noOfPerson,
//     'vehicle_no': vehicleNo,
//     'street1': street1,
//     'street2': street2,
//     'country': country,
//     'state': state,
//     'city': city,
//     'id_type': idType,
//     'aadhaarcard': aadhaarcard,
//     'pancard': pancard,
//     'voter_id': voterId,
//     'other': other,
//     'nature_of_work': natureOfWork,
//     'otp_entered': otpEntered,
//     'photo': photoUrl,
//     'request_approved_time': requestApprovedTime,
//     'total_time': totalTime,
//   };

//   @override
//   String toString() {
//     return 'VisitorEntry(visitorEntryId: $visitorEntryId, visitorName: $visitorName, status: $status)';
//   }
// }











// //Working code with pending approval list and Detail

// import 'package:visitor_management_system/Controller/app_constants.dart';

// class VisitorEntry {
//   final int visitorEntryId; // Changed from 'id' to be more explicit
//   final String visitNo; // Changed from bool to String to match backend
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo; // Changed from bool to String
//   final String? inTime; // Made nullable
//   final String? outTime; // Made nullable
//   final String personToVisit;
//   final String roomName;
//   final String status;
//   final int noOfPerson; // Changed from String to int
//   final String vehicleNo;
//   final String street1;
//   final String street2;
//   final String country;
//   final String state;
//   final String city;
//   final String idType;
//   final String aadhaarcard;
//   final String pancard; // Changed from bool to String
//   final String voterId; // Changed from bool to String
//   final String other; // Changed from bool to String
//   final String natureOfWork;
//   final bool otpEntered;
//   final String photoUrl;
//   final String? requestApprovedTime; // Added missing field
//   final String? totalTime; // Added missing field

//   VisitorEntry({
//     required this.visitorEntryId,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     this.inTime,
//     this.outTime,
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
//     required this.photoUrl,
//     this.requestApprovedTime,
//     this.totalTime,
//   });

//   factory VisitorEntry.fromJson(Map<String, dynamic> json) {
//     return VisitorEntry(
//       visitorEntryId: _parseInt(json['id']),
//       visitNo: _parseString(json['visit_no']),
//       visitorName: _parseString(json['visitor_name']),
//       mobile: _parseString(json['mobile']),
//       email: _parseString(json['email']),
//       visitorPassNo: _parseString(json['visitor_pass_no']),
//       inTime: _parseString(json['intime']),
//       outTime: _parseString(json['outtime']),
//       personToVisit: _parseString(json['person_to_visit_name'] ?? json['person_to_visit']),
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
//       otpEntered: _parseBool(json['otp_entered']),
//       photoUrl: _parsePhotoUrl(json['photo']),
//       requestApprovedTime: _parseString(json['request_approved_time']),
//       totalTime: _parseString(json['total_time']),
//     );
//   }

//   static String _parseString(dynamic value) => value?.toString().trim() ?? '';
  
//   static int _parseInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is String) return int.tryParse(value) ?? 0;
//     return 0;
//   }

//   static bool _parseBool(dynamic value) {
//     if (value == null) return false;
//     if (value is bool) return value;
//     if (value is String) return value.toLowerCase() == 'true';
//     if (value is int) return value != 0;
//     return false;
//   }

//   static String _parsePhotoUrl(dynamic value) {
//     if (value == null) return '';
//     if (value is String && value.isNotEmpty) {
//       // Handle relative URLs by prepending base URL if needed
//       if (value.startsWith('/web/image')) {
//         return '${AppConstants.baseUrl}$value';
//       }
//       return value;
//     }
//     return '';
//   }

//   String getDisplayValue(dynamic value) {
//     if (value == null) return 'N/A';
//     if (value is bool) return value ? 'Yes' : 'No';
//     if (value is String) return value.isEmpty ? 'N/A' : value;
//     return value.toString();
//   }

//   Map<String, dynamic> toJson() => {
//     'id': visitorEntryId,
//     'visit_no': visitNo,
//     'visitor_name': visitorName,
//     'mobile': mobile,
//     'email': email,
//     'visitor_pass_no': visitorPassNo,
//     'intime': inTime,
//     'outtime': outTime,
//     'person_to_visit_name': personToVisit,
//     'room_name': roomName,
//     'status': status,
//     'no_of_person': noOfPerson,
//     'vehicle_no': vehicleNo,
//     'street1': street1,
//     'street2': street2,
//     'country': country,
//     'state': state,
//     'city': city,
//     'id_type': idType,
//     'aadhaarcard': aadhaarcard,
//     'pancard': pancard,
//     'voter_id': voterId,
//     'other': other,
//     'nature_of_work': natureOfWork,
//     'otp_entered': otpEntered,
//     'photo': photoUrl,
//     'request_approved_time': requestApprovedTime,
//     'total_time': totalTime,
//   };

//   @override
//   String toString() {
//     return 'VisitorEntry(visitorEntryId: $visitorEntryId, visitorName: $visitorName, status: $status)';
//   }
// }

