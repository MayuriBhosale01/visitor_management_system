//Code is working otp send and verified Id also getting,resend otp also working
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/checkin_model.dart';

class CheckInService {
  static get otp => null;

  // Helper method to build full URL
  static String _buildUrl(String endpoint) => '${AppConstants.baseUrl}$endpoint';

  // Get all visitors for dropdown
  static Future<List<Visitor>> getVisitors() async {
    final url = _buildUrl(AppConstants.getVisitorsUrl);
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      debugPrint('Visitor API Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'success' && data['visitors'] is List) {
          return (data['visitors'] as List)
              .map((visitorJson) => Visitor.fromJson(visitorJson))
              .where((visitor) => visitor.id != -1) // Filter out invalid visitors
              .toList();
        } else {
          throw Exception(data['message'] ?? 'Invalid visitors data format');
        }
      } else {
        throw Exception('Failed to load visitors: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timed out while fetching visitors');
    } catch (e) {
      debugPrint('Error fetching visitors: $e');
      throw Exception('Failed to load visitors: ${e.toString()}');
    }
  }

  // Get all employees for dropdown
  static Future<List<Employee>> getEmployees() async {
  final url = _buildUrl(AppConstants.getEmployeesUrl);
  try {
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer YOUR_ACCESS_TOKEN', // Add this
          },
    ).timeout(const Duration(seconds: 30));
     if (response.body.trim().startsWith('<!DOCTYPE html>')) {
      throw Exception('Authentication required');
    }
    debugPrint('Employee API Raw Response: ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (data['status'] == 'success' && data['data'] is List) {
        final List<dynamic> employeeList = data['data'];
        return employeeList.map((empJson) {
          try {
            return Employee.fromJson(empJson);
          } catch (e) {
            debugPrint('Error parsing employee: $e\nData: $empJson');
            return Employee(
              id: -1,
              name: 'Invalid Employee',
              email: 'error@example.com',
              jobTitle: 'Error',
              department: 'Error Department',
            );
          }
        }).where((emp) => emp.id != -1).toList();
      } else {
        throw Exception(data['message'] ?? 'Unexpected API response format');
      }
    } else {
      throw Exception('Failed to load employees. Status code: ${response.statusCode}');
    }
  } on TimeoutException {
    throw Exception('Request timed out');
  } catch (e) {
    debugPrint('Error fetching employees: ${e.toString()}');
    throw Exception('Failed to load employees: ${e.toString()}');
  }
}

  // Get all rooms for dropdown
  static Future<List<Room>> getRooms() async {
    final url = _buildUrl(AppConstants.getRoomsUrl);
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      debugPrint('Room API Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'success' && (data['rooms'] is List || data['data'] is List)) {
          final roomList = data['rooms'] ?? data['data'];
          return (roomList as List)
              .map((roomJson) => Room.fromJson(roomJson))
              .where((room) => room.id != -1) // Filter out invalid rooms
              .toList();
        } else {
          throw Exception(data['message'] ?? 'Invalid rooms data format');
        }
      } else {
        throw Exception('Failed to load rooms: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timed out while fetching rooms');
    } catch (e) {
      debugPrint('Error fetching rooms: $e');
      throw Exception('Failed to load rooms: ${e.toString()}');
    }
  }

