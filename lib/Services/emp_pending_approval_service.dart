

// // All data properly fetching whenever data is Created,working approve/reject button added
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';

class EmpPendingApprovalService {
  final Duration apiTimeout = const Duration(seconds: 30);

  Future<bool> _checkInternet() async {
    try {
      debugPrint('Checking internet connection...');
      final result = await InternetAddress.lookup('google.com');
      final isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      debugPrint('Internet connection available: $isConnected');
      return isConnected;
    } on SocketException catch (e) {
      debugPrint('No internet connection: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> fetchVisitorDetails(int visitorEntryId) async {
    debugPrint('Starting fetchVisitorDetails for ID: $visitorEntryId');
    
    if (!await _checkInternet()) {
      debugPrint('No internet, aborting fetchVisitorDetails');
      return {'success': false, 'message': 'No internet connection'};
    }

    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getVisitorDetailsUrl}');
    debugPrint('API Request URL: $url');
    debugPrint('Request payload: {"visitor_entry_id": $visitorEntryId}');

    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'visitor_entry_id': visitorEntryId,
        }),
      ).timeout(const Duration(seconds: 15));

      stopwatch.stop();
      debugPrint('API call completed in ${stopwatch.elapsedMilliseconds}ms');
      debugPrint('API Response Status: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Decoded response data: $data');
        
        if (data['status'] == 'success') {
          debugPrint('Successfully fetched visitor details');
          return {
            'success': true,
            'data': data['entry'],
          };
        } else {
          debugPrint('API returned error status: ${data['message']}');
          return {
            'success': false,
            'message': data['message'] ?? 'Unknown API error',
          };
        }
      } else {
        debugPrint('Server returned error status code: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Server returned ${response.statusCode}',
          'statusCode': response.statusCode,
        };
      }
    } on TimeoutException {
      debugPrint('Request timed out');
      return {'success': false, 'message': 'Request timed out'};
    } catch (e) {
      debugPrint('Error in fetchVisitorDetails: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> approveVisitor(int visitorEntryId) async {
    debugPrint('Starting approveVisitor for ID: $visitorEntryId');
    
    if (!await _checkInternet()) {
      debugPrint('No internet, aborting approveVisitor');
      return {'success': false, 'message': 'No internet connection'};
    }

    final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/approve');
    debugPrint('Approval API URL: $url');
    debugPrint('Request payload: {"visitor_entry_id": $visitorEntryId}');

    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'visitor_entry_id': visitorEntryId,
        }),
      ).timeout(apiTimeout);

      stopwatch.stop();
      debugPrint('Approval API call completed in ${stopwatch.elapsedMilliseconds}ms');
      debugPrint('Approval Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Decoded approval response: $data');
        
        if (data['status'] == 'success') {
          debugPrint('Visitor approved successfully');
          return {
            'success': true,
            'message': data['message'] ?? 'Visitor approved successfully',
          };
        } else {
          debugPrint('Approval failed: ${data['message']}');
          return {
            'success': false,
            'message': data['message'] ?? 'Approval failed',
          };
        }
      } else {
        debugPrint('Server error during approval: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
          'statusCode': response.statusCode,
        };
      }
    } on TimeoutException {
      debugPrint('Approval request timed out');
      return {'success': false, 'message': 'Request timed out'};
    } catch (e) {
      debugPrint('Error in approveVisitor: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> rejectVisitor(int visitorEntryId) async {
    debugPrint('Starting rejectVisitor for ID: $visitorEntryId');
    
    if (!await _checkInternet()) {
      debugPrint('No internet, aborting rejectVisitor');
      return {'success': false, 'message': 'No internet connection'};
    }

    final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/reject');
    debugPrint('Rejection API URL: $url');
    debugPrint('Request payload: {"visitor_entry_id": $visitorEntryId}');

    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'visitor_entry_id': visitorEntryId,
        }),
      ).timeout(apiTimeout);

      stopwatch.stop();
      debugPrint('Rejection API call completed in ${stopwatch.elapsedMilliseconds}ms');
      debugPrint('Rejection Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Decoded rejection response: $data');
        
        if (data['status'] == 'success') {
          debugPrint('Visitor rejected successfully');
          return {
            'success': true,
            'message': data['message'] ?? 'Visitor rejected successfully',
          };
        } else {
          debugPrint('Rejection failed: ${data['message']}');
          return {
            'success': false,
            'message': data['message'] ?? 'Rejection failed',
          };
        }
      } else {
        debugPrint('Server error during rejection: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
          'statusCode': response.statusCode,
        };
      }
    } on TimeoutException {
      debugPrint('Rejection request timed out');
      return {'success': false, 'message': 'Request timed out'};
    } catch (e) {
      debugPrint('Error in rejectVisitor: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<List<VisitorEntry>> fetchPendingApprovals() async {
  debugPrint('Starting fetchPendingApprovals');
  
  // Check internet connection first
  if (!await _checkInternet()) {
    debugPrint('No internet connection available');
    throw Exception('No internet connection');
  }

  final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
  debugPrint('API URL: $url');

  try {
    final stopwatch = Stopwatch()..start();
    debugPrint('Making API request...');
    
    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    ).timeout(apiTimeout);

    stopwatch.stop();
    debugPrint('API call completed in ${stopwatch.elapsedMilliseconds}ms');
    debugPrint('Response status: ${response.statusCode}');
    debugPrint('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint('Decoded response data: $data');
      
      if (data['status'] == 'success') {
        final entries = (data['entries'] as List)
            .map((item) {
              debugPrint('Processing raw entry: $item');
              return VisitorEntry.fromJson(item);
            })
            .where((entry) {
              final isPending = entry.status.toLowerCase() != 'approved';
              debugPrint('Entry ${entry.visitorEntryId} - Status: ${entry.status}, Include: $isPending');
              return isPending;
            })
            .toList();
        
        debugPrint('Filtered ${entries.length} pending approvals');
        if (entries.isNotEmpty) {
          debugPrint('First pending entry: ${entries.first.toJson()}');
        } else {
          debugPrint('No pending approvals found after filtering');
        }
        
        return entries;
      } else {
        debugPrint('API returned error status: ${data['message']}');
        throw Exception(data['message'] ?? 'Failed to fetch approvals');
      }
    } else {
      debugPrint('Server error: ${response.statusCode}');
      throw Exception('Server error: ${response.statusCode}');
    }
  } on TimeoutException catch (e) {
    debugPrint('Request timed out: $e');
    throw Exception('Request timed out');
  } on http.ClientException catch (e) {
    debugPrint('Client exception: $e');
    throw Exception('Network error: ${e.message}');
  } on FormatException catch (e) {
    debugPrint('JSON format exception: $e');
    throw Exception('Invalid data format');
  } catch (e) {
    debugPrint('Unexpected error: $e');
    debugPrint('Stack trace: ${e is Error ? e.stackTrace : ''}');
    throw Exception('Failed to fetch approvals: ${e.toString()}');
  }
  }
  
  //print method
