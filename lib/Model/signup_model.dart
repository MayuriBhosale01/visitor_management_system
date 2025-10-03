//working send otp on email and verified Record also Created Successfully--------------------------------------------------------------------------
import 'package:visitor_management_system/Controller/app_constants.dart';

class SignupModel {
  final String name;
  final String email;
  final String mobile;
  final String password;
  final String role;
  final String db;

  SignupModel({
    required this.name,
    required this.email,
    required this.mobile,
    required this.password,
    required this.role,
    this.db = AppConstants.databaseName,
  });

  Map<String, dynamic> toJson() {
    final map = {
      'name': name,
      'email': email,
      'mobile': mobile,
      'password': password,
      'role': role.toLowerCase(),
      'db': db,
    };
    return map;
  }
}

class VerifyOtpModel {
  final String sessionId;
  final String otp;
  final int otpRecordId;  // Changed to int type

  VerifyOtpModel({
    required this.sessionId,
    required this.otp,
    required this.otpRecordId,
  });

  Map<String, dynamic> toJson() {
    final map = {
      'session_id': sessionId,
      'otp': otp,
      'otp_record_id': otpRecordId,  // Directly use the integer
    };
    return map;
  }
}















// //working send otp on email and verified Record also Created Successfully--------------------------------------------------------------------------
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class SignupModel {
//   final String name;
//   final String email;
//   final String mobile;
//   final String password;
//   final String role;
//   final String db;

//   SignupModel({
//     required this.name,
//     required this.email,
//     required this.mobile,
//     required this.password,
//     required this.role,
//     this.db = AppConstants.databaseName,
//   });

//   Map<String, dynamic> toJson() {
//     final map = {
//       'name': name,
//       'email': email,
//       'mobile': mobile,
//       'password': password,
//       'role': role.toLowerCase(),
//       'db': db,
//     };
//     return map;
//   }
// }

// class VerifyOtpModel {
//   final String sessionId;
//   final String otp;
//   final int otpRecordId;  // Changed to int type

//   VerifyOtpModel({
//     required this.sessionId,
//     required this.otp,
//     required this.otpRecordId,
//   });

//   Map<String, dynamic> toJson() {
//     final map = {
//       'session_id': sessionId,
//       'otp': otp,
//       'otp_record_id': otpRecordId,  // Directly use the integer
//     };
//     return map;
//   }
// }






// //working send otp on email--------------------------------------------------------------------------
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class SignupModel {
//   final String name;
//   final String email;
//   final String mobile;
//   final String password;
//   final String role;
//   final String db;

//   SignupModel({
//     required this.name,
//     required this.email,
//     required this.mobile,
//     required this.password,
//     required this.role,
//     this.db = AppConstants.databaseName,
//   });

//   Map<String, dynamic> toJson() {
//     final map = {
//       'name': name,
//       'email': email,
//       'mobile': mobile,
//       'password': password,
//       'role': role.toLowerCase(),
//       'db': db,
//     };
//     return map;
//   }
// }

// class VerifyOtpModel {
//   final String sessionId;
//   final String otp;
//   final String otpRecordId;

//   VerifyOtpModel({
//     required this.sessionId,
//     required this.otp,
//     required this.otpRecordId,
//   });

//   Map<String, dynamic> toJson() {
//     final map = {
//       'session_id': sessionId,
//       'otp': otp,
//       'otp_record_id': int.tryParse(otpRecordId) ?? otpRecordId, // Send as number if possible
//     };
//     return map;
//   }
// }