static Future<ApiResponse> submitCheckIn(CheckInData data) async {
  final url = _buildUrl(AppConstants.checkInUrl);
  try {
    debugPrint('Submitting check-in data: ${json.encode(data.toJson())}');
    
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data.toJson()),
    ).timeout(const Duration(seconds: 30));

    debugPrint('Check-in API Raw Response: ${response.body}');

    // First check if response is valid JSON
    final responseData = json.decode(response.body);
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      // Enhanced parsing with multiple fallbacks
      int? entryId;
      String? otp;

      // Try multiple possible response formats
      if (responseData['visitor_entry_id'] != null) {
        entryId = int.tryParse(responseData['visitor_entry_id'].toString());
      } else if (responseData['entry_id'] != null) {
        entryId = int.tryParse(responseData['entry_id'].toString());
      } else if (responseData['id'] != null) {
        entryId = int.tryParse(responseData['id'].toString());
      }

      // Similarly for OTP
      otp = responseData['otp']?.toString() ?? 
            responseData['otp_code']?.toString() ?? 
            responseData['otp_number']?.toString();

      debugPrint('Parsed visitor_entry_id: $entryId');
      debugPrint('Parsed OTP: $otp');

      if (entryId == null) {
        throw Exception('No valid visitor entry ID found in response. Response: ${response.body}');
      }

      return ApiResponse(
        success: true,
        message: responseData['message'] ?? 'Check-in successful',
        data: {
          'visitor_entry_id': entryId,
          'otp': otp,
        },
      );
    } else {
      throw Exception('Check-in failed with status: ${response.statusCode}. Message: ${responseData['message'] ?? 'No error message'}');
    }
  } on FormatException catch (e) {
    debugPrint('JSON parsing error: $e');
    throw Exception('Invalid server response format');
  } on TimeoutException {
    throw Exception('Request timed out');
  } catch (e) {
    debugPrint('Error submitting check-in: $e');
    rethrow;
  }
}

  static Future<ApiResponse> verifyOtp(int visitorEntryId, String otp) async {
    final url = _buildUrl(AppConstants.verifyOtpUrl);
    try {
      debugPrint('Verifying OTP for entry: $visitorEntryId');
      
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'visitor_entry_id': visitorEntryId,
          'otp_entered': otp,
        }),
      ).timeout(const Duration(seconds: 30));

      debugPrint('OTP Verification Response: ${response.statusCode} - ${response.body}');

      final responseData = json.decode(response.body);
      return ApiResponse(
        success: responseData['status'] == 'success',
        message: responseData['message'] ?? 'OTP verification completed',
      );
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
      rethrow;
    }
  }

static Future<ApiResponse> resendOtp(int visitorEntryId) async {
  final url = _buildUrl(AppConstants.resendOtpUrl);
  try {
    debugPrint('🔄 [Resend OTP] Starting resend OTP process for visitorEntryId: $visitorEntryId');
    debugPrint('🌐 [Resend OTP] Calling endpoint: $url');
    
    final payload = json.encode({'visitor_entry_id': visitorEntryId});
    debugPrint('📦 [Resend OTP] Request payload: $payload');

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        // Add any required authentication headers here
        // 'Authorization': 'Bearer $yourToken',
      },
      body: payload,
    ).timeout(const Duration(seconds: 30));

    debugPrint('✅ [Resend OTP] Response received - Status: ${response.statusCode}');
    debugPrint('📩 [Resend OTP] Response body: ${response.body}');

    // Check if response is HTML (indicating auth issue)
    if (response.body.trim().startsWith('<!DOCTYPE html>')) {
      debugPrint('🔒 [Resend OTP] Authentication required - received HTML login page');
      throw Exception('Authentication required. Please login again.');
    }

    final responseData = json.decode(response.body);
    debugPrint('🔍 [Resend OTP] Parsed response data: $responseData');

    if (response.statusCode == 200) {
      if (responseData['status'] == 'SUCCESS' || responseData['status'] == 'success') {
        debugPrint('🎉 [Resend OTP] OTP resent successfully');
        return ApiResponse(
          success: true,
          message: responseData['message'] ?? 'OTP resent successfully',
          data: {
            'otp': responseData['otp'], // For development/testing
          },
        );
      } else {
        debugPrint('❌ [Resend OTP] API returned failure status');
        return ApiResponse(
          success: false,
          message: responseData['message'] ?? 'Failed to resend OTP',
        );
      }
    } else {
      debugPrint('⚠️ [Resend OTP] Non-200 status code received');
      throw Exception(responseData['message'] ?? 'Failed to resend OTP. Status code: ${response.statusCode}');
    }
  } on FormatException catch (e) {
    debugPrint('📄 [Resend OTP] JSON parsing error: $e');
    throw Exception('Invalid server response format');
  } on TimeoutException {
    debugPrint('⏱️ [Resend OTP] Request timed out');
    throw Exception('Request timed out while resending OTP');
  } catch (e) {
    debugPrint('❗ [Resend OTP] Error: ${e.toString()}');
    throw Exception('Failed to resend OTP: ${e.toString()}');
  }
}

}