Future<Map<String, dynamic>> printVisitorPass(int visitorEntryId) async {
  debugPrint('Starting printVisitorPass for ID: $visitorEntryId');
  
  if (!await _checkInternet()) {
    debugPrint('No internet, aborting printVisitorPass');
    return {'success': false, 'message': 'No internet connection'};
  }

  final url = Uri.parse('${AppConstants.baseUrl}/api/visitor-entry/print');
  debugPrint('Print API URL: $url');
  
  final requestBody = jsonEncode({
    'record_id': visitorEntryId,
  });
  
  debugPrint('Request Body: $requestBody');
  debugPrint('Request Headers: {Content-Type: application/json}');

  try {
    final stopwatch = Stopwatch()..start();
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json', // Explicitly accept JSON
      },
      body: requestBody,
    ).timeout(apiTimeout);

    stopwatch.stop();
    debugPrint('Print API call completed in ${stopwatch.elapsedMilliseconds}ms');
    debugPrint('Print Response Status: ${response.statusCode}');
    debugPrint('Print Response Headers: ${response.headers}');
    
    // Log first 500 characters to see what we're getting
    final responsePreview = response.body.length > 500 
        ? response.body.substring(0, 500) + "..." 
        : response.body;
    debugPrint('Print Response Body: $responsePreview');

    // Check if response is HTML (error page)
    final contentType = response.headers['content-type']?.toLowerCase() ?? '';
    if (contentType.contains('html')) {
      debugPrint('Server returned HTML instead of JSON - likely an error page');
      // Extract error message from HTML if possible
      final errorMatch = RegExp(r'<title[^>]*>(.*?)</title>', caseSensitive: false).firstMatch(response.body);
      final errorMessage = errorMatch != null ? errorMatch.group(1) : 'Server template error';
      
      return {
        'success': false,
        'message': 'Server error: $errorMessage',
        'statusCode': response.statusCode,
        'isHtmlError': true,
      };
    }

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        debugPrint('Decoded print response: $data');
        
        if (data['status'] == 'SUCCESS') {
          debugPrint('PDF generated successfully');
          return {
            'success': true,
            'message': data['message'] ?? 'PDF generated successfully',
            'pdfBase64': data['pdf_base64'],
            'visitNo': data['visit_no'],
          };
        } else {
          debugPrint('Print failed: ${data['message']}');
          return {
            'success': false,
            'message': data['message'] ?? 'Print failed',
          };
        }
      } on FormatException catch (e) {
        debugPrint('JSON decode error: $e');
        debugPrint('Raw response that failed to parse: ${response.body}');
        return {
          'success': false,
          'message': 'Invalid JSON response from server',
          'rawResponse': response.body,
        };
      }
    } else {
      debugPrint('Server error during print: ${response.statusCode}');
      return {
        'success': false,
        'message': 'Server error: ${response.statusCode}',
        'statusCode': response.statusCode,
      };
    }
  } on TimeoutException {
    debugPrint('Print request timed out');
    return {'success': false, 'message': 'Request timed out'};
  } catch (e) {
    debugPrint('Error in printVisitorPass: $e');
    debugPrint('Stack trace: ${StackTrace.current}');
    return {'success': false, 'message': 'Error: ${e.toString()}'};
  }
}
}



























