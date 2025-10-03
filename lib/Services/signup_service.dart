//working send otp on email and verified Record also Created Successfully--------------------------------------------------------------------------
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../Model/signup_model.dart';
import '../Controller/app_constants.dart';

class SignupService {
  Future<Map<String, dynamic>> registerUser(SignupModel model) async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.signupEndpoint}');
    
    debugPrint('Sending request to: $url');
    debugPrint('Request payload: ${model.toJson()}');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(model.toJson()),
      );

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);
      final result = responseData['result'] ?? responseData;
      
      if (response.statusCode == 200 && result['status'] == 'SUCCESS') {
        return {
          'success': true,
          'message': result['message'],
          'session_id': result['session_id'],
          'otp_record_id': result['otp_record_id'],  // No conversion needed, backend sends as int
        };
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Signup failed',
        };
      }
    } catch (e) {
      debugPrint('Exception in registerUser: $e');
      return {
        'success': false,
        'message': 'Network error occurred: $e',
      };
    }
  }

  Future<Map<String, dynamic>> verifyOtp(VerifyOtpModel model) async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.verifyOtpEndpoint}');
    
    debugPrint('Sending OTP verification to: $url');
    debugPrint('OTP verification payload: ${model.toJson()}');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(model.toJson()),
      );

      debugPrint('OTP verification response code: ${response.statusCode}');
      debugPrint('OTP verification response body: ${response.body}');

      final responseData = jsonDecode(response.body);
      final result = responseData['result'] ?? responseData;

      if (response.statusCode == 200) {
        if (result['status'] == 'SUCCESS') {
          return {
            'success': true,
            'message': result['message'],
            'user_id': result['user_id'],
            'role': result['assigned_role'],
          };
        } else {
          String errorMessage = result['message'] ?? 'OTP verification failed';
          
          if (errorMessage.toLowerCase().contains('invalid otp record')) {
            errorMessage = 'The OTP session has expired. Please request a new OTP.';
          } else if (errorMessage.toLowerCase().contains('expired')) {
            errorMessage = 'OTP has expired. Please request a new one.';
          } else if (errorMessage.toLowerCase().contains('invalid otp')) {
            errorMessage = 'Incorrect OTP entered. Please try again.';
          }

          return {
            'success': false,
            'message': errorMessage,
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error occurred (${response.statusCode})',
        };
      }
    } catch (e) {
      debugPrint('Exception in verifyOtp: $e');
      return {
        'success': false,
        'message': 'Network error occurred. Please check your connection.',
      };
    }
  }
}















// //working send otp on email and verified Record also Created Successfully--------------------------------------------------------------------------
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../Model/signup_model.dart';
// import '../Controller/app_constants.dart';

// class SignupService {
//   Future<Map<String, dynamic>> registerUser(SignupModel model) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.signupEndpoint}');
    
//     debugPrint('Sending request to: $url');
//     debugPrint('Request payload: ${model.toJson()}');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(model.toJson()),
//       );

//       debugPrint('Response status code: ${response.statusCode}');
//       debugPrint('Response body: ${response.body}');

//       final responseData = jsonDecode(response.body);
//       final result = responseData['result'] ?? responseData;
      
//       if (response.statusCode == 200 && result['status'] == 'SUCCESS') {
//         return {
//           'success': true,
//           'message': result['message'],
//           'session_id': result['session_id'],
//           'otp_record_id': result['otp_record_id'],  // No conversion needed, backend sends as int
//         };
//       } else {
//         return {
//           'success': false,
//           'message': result['message'] ?? 'Signup failed',
//         };
//       }
//     } catch (e) {
//       debugPrint('Exception in registerUser: $e');
//       return {
//         'success': false,
//         'message': 'Network error occurred: $e',
//       };
//     }
//   }

//   Future<Map<String, dynamic>> verifyOtp(VerifyOtpModel model) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.verifyOtpEndpoint}');
    
//     debugPrint('Sending OTP verification to: $url');
//     debugPrint('OTP verification payload: ${model.toJson()}');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(model.toJson()),
//       );

