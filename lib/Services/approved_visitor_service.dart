import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/approved_visitor_model.dart';

class ApprovedVisitorService {
  Future<ApprovedVisitorResponse> fetchApprovedVisitors() async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
    
    try {
      print("[DEBUG] Fetching approved visitors from: $url");
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print("[DEBUG] Response status: ${response.statusCode}");
      print("[DEBUG] Response body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final responseData = ApprovedVisitorResponse.fromJson(jsonResponse);
        
        // Filter only approved visitors (status = 'approved') or marked in (status = 'mark_in')
        final filteredEntries = responseData.entries.where((visitor) {
          return visitor.status?.toLowerCase() == 'approved' || 
                 visitor.status?.toLowerCase() == 'mark_in';
        }).toList();
        
        print("[DEBUG] Filtered visitors count: ${filteredEntries.length}");
        
        return ApprovedVisitorResponse(entries: filteredEntries, status: '');
      } else {
        throw Exception('Failed to load visitors. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("[ERROR] Error fetching visitors: $e");
      throw Exception('Failed to load visitors: $e');
    }
  }

  Future<Map<String, dynamic>> markVisitorIn(int visitorEntryId) async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.markInUrl}');
    
    try {
      print('[DEBUG] Marking in visitor ID: $visitorEntryId');
      print('[DEBUG] Request URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'visitor_entry_id': visitorEntryId,
        }),
      );

      print('[DEBUG] Mark In Response Status: ${response.statusCode}');
      print('[DEBUG] Mark In Response Body: ${response.body}');

      if (response.body.trim().startsWith('<!DOCTYPE html>')) {
        throw Exception('Session expired or authentication required');
      }

      final responseBody = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Visitor marked in successfully',
          'new_status': responseBody['new_status'],
          'intime': responseBody['intime'],
        };
      } else {
        throw Exception(responseBody['message'] ?? 'Failed to mark visitor in');
      }
    } catch (e) {
      print('[ERROR] Error marking visitor in: $e');
      throw Exception('Failed to mark visitor in: $e');
    }
  }

  Future<Map<String, dynamic>> printVisitorPass(int recordId) async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.printVisitorUrl}');
    
    try {
      print('[DEBUG] Printing visitor pass for record ID: $recordId');
      print('[DEBUG] Request URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'record_id': recordId,
        }),
      );

      print('[DEBUG] Print Response Status: ${response.statusCode}');
      print('[DEBUG] Print Response Body: ${response.body}');

      if (response.statusCode == 200) {
        // Check if response is PDF
        if (response.headers['content-type']?.contains('application/pdf') == true) {
          return {
            'success': true,
            'message': 'PDF generated successfully',
            'pdfData': response.bodyBytes,
          };
        } else {
          // Handle non-PDF response (error message)
          final responseBody = json.decode(response.body);
          return {
            'success': false,
            'message': responseBody.toString(),
          };
        }
      } else {
        throw Exception('Failed to print visitor pass. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('[ERROR] Error printing visitor pass: $e');
      throw Exception('Failed to print visitor pass: $e');
    }
  }
}














// // // //api is working with approved visitors, markin data is storing in the backend------------without print api-----------
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/approved_visitor_model.dart';

// class ApprovedVisitorService {
//   Future<ApprovedVisitorResponse> fetchApprovedVisitors() async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
    
//     try {
//       print("[DEBUG] Fetching approved visitors from: $url");
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       print("[DEBUG] Response status: ${response.statusCode}");
//       print("[DEBUG] Response body: ${response.body}");

//       if (response.statusCode == 200) {
//         final jsonResponse = json.decode(response.body);
//         final responseData = ApprovedVisitorResponse.fromJson(jsonResponse);
        
//         // Filter only approved visitors (status = 'approved') or marked in (status = 'mark_in')
//         final filteredEntries = responseData.entries.where((visitor) {
//           return visitor.status?.toLowerCase() == 'approved' || 
//                  visitor.status?.toLowerCase() == 'mark_in';
//         }).toList();
        