// // // All data properly fetching whenever data is Created,working approve/reject button added
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';

// class EmpPendingApprovalService {
//   final Duration apiTimeout = const Duration(seconds: 30);

//   Future<bool> _checkInternet() async {
//     try {
//       debugPrint('Checking internet connection...');
//       final result = await InternetAddress.lookup('google.com');
//       final isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//       debugPrint('Internet connection available: $isConnected');
//       return isConnected;
//     } on SocketException catch (e) {
//       debugPrint('No internet connection: $e');
//       return false;
//     }
//   }

//   Future<Map<String, dynamic>> fetchVisitorDetails(int visitorEntryId) async {
//     debugPrint('Starting fetchVisitorDetails for ID: $visitorEntryId');
    
//     if (!await _checkInternet()) {
//       debugPrint('No internet, aborting fetchVisitorDetails');
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getVisitorDetailsUrl}');
//     debugPrint('API Request URL: $url');
//     debugPrint('Request payload: {"visitor_entry_id": $visitorEntryId}');

//     try {
//       final stopwatch = Stopwatch()..start();
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(const Duration(seconds: 15));

//       stopwatch.stop();
//       debugPrint('API call completed in ${stopwatch.elapsedMilliseconds}ms');
//       debugPrint('API Response Status: ${response.statusCode}');
//       debugPrint('API Response Body: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         debugPrint('Decoded response data: $data');
        
//         if (data['status'] == 'success') {
//           debugPrint('Successfully fetched visitor details');
//           return {
//             'success': true,
//             'data': data['entry'],
//           };
//         } else {
//           debugPrint('API returned error status: ${data['message']}');
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Unknown API error',
//           };
//         }
//       } else {
//         debugPrint('Server returned error status code: ${response.statusCode}');
//         return {
//           'success': false,
//           'message': 'Server returned ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       debugPrint('Request timed out');
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       debugPrint('Error in fetchVisitorDetails: $e');
//       debugPrint('Stack trace: ${StackTrace.current}');
//       return {'success': false, 'message': 'Network error: ${e.toString()}'};
//     }
//   }

//   Future<Map<String, dynamic>> approveVisitor(int visitorEntryId) async {
//     debugPrint('Starting approveVisitor for ID: $visitorEntryId');
    
//     if (!await _checkInternet()) {
//       debugPrint('No internet, aborting approveVisitor');
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/approve');
//     debugPrint('Approval API URL: $url');
//     debugPrint('Request payload: {"visitor_entry_id": $visitorEntryId}');

//     try {
//       final stopwatch = Stopwatch()..start();
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(apiTimeout);

//       stopwatch.stop();
//       debugPrint('Approval API call completed in ${stopwatch.elapsedMilliseconds}ms');
//       debugPrint('Approval Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         debugPrint('Decoded approval response: $data');
        