//       debugPrint('OTP verification response code: ${response.statusCode}');
//       debugPrint('OTP verification response body: ${response.body}');

//       final responseData = jsonDecode(response.body);
//       final result = responseData['result'] ?? responseData;

//       if (response.statusCode == 200) {
//         if (result['status'] == 'SUCCESS') {
//           return {
//             'success': true,
//             'message': result['message'],
//             'user_id': result['user_id'],
//             'role': result['assigned_role'],
//           };
//         } else {
//           String errorMessage = result['message'] ?? 'OTP verification failed';
          
//           if (errorMessage.toLowerCase().contains('invalid otp record')) {
//             errorMessage = 'The OTP session has expired. Please request a new OTP.';
//           } else if (errorMessage.toLowerCase().contains('expired')) {
//             errorMessage = 'OTP has expired. Please request a new one.';
//           } else if (errorMessage.toLowerCase().contains('invalid otp')) {
//             errorMessage = 'Incorrect OTP entered. Please try again.';
//           }

//           return {
//             'success': false,
//             'message': errorMessage,
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server error occurred (${response.statusCode})',
//         };
//       }
//     } catch (e) {
//       debugPrint('Exception in verifyOtp: $e');
//       return {
//         'success': false,
//         'message': 'Network error occurred. Please check your connection.',
//       };
//     }
//   }
// }










// //working send otp on email--------------------------------------------------------------------------
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../Model/signup_model.dart';
// import '../Controller/app_constants.dart';

// class SignupService {
//   Future<Map<String, dynamic>> registerUser(SignupModel model) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.signupEndpoint}');
    
//     debugPrint('Sending request to: $url');
//     debugPrint('Request payload: ${model.toJson()}');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(model.toJson()),
//       );

//       debugPrint('Response status code: ${response.statusCode}');
//       debugPrint('Response body: ${response.body}');

//       final responseData = jsonDecode(response.body);
      
//       // Check the 'result' field for Odoo responses
//       final result = responseData['result'] ?? responseData;
      
//       if (response.statusCode == 200 && result['status'] == 'SUCCESS') {
//         debugPrint('Signup successful - OTP sent to email');
//         return {
//           'success': true,
//           'message': result['message'],
//           'session_id': result['session_id'],
//           'otp_record_id': result['otp_record_id'].toString(),
//         };
//       } else {
//         debugPrint('Signup failed with message: ${result['message']}');
//         return {
//           'success': false,
//           'message': result['message'] ?? 'Signup failed',
//         };
//       }
//     } catch (e) {
//       debugPrint('Exception in registerUser: $e');
//       return {
//         'success': false,
//         'message': 'Network error occurred: $e',
//       };
//     }
//   }

//   // Future<Map<String, dynamic>> verifyOtp(VerifyOtpModel model) async {
//   //   final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.verifyOtpEndpoint}');
    
//   //   debugPrint('Sending OTP verification to: $url');
//   //   debugPrint('OTP verification payload: ${model.toJson()}');

//   //   try {
//   //     final response = await http.post(
//   //       url,
//   //       headers: {'Content-Type': 'application/json'},
//   //       body: jsonEncode(model.toJson()),
//   //     );

//   //     debugPrint('OTP verification response code: ${response.statusCode}');
//   //     debugPrint('OTP verification response body: ${response.body}');

//   //     final responseData = jsonDecode(response.body);
      
//   //     // Check the 'result' field for Odoo responses
//   //     final result = responseData['result'] ?? responseData;

//   //     if (response.statusCode == 200 && result['status'] == 'SUCCESS') {
//   //       debugPrint('OTP verification successful');
//   //       return {
//   //         'success': true,
//   //         'message': result['message'],
//   //         'user_id': result['user_id'],
//   //         'role': result['assigned_role'],
//   //       };
//   //     } else {
//   //       debugPrint('OTP verification failed: ${result['message']}');
//   //       return {
//   //         'success': false,
//   //         'message': result['message'] ?? 'OTP verification failed',
//   //       };
//   //     }
//   //   } catch (e) {
//   //     debugPrint('Exception in verifyOtp: $e');
//   //     return {
//   //       'success': false,
//   //       'message': 'Network error occurred: $e',
//   //     };
//   //   }
//   // }
// //   Future<Map<String, dynamic>> verifyOtp(VerifyOtpModel model) async {
// //   final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.verifyOtpEndpoint}');
  