// //Code is working otp send and verified Id also getting
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/checkin_model.dart';

// class CheckInService {
//   static get otp => null;

//   // Helper method to build full URL
//   static String _buildUrl(String endpoint) => '${AppConstants.baseUrl}$endpoint';

//   // Get all visitors for dropdown
//   static Future<List<Visitor>> getVisitors() async {
//     final url = _buildUrl(AppConstants.getVisitorsUrl);
//     try {
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 30));

//       debugPrint('Visitor API Response: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
        
//         if (data['status'] == 'success' && data['visitors'] is List) {
//           return (data['visitors'] as List)
//               .map((visitorJson) => Visitor.fromJson(visitorJson))
//               .where((visitor) => visitor.id != -1) // Filter out invalid visitors
//               .toList();
//         } else {
//           throw Exception(data['message'] ?? 'Invalid visitors data format');
//         }
//       } else {
//         throw Exception('Failed to load visitors: ${response.statusCode}');
//       }
//     } on TimeoutException {
//       throw Exception('Request timed out while fetching visitors');
//     } catch (e) {
//       debugPrint('Error fetching visitors: $e');
//       throw Exception('Failed to load visitors: ${e.toString()}');
//     }
//   }

//   // Get all employees for dropdown
//   static Future<List<Employee>> getEmployees() async {
//   final url = _buildUrl(AppConstants.getEmployeesUrl);
//   try {
//     final response = await http.get(
//       Uri.parse(url),
//       headers: {
//         'Accept': 'application/json',
//         'Authorization': 'Bearer YOUR_ACCESS_TOKEN', // Add this
//           },
//     ).timeout(const Duration(seconds: 30));
//      if (response.body.trim().startsWith('<!DOCTYPE html>')) {
//       throw Exception('Authentication required');
//     }
//     debugPrint('Employee API Raw Response: ${response.body}');

//     if (response.statusCode == 200) {
//       final Map<String, dynamic> data = json.decode(response.body);
      
//       if (data['status'] == 'success' && data['data'] is List) {
//         final List<dynamic> employeeList = data['data'];
//         return employeeList.map((empJson) {
//           try {
//             return Employee.fromJson(empJson);
//           } catch (e) {
//             debugPrint('Error parsing employee: $e\nData: $empJson');
//             return Employee(
//               id: -1,
//               name: 'Invalid Employee',
//               email: 'error@example.com',
//               jobTitle: 'Error',
//               department: 'Error Department',
//             );
//           }
//         }).where((emp) => emp.id != -1).toList();
//       } else {
//         throw Exception(data['message'] ?? 'Unexpected API response format');
//       }
//     } else {
//       throw Exception('Failed to load employees. Status code: ${response.statusCode}');
//     }
//   } on TimeoutException {
//     throw Exception('Request timed out');
//   } catch (e) {
//     debugPrint('Error fetching employees: ${e.toString()}');
//     throw Exception('Failed to load employees: ${e.toString()}');
//   }
// }

//   // Get all rooms for dropdown
//   static Future<List<Room>> getRooms() async {
//     final url = _buildUrl(AppConstants.getRoomsUrl);
//     try {
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 30));

//       debugPrint('Room API Response: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
        
//         if (data['status'] == 'success' && (data['rooms'] is List || data['data'] is List)) {
//           final roomList = data['rooms'] ?? data['data'];
//           return (roomList as List)
//               .map((roomJson) => Room.fromJson(roomJson))
//               .where((room) => room.id != -1) // Filter out invalid rooms
//               .toList();
//         } else {
//           throw Exception(data['message'] ?? 'Invalid rooms data format');
//         }
//       } else {
//         throw Exception('Failed to load rooms: ${response.statusCode}');
//       }
//     } on TimeoutException {
//       throw Exception('Request timed out while fetching rooms');
//     } catch (e) {
//       debugPrint('Error fetching rooms: $e');
//       throw Exception('Failed to load rooms: ${e.toString()}');
//     }
//   }