//         if (data['status'] == 'success') {
//           debugPrint('Visitor approved successfully');
//           return {
//             'success': true,
//             'message': data['message'] ?? 'Visitor approved successfully',
//           };
//         } else {
//           debugPrint('Approval failed: ${data['message']}');
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Approval failed',
//           };
//         }
//       } else {
//         debugPrint('Server error during approval: ${response.statusCode}');
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       debugPrint('Approval request timed out');
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       debugPrint('Error in approveVisitor: $e');
//       debugPrint('Stack trace: ${StackTrace.current}');
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<Map<String, dynamic>> rejectVisitor(int visitorEntryId) async {
//     debugPrint('Starting rejectVisitor for ID: $visitorEntryId');
    
//     if (!await _checkInternet()) {
//       debugPrint('No internet, aborting rejectVisitor');
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/reject');
//     debugPrint('Rejection API URL: $url');
//     debugPrint('Request payload: {"visitor_entry_id": $visitorEntryId}');

//     try {
//       final stopwatch = Stopwatch()..start();
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(apiTimeout);

//       stopwatch.stop();
//       debugPrint('Rejection API call completed in ${stopwatch.elapsedMilliseconds}ms');
//       debugPrint('Rejection Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         debugPrint('Decoded rejection response: $data');
        
//         if (data['status'] == 'success') {
//           debugPrint('Visitor rejected successfully');
//           return {
//             'success': true,
//             'message': data['message'] ?? 'Visitor rejected successfully',
//           };
//         } else {
//           debugPrint('Rejection failed: ${data['message']}');
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Rejection failed',
//           };
//         }
//       } else {
//         debugPrint('Server error during rejection: ${response.statusCode}');
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       debugPrint('Rejection request timed out');
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       debugPrint('Error in rejectVisitor: $e');
//       debugPrint('Stack trace: ${StackTrace.current}');
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<List<VisitorEntry>> fetchPendingApprovals() async {
//   debugPrint('Starting fetchPendingApprovals');
  
//   // Check internet connection first
//   if (!await _checkInternet()) {
//     debugPrint('No internet connection available');
//     throw Exception('No internet connection');
//   }

//   final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
//   debugPrint('API URL: $url');

//   try {
//     final stopwatch = Stopwatch()..start();
//     debugPrint('Making API request...');
    
//     final response = await http.get(
//       url,
//       headers: {'Accept': 'application/json'},
//     ).timeout(apiTimeout);

//     stopwatch.stop();
//     debugPrint('API call completed in ${stopwatch.elapsedMilliseconds}ms');
//     debugPrint('Response status: ${response.statusCode}');
//     debugPrint('Response body: ${response.body}');

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       debugPrint('Decoded response data: $data');
      
//       if (data['status'] == 'success') {
//         final entries = (data['entries'] as List)
//             .map((item) {
//               debugPrint('Processing raw entry: $item');
//               return VisitorEntry.fromJson(item);
//             })
//             .where((entry) {
//               final isPending = entry.status.toLowerCase() != 'approved';
//               debugPrint('Entry ${entry.visitorEntryId} - Status: ${entry.status}, Include: $isPending');
//               return isPending;
//             })
//             .toList();
        
//         debugPrint('Filtered ${entries.length} pending approvals');
//         if (entries.isNotEmpty) {
//           debugPrint('First pending entry: ${entries.first.toJson()}');
//         } else {
//           debugPrint('No pending approvals found after filtering');
//         }
        
//         return entries;
//       } else {
//         debugPrint('API returned error status: ${data['message']}');
//         throw Exception(data['message'] ?? 'Failed to fetch approvals');
//       }
//     } else {
//       debugPrint('Server error: ${response.statusCode}');
//       throw Exception('Server error: ${response.statusCode}');
//     }
//   } on TimeoutException catch (e) {
//     debugPrint('Request timed out: $e');
//     throw Exception('Request timed out');
//   } on http.ClientException catch (e) {
//     debugPrint('Client exception: $e');
//     throw Exception('Network error: ${e.message}');
//   } on FormatException catch (e) {
//     debugPrint('JSON format exception: $e');
//     throw Exception('Invalid data format');
//   } catch (e) {
//     debugPrint('Unexpected error: $e');
//     debugPrint('Stack trace: ${e is Error ? e.stackTrace : ''}');
//     throw Exception('Failed to fetch approvals: ${e.toString()}');
//   }
// }
// }












// //working approve/reject button added
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';

// class EmpPendingApprovalService {
//   final Duration apiTimeout = const Duration(seconds: 30);

//   Future<bool> _checkInternet() async {
//     try {
//       final result = await InternetAddress.lookup('google.com');
//       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//     } on SocketException catch (_) {
//       return false;
//     }
//   }

//   Future<Map<String, dynamic>> fetchVisitorDetails(int visitorEntryId) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getVisitorDetailsUrl}');
//     debugPrint('API Request URL: $url');

//     try {
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(const Duration(seconds: 15));

//       debugPrint('API Response Status: ${response.statusCode}');
//       debugPrint('API Response Body: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return {
//             'success': true,
//             'data': data['entry'],
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Unknown API error',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server returned ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       debugPrint('Error in fetchVisitorDetails: $e');
//       return {'success': false, 'message': 'Network error: ${e.toString()}'};
//     }
//   }

//   Future<Map<String, dynamic>> approveVisitor(int visitorEntryId) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/approve');
//     debugPrint('Approving visitor with ID: $visitorEntryId');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(apiTimeout);

//       debugPrint('Approval Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return {
//             'success': true,
//             'message': data['message'] ?? 'Visitor approved successfully',
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Approval failed',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<Map<String, dynamic>> rejectVisitor(int visitorEntryId) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/reject');
//     debugPrint('Rejecting visitor with ID: $visitorEntryId');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(apiTimeout);

//       debugPrint('Rejection Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return {
//             'success': true,
//             'message': data['message'] ?? 'Visitor rejected successfully',
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Rejection failed',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<List<VisitorEntry>> fetchPendingApprovals() async {
//     if (!await _checkInternet()) {
//       throw Exception('No internet connection');
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
//     debugPrint('Fetching pending approvals from: $url');

//     try {
//       final response = await http.get(
//         url,
//         headers: {'Accept': 'application/json'},
//       ).timeout(apiTimeout);

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return (data['entries'] as List)
//               .map((item) => VisitorEntry.fromJson(item))
//               .where((entry) => entry.status.toLowerCase() == 'draft')
//               .toList();
//         } else {
//           throw Exception(data['message'] ?? 'Failed to fetch approvals');
//         }
//       } else {
//         throw Exception('Server error: ${response.statusCode}');
//       }
//     } on TimeoutException {
//       throw Exception('Request timed out');
//     } catch (e) {
//       throw Exception('Failed to fetch approvals: ${e.toString()}');
//     }
//   }
// }







// //working approve/reject button added
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';

// class EmpPendingApprovalService {
//   final Duration apiTimeout = const Duration(seconds: 30);

//   Future<bool> _checkInternet() async {
//     try {
//       final result = await InternetAddress.lookup('google.com');
//       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//     } on SocketException catch (_) {
//       return false;
//     }
//   }

//   Future<Map<String, dynamic>> fetchVisitorDetails(int visitorEntryId) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getVisitorDetailsUrl}');
//     debugPrint('API Request URL: $url');

//     try {
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(const Duration(seconds: 15));

//       debugPrint('API Response Status: ${response.statusCode}');
//       debugPrint('API Response Body: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return {
//             'success': true,
//             'data': data['entry'],
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Unknown API error',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server returned ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       debugPrint('Error in fetchVisitorDetails: $e');
//       return {'success': false, 'message': 'Network error: ${e.toString()}'};
//     }
//   }

//   Future<Map<String, dynamic>> approveVisitor(int visitorEntryId) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/approve');
//     debugPrint('Approving visitor with ID: $visitorEntryId');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(apiTimeout);

//       debugPrint('Approval Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return {
//             'success': true,
//             'message': data['message'] ?? 'Visitor approved successfully',
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Approval failed',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<Map<String, dynamic>> rejectVisitor(int visitorEntryId) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}/visitor-entry/reject');
//     debugPrint('Rejecting visitor with ID: $visitorEntryId');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       ).timeout(apiTimeout);

