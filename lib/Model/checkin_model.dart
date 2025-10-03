//Code is working otp send and verified Id also getting,resend otp also working
import 'package:flutter/foundation.dart';

class Visitor {
  final int id;
  final String name;
  final String mobile;  
  final String? email;
  final String? street1;
  final String? street2;
  final String? city;
  final String? state;
  final String? country;
  final String? aadhaarcard;
  final String? pancard;
  final String? voterId;
  final String? idType;
  final String? other;

  Visitor({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
    this.street1,
    this.street2,
    this.city,
    this.state,
    this.country,
    this.aadhaarcard,
    this.pancard,
    this.voterId,
    this.idType,
    this.other,
  });

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mobile: json['mobile'] ?? '',
      email: json['email'] is bool ? null : json['email']?.toString(),
      street1: json['street1']?.toString(),
      street2: json['street2']?.toString(),
      city: json['city_id'] is String ? json['city_id'] : json['city_id']?['name'],
      state: json['state_id'] is String ? json['state_id'] : json['state_id']?['name'],
      country: json['country_id'] is String ? json['country_id'] : json['country_id']?['name'],
      aadhaarcard: json['aadhaarcard']?.toString(),
      pancard: json['pancard'] is bool ? null : json['pancard']?.toString(),
      voterId: json['voter_id'] is bool ? null : json['voter_id']?.toString(),
      idType: json['id_type'] is bool ? null : json['id_type']?.toString(),
      other: json['other'] is bool ? null : json['other']?.toString(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Visitor && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Employee {
  final int id;
  final String name;
  final String? email;
  final String? jobTitle;
  final String? department;

  Employee({
    required this.id,
    required this.name,
    this.email,
    this.jobTitle,
    this.department,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '', // Ensure string conversion
      email: _parseString(json['email']),
      jobTitle: _parseString(json['job_title']),
      department: _parseString(json['department']),
    );
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value.toString(); // Handle boolean case
    return value.toString();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Employee && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Room {
  final int id;
  final String name;
  final String? code;
  final String? floor;

  Room({
    required this.id,
    required this.name,
    this.code,
    this.floor,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    try {
      return Room(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        code: json['code']?.toString(),
        floor: json['floor']?.toString(),
      );
    } catch (e) {
      debugPrint('Error parsing room: $e');
      return Room(
        id: -1,
        name: 'Invalid Room',
        code: 'error',
        floor: 'error',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Room && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class CheckInData {
  final int visitorId;
  final int employeeId;
  final int roomId;
  final int numberOfPersons;
  final String? vehicleNumber;
  final String natureOfVisit;
  final String? organization;
  final bool isAlumni;

  CheckInData({
    required this.visitorId,
    required this.employeeId,
    required this.roomId,
    required this.numberOfPersons,
    this.vehicleNumber,
    required this.natureOfVisit,
    this.organization,
    required this.isAlumni,
  });

  Map<String, dynamic> toJson() {
    return {
      'visitor_id': visitorId,
      'employee_id': employeeId,
      'room_id': roomId,
      'no_of_person': numberOfPersons,
      if (vehicleNumber != null && vehicleNumber!.isNotEmpty) 'vehicle_no': vehicleNumber,
      'nature_of_work': natureOfVisit,
      if (isAlumni && organization != null && organization!.isNotEmpty) 'organization': organization,
      'is_alumni': isAlumni,
    };
  }
}

class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
  debugPrint('API Response: ${json.toString()}');
  return ApiResponse(
    success: json['status'] == 'success' || json['success'] == true,
    message: json['message'] ?? (json['success'] == true ? 'Success' : 'Failed'),
    data: json['data'] ?? json,
  );
}
Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
    };
  }
}









// //Code is working otp send and verified Id also getting
// import 'package:flutter/foundation.dart';

// class Visitor {
//   final int id;
//   final String name;
//   final String mobile;  
//   final String? email;
//   final String? street1;
//   final String? street2;
//   final String? city;
//   final String? state;
//   final String? country;
//   final String? aadhaarcard;
//   final String? pancard;
//   final String? voterId;
//   final String? idType;
//   final String? other;

//   Visitor({
//     required this.id,
//     required this.name,
//     required this.mobile,
//     this.email,
//     this.street1,
//     this.street2,
//     this.city,
//     this.state,
//     this.country,
//     this.aadhaarcard,
//     this.pancard,
//     this.voterId,
//     this.idType,
//     this.other,
//   });

//   factory Visitor.fromJson(Map<String, dynamic> json) {
//     return Visitor(
//       id: json['id'] ?? 0,
//       name: json['name'] ?? '',
//       mobile: json['mobile'] ?? '',
//       email: json['email'] is bool ? null : json['email']?.toString(),
//       street1: json['street1']?.toString(),
//       street2: json['street2']?.toString(),
//       city: json['city_id'] is String ? json['city_id'] : json['city_id']?['name'],
//       state: json['state_id'] is String ? json['state_id'] : json['state_id']?['name'],
//       country: json['country_id'] is String ? json['country_id'] : json['country_id']?['name'],
//       aadhaarcard: json['aadhaarcard']?.toString(),
//       pancard: json['pancard'] is bool ? null : json['pancard']?.toString(),
//       voterId: json['voter_id'] is bool ? null : json['voter_id']?.toString(),
//       idType: json['id_type'] is bool ? null : json['id_type']?.toString(),
//       other: json['other'] is bool ? null : json['other']?.toString(),
//     );
//   }

//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is Visitor && runtimeType == other.runtimeType && id == other.id;

//   @override
//   int get hashCode => id.hashCode;
// }

// class Employee {
//   final int id;
//   final String name;
//   final String? email;
//   final String? jobTitle;
//   final String? department;

//   Employee({
//     required this.id,
//     required this.name,
//     this.email,
//     this.jobTitle,
//     this.department,
//   });

//   factory Employee.fromJson(Map<String, dynamic> json) {
//     return Employee(
//       id: json['id'] ?? 0,
//       name: json['name']?.toString() ?? '', // Ensure string conversion
//       email: _parseString(json['email']),
//       jobTitle: _parseString(json['job_title']),
//       department: _parseString(json['department']),
//     );
//   }

//   static String? _parseString(dynamic value) {
//     if (value == null) return null;
//     if (value is bool) return value.toString(); // Handle boolean case
//     return value.toString();
//   }

//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is Employee && runtimeType == other.runtimeType && id == other.id;

//   @override
//   int get hashCode => id.hashCode;
// }

// class Room {
//   final int id;
//   final String name;
//   final String? code;
//   final String? floor;

//   Room({
//     required this.id,
//     required this.name,
//     this.code,
//     this.floor,
//   });

//   factory Room.fromJson(Map<String, dynamic> json) {
//     try {
//       return Room(
//         id: json['id'] ?? 0,
//         name: json['name'] ?? '',
//         code: json['code']?.toString(),
//         floor: json['floor']?.toString(),
//       );
//     } catch (e) {
//       debugPrint('Error parsing room: $e');
//       return Room(
//         id: -1,
//         name: 'Invalid Room',
//         code: 'error',
//         floor: 'error',
//       );
//     }
//   }

//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is Room && runtimeType == other.runtimeType && id == other.id;

//   @override
//   int get hashCode => id.hashCode;
// }

// class CheckInData {
//   final int visitorId;
//   final int employeeId;
//   final int roomId;
//   final int numberOfPersons;
//   final String? vehicleNumber;
//   final String natureOfVisit;
//   final String? organization;
//   final bool isAlumni;

//   CheckInData({
//     required this.visitorId,
//     required this.employeeId,
//     required this.roomId,
//     required this.numberOfPersons,
//     this.vehicleNumber,
//     required this.natureOfVisit,
//     this.organization,
//     required this.isAlumni,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'visitor_id': visitorId,
//       'employee_id': employeeId,
//       'room_id': roomId,
//       'no_of_person': numberOfPersons,
//       if (vehicleNumber != null && vehicleNumber!.isNotEmpty) 'vehicle_no': vehicleNumber,
//       'nature_of_work': natureOfVisit,
//       if (isAlumni && organization != null && organization!.isNotEmpty) 'organization': organization,
//       'is_alumni': isAlumni,
//     };
//   }
// }

// class ApiResponse {
//   final bool success;
//   final String message;
//   final dynamic data;

//   ApiResponse({
//     required this.success,
//     required this.message,
//     this.data,
//   });

//   factory ApiResponse.fromJson(Map<String, dynamic> json) {
//   debugPrint('API Response: ${json.toString()}');
//   return ApiResponse(
//     success: json['status'] == 'success' || json['success'] == true,
//     message: json['message'] ?? (json['success'] == true ? 'Success' : 'Failed'),
//     data: json['data'] ?? json,
//   );
// }
// Map<String, dynamic> toJson() {
//     return {
//       'success': success,
//       'message': message,
//       'data': data,
//     };
//   }
// }