// static Future<ApiResponse> submitCheckIn(CheckInData data) async {
//   final url = _buildUrl(AppConstants.checkInUrl);
//   try {
//     debugPrint('Submitting check-in data: ${json.encode(data.toJson())}');
    
//     final response = await http.post(
//       Uri.parse(url),
//       headers: {'Content-Type': 'application/json'},
//       body: json.encode(data.toJson()),
//     ).timeout(const Duration(seconds: 30));

//     debugPrint('Check-in API Raw Response: ${response.body}');

//     // First check if response is valid JSON
//     final responseData = json.decode(response.body);
    
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       // Enhanced parsing with multiple fallbacks
//       int? entryId;
//       String? otp;

//       // Try multiple possible response formats
//       if (responseData['visitor_entry_id'] != null) {
//         entryId = int.tryParse(responseData['visitor_entry_id'].toString());
//       } else if (responseData['entry_id'] != null) {
//         entryId = int.tryParse(responseData['entry_id'].toString());
//       } else if (responseData['id'] != null) {
//         entryId = int.tryParse(responseData['id'].toString());
//       }

//       // Similarly for OTP
//       otp = responseData['otp']?.toString() ?? 
//             responseData['otp_code']?.toString() ?? 
//             responseData['otp_number']?.toString();

//       debugPrint('Parsed visitor_entry_id: $entryId');
//       debugPrint('Parsed OTP: $otp');

//       if (entryId == null) {
//         throw Exception('No valid visitor entry ID found in response. Response: ${response.body}');
//       }

//       return ApiResponse(
//         success: true,
//         message: responseData['message'] ?? 'Check-in successful',
//         data: {
//           'visitor_entry_id': entryId,
//           'otp': otp,
//         },
//       );
//     } else {
//       throw Exception('Check-in failed with status: ${response.statusCode}. Message: ${responseData['message'] ?? 'No error message'}');
//     }
//   } on FormatException catch (e) {
//     debugPrint('JSON parsing error: $e');
//     throw Exception('Invalid server response format');
//   } on TimeoutException {
//     throw Exception('Request timed out');
//   } catch (e) {
//     debugPrint('Error submitting check-in: $e');
//     rethrow;
//   }
// }

//   static Future<ApiResponse> verifyOtp(int visitorEntryId, String otp) async {
//     final url = _buildUrl(AppConstants.verifyOtpUrl);
//     try {
//       debugPrint('Verifying OTP for entry: $visitorEntryId');
      
//       final response = await http.post(
//         Uri.parse(url),
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode({
//           'visitor_entry_id': visitorEntryId,
//           'otp_entered': otp,
//         }),
//       ).timeout(const Duration(seconds: 30));

//       debugPrint('OTP Verification Response: ${response.statusCode} - ${response.body}');

//       final responseData = json.decode(response.body);
//       return ApiResponse(
//         success: responseData['status'] == 'success',
//         message: responseData['message'] ?? 'OTP verification completed',
//       );
//     } on TimeoutException {
//       throw Exception('Request timed out');
//     } catch (e) {
//       debugPrint('Error verifying OTP: $e');
//       rethrow;
//     }
//   }

//   // Add this to CheckInService class in checkin_service.dart
// static Future<ApiResponse> resendOtp(int visitorEntryId) async {
//   final url = _buildUrl(AppConstants.resendOtpUrl);
//   try {
//     debugPrint('Resending OTP for visitor entry: $visitorEntryId');
    
//     final response = await http.post(
//       Uri.parse(url),
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//       body: json.encode({'visitor_entry_id': visitorEntryId}),
//     ).timeout(const Duration(seconds: 30));

//     debugPrint('Resend OTP Response: ${response.statusCode}');

//     if (response.statusCode == 200) {
//       return ApiResponse.fromJson(json.decode(response.body));
//     } else {
//       final errorData = json.decode(response.body);
//       throw Exception(errorData['message'] ?? 'Failed to resend OTP: ${response.statusCode}');
//     }
//   } on TimeoutException {
//     throw Exception('Request timed out while resending OTP');
//   } catch (e) {
//     debugPrint('Error resending OTP: $e');
//     throw Exception('Failed to resend OTP: ${e.toString()}');
//   }
// }

// }