// //   debugPrint('Sending OTP verification to: $url');
// //   debugPrint('OTP verification payload: ${model.toJson()}');

// //   try {
// //     final response = await http.post(
// //       url,
// //       headers: {'Content-Type': 'application/json'},
// //       body: jsonEncode(model.toJson()),
// //     );

// //     debugPrint('OTP verification response code: ${response.statusCode}');
// //     debugPrint('OTP verification response body: ${response.body}');

// //     final responseData = jsonDecode(response.body);
// //     final result = responseData['result'] ?? responseData;

// //     if (response.statusCode == 200) {
// //       if (result['status'] == 'SUCCESS') {
// //         debugPrint('OTP verification successful');
// //         return {
// //           'success': true,
// //           'message': result['message'],
// //           'user_id': result['user_id'],
// //           'role': result['assigned_role'],
// //         };
// //       } else {
// //         // Handle specific OTP failure cases
// //         String errorMessage = result['message'] ?? 'OTP verification failed';
        
// //         if (errorMessage.contains('Invalid OTP record')) {
// //           errorMessage = 'The OTP session has expired. Please request a new OTP.';
// //         } else if (errorMessage.contains('OTP has expired')) {
// //           errorMessage = 'OTP has expired. Please request a new one.';
// //         } else if (errorMessage.contains('Invalid OTP')) {
// //           errorMessage = 'Incorrect OTP entered. Please try again.';
// //         }

// //         debugPrint('OTP verification failed: $errorMessage');
// //         return {
// //           'success': false,
// //           'message': errorMessage,
// //         };
// //       }
// //     } else {
// //       debugPrint('Server error during OTP verification');
// //       return {
// //         'success': false,
// //         'message': 'Server error. Please try again later.',
// //       };
// //     }
// //   } catch (e) {
// //     debugPrint('Exception in verifyOtp: $e');
// //     return {
// //       'success': false,
// //       'message': 'Network error occurred. Please check your connection.',
// //     };
// //   }
// // }
// Future<Map<String, dynamic>> verifyOtp(VerifyOtpModel model) async {
//   final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.verifyOtpEndpoint}');
  
//   debugPrint('Sending OTP verification to: $url');
//   debugPrint('OTP verification payload: ${model.toJson()}');

//   try {
//     final response = await http.post(
//       url,
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode(model.toJson()),
//     );

//     debugPrint('OTP verification response code: ${response.statusCode}');
//     debugPrint('OTP verification response body: ${response.body}');

//     final responseData = jsonDecode(response.body);
//     final result = responseData['result'] ?? responseData;

//     if (response.statusCode == 200) {
//       if (result['status'] == 'SUCCESS') {
//         return {

//           'success': true,
//           'message': result['message'],
//           'user_id': result['user_id'],
//           'role': result['assigned_role'],
//         };
//       } else {
//         // More specific error handling
//         String errorMessage = result['message'] ?? 'OTP verification failed';
        
//         if (errorMessage.toLowerCase().contains('invalid otp record')) {
//           errorMessage = 'The OTP session has expired. Please request a new OTP.';
//         } else if (errorMessage.toLowerCase().contains('expired')) {
//           errorMessage = 'OTP has expired. Please request a new one.';
//         } else if (errorMessage.toLowerCase().contains('invalid otp')) {
//           errorMessage = 'Incorrect OTP entered. Please try again.';
//         }

//         return {
//           'success': false,
//           'message': errorMessage,
//         };
//       }
//     } else {
//       return {
//         'success': false,
//         'message': 'Server error occurred (${response.statusCode})',
//       };
//     }
//   } catch (e) {
//     debugPrint('Exception in verifyOtp: $e');
//     return {
//       'success': false,
//       'message': 'Network error occurred. Please check your connection.',
//     };
//   }
// }
// }