//         print("[DEBUG] Filtered visitors count: ${filteredEntries.length}");
        
//         return ApprovedVisitorResponse(entries: filteredEntries, status: '');
//       } else {
//         throw Exception('Failed to load visitors. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("[ERROR] Error fetching visitors: $e");
//       throw Exception('Failed to load visitors: $e');
//     }
//   }

//   Future<Map<String, dynamic>> markVisitorIn(int visitorEntryId) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.markInUrl}');
    
//     try {
//       print('[DEBUG] Marking in visitor ID: $visitorEntryId');
//       print('[DEBUG] Request URL: $url');

//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: json.encode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       );

//       print('[DEBUG] Mark In Response Status: ${response.statusCode}');
//       print('[DEBUG] Mark In Response Body: ${response.body}');

//       if (response.body.trim().startsWith('<!DOCTYPE html>')) {
//         throw Exception('Session expired or authentication required');
//       }

//       final responseBody = json.decode(response.body);
      
//       if (response.statusCode == 200) {
//         return {
//           'success': true,
//           'message': responseBody['message'] ?? 'Visitor marked in successfully',
//           'new_status': responseBody['new_status'],
//           'intime': responseBody['intime'],
//         };
//       } else {
//         throw Exception(responseBody['message'] ?? 'Failed to mark visitor in');
//       }
//     } catch (e) {
//       print('[ERROR] Error marking visitor in: $e');
//       throw Exception('Failed to mark visitor in: $e');
//     }
//   }
// }

















// // // //api is working with approved visitors, markin data is storing in the backend-----------------------
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/approved_visitor_model.dart';

// class ApprovedVisitorService {
//   Future<ApprovedVisitorResponse> fetchApprovedVisitors() async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
    
//     try {
//       print("[DEBUG] Fetching approved visitors from: $url");
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       print("[DEBUG] Response status: ${response.statusCode}");
//       print("[DEBUG] Response body: ${response.body}");

//       if (response.statusCode == 200) {
//         final jsonResponse = json.decode(response.body);
//         final responseData = ApprovedVisitorResponse.fromJson(jsonResponse);
        
//         // Filter only approved visitors (status = 'approved') or marked in (status = 'mark_in')
//         final filteredEntries = responseData.entries.where((visitor) {
//           return visitor.status?.toLowerCase() == 'approved' || 
//                  visitor.status?.toLowerCase() == 'mark_in';
//         }).toList();
        
//         print("[DEBUG] Filtered visitors count: ${filteredEntries.length}");
        
//         return ApprovedVisitorResponse(entries: filteredEntries, status: '');
//       } else {
//         throw Exception('Failed to load visitors. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("[ERROR] Error fetching visitors: $e");
//       throw Exception('Failed to load visitors: $e');
//     }
//   }

//   Future<Map<String, dynamic>> markVisitorIn(int visitorEntryId) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.markInUrl}');
    
//     try {
//       print('[DEBUG] Marking in visitor ID: $visitorEntryId');
//       print('[DEBUG] Request URL: $url');

//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: json.encode({
//           'visitor_entry_id': visitorEntryId,
//         }),
//       );

//       print('[DEBUG] Mark In Response Status: ${response.statusCode}');
//       print('[DEBUG] Mark In Response Body: ${response.body}');

//       if (response.body.trim().startsWith('<!DOCTYPE html>')) {
//         throw Exception('Session expired or authentication required');
//       }

//       final responseBody = json.decode(response.body);
      
//       if (response.statusCode == 200) {
//         return {
//           'success': true,
//           'message': responseBody['message'] ?? 'Visitor marked in successfully',
//           'new_status': responseBody['new_status'],
//           'intime': responseBody['intime'],
//         };
//       } else {
//         throw Exception(responseBody['message'] ?? 'Failed to mark visitor in');
//       }
//     } catch (e) {
//       print('[ERROR] Error marking visitor in: $e');
//       throw Exception('Failed to mark visitor in: $e');
//     }
//   }
// }