//       debugPrint('Rejection Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return {
//             'success': true,
//             'message': data['message'] ?? 'Visitor rejected successfully',
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'Rejection failed',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<List<VisitorEntry>> fetchPendingApprovals() async {
//     if (!await _checkInternet()) {
//       throw Exception('No internet connection');
//     }

//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
//     debugPrint('Fetching pending approvals from: $url');

//     try {
//       final response = await http.get(
//         url,
//         headers: {'Accept': 'application/json'},
//       ).timeout(apiTimeout);

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return (data['entries'] as List)
//               .map((item) => VisitorEntry.fromJson(item))
//               .where((entry) => entry.status.toLowerCase() == 'draft')
//               .toList();
//         } else {
//           throw Exception(data['message'] ?? 'Failed to fetch approvals');
//         }
//       } else {
//         throw Exception('Server error: ${response.statusCode}');
//       }
//     } on TimeoutException {
//       throw Exception('Request timed out');
//     } catch (e) {
//       throw Exception('Failed to fetch approvals: ${e.toString()}');
//     }
//   }
// }










// //Working code with pending approval list and Detail

// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/emp_pending_approval_model.dart';

// class EmpPendingApprovalService {
//   final Duration apiTimeout = const Duration(seconds: 30);

//   Future<bool> _checkInternet() async {
//     try {
//       final result = await InternetAddress.lookup('google.com');
//       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
//     } on SocketException catch (_) {
//       return false;
//     }
//   }

// Future<Map<String, dynamic>> fetchVisitorDetails(int visitorEntryId) async {
//   if (!await _checkInternet()) {
//     return {'success': false, 'message': 'No internet connection'};
//   }

//   // Construct the full URL properly
//   final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getVisitorDetailsUrl}');
//   debugPrint('API Request URL: $url');
//   debugPrint('Final Verified URL: $url'); // Add this debug line

//   try {
//     final response = await http.post(
//       url,
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//       body: jsonEncode({
//         'visitor_entry_id': visitorEntryId, // Match backend expected field name
//       }),
//     ).timeout(const Duration(seconds: 15));

//     debugPrint('API Response Status: ${response.statusCode}');
//     debugPrint('API Response Body: ${response.body}');

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       if (data['status'] == 'success') {
//         return {
//           'success': true,
//           'data': data['entry'],
//         };
//       } else {
//         return {
//           'success': false,
//           'message': data['message'] ?? 'Unknown API error',
//         };
//       }
//     } else {
//       return {
//         'success': false,
//         'message': 'Server returned ${response.statusCode}',
//         'statusCode': response.statusCode,
//       };
//     }
//   } on TimeoutException {
//     return {'success': false, 'message': 'Request timed out'};
//   } catch (e) {
//     debugPrint('Error in fetchVisitorDetails: $e');
//     return {'success': false, 'message': 'Network error: ${e.toString()}'};
//   }
// }

//   Future<Map<String, dynamic>> verifyOtp({
//     required int visitorEntryId,
//     required String otpEntered,
//   }) async {
//     if (!await _checkInternet()) {
//       return {'success': false, 'message': 'No internet connection'};
//     }

//     final url = '${AppConstants.baseUrl}/visitor-entry/verify-otp';
//     print('Verifying OTP for entry ID: $visitorEntryId');

//     try {
//       final response = await http.post(
//         Uri.parse(url),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'visitor_entry_id': visitorEntryId,
//           'otp_entered': otpEntered,
//         }),
//       ).timeout(apiTimeout);

//       print('OTP Verification Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'SUCCESS') {
//           return {
//             'success': true,
//             'message': data['message'] ?? 'OTP verified successfully',
//             'new_status': data['new_status'],
//           };
//         } else {
//           return {
//             'success': false,
//             'message': data['message'] ?? 'OTP verification failed',
//           };
//         }
//       } else {
//         return {
//           'success': false,
//           'message': 'Server error: ${response.statusCode}',
//           'statusCode': response.statusCode,
//         };
//       }
//     } on TimeoutException {
//       return {'success': false, 'message': 'Request timed out'};
//     } catch (e) {
//       return {'success': false, 'message': 'Error: ${e.toString()}'};
//     }
//   }

//   Future<List<VisitorEntry>> fetchPendingApprovals() async {
//     if (!await _checkInternet()) {
//       throw Exception('No internet connection');
//     }

//     final url = '${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}';
//     print('Fetching pending approvals from: $url');

//     try {
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {'Accept': 'application/json'},
//       ).timeout(apiTimeout);

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'success') {
//           return (data['entries'] as List)
//               .map((item) => VisitorEntry.fromJson(item))
//               .where((entry) => entry.status.toLowerCase() == 'draft')
//               .toList();
//         } else {
//           throw Exception(data['message'] ?? 'Failed to fetch approvals');
//         }
//       } else {
//         throw Exception('Server error: ${response.statusCode}');
//       }
//     } on TimeoutException {
//       throw Exception('Request timed out');
//     } catch (e) {
//       throw Exception('Failed to fetch approvals: ${e.toString()}');
//     }
//   }
// }

