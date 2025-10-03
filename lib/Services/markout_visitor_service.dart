import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/markout_visitor_model.dart';

class MarkoutVisitorService {
  Future<MarkoutVisitorResponse> fetchMarkoutVisitors() async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
    
    try {
      print("[DEBUG] Fetching markout visitors from: $url");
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
        final responseData = MarkoutVisitorResponse.fromJson(jsonResponse);
        
        // Filter only visitors with status 'in' (ready for mark out)
        final filteredEntries = responseData.entries.where((visitor) {
          return visitor.status?.toLowerCase() == 'in';
        }).toList();
        
        print("[DEBUG] Filtered markout visitors count: ${filteredEntries.length}");
        
        return MarkoutVisitorResponse(entries: filteredEntries, status: '');
      } else {
        throw Exception('Failed to load markout visitors. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("[ERROR] Error fetching markout visitors: $e");
      throw Exception('Failed to load markout visitors: $e');
    }
  }

  Future<Map<String, dynamic>> markVisitorOut(int visitorEntryId) async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.markOutUrl}');
    
    try {
      print('[DEBUG] Marking out visitor ID: $visitorEntryId');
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

      print('[DEBUG] Mark Out Response Status: ${response.statusCode}');
      print('[DEBUG] Mark Out Response Body: ${response.body}');

      if (response.body.trim().startsWith('<!DOCTYPE html>')) {
        throw Exception('Authentication required - received HTML response');
      }

      final responseBody = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Visitor marked out successfully',
          'new_status': responseBody['new_status'],
          'outtime': responseBody['outtime'],
        };
      } else {
        throw Exception(responseBody['message'] ?? 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[ERROR] Error marking visitor out: $e');
      throw Exception('Failed to mark visitor out: $e');
    }
  }
}









// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/markout_visitor_model.dart';

// class MarkoutVisitorService {
//   Future<MarkoutVisitorResponse> fetchMarkoutVisitors() async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
    
//     try {
//       print("[DEBUG] Fetching markout visitors from: $url");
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
//         final responseData = MarkoutVisitorResponse.fromJson(jsonResponse);
        
//         // Filter only visitors with status 'mark_in' (ready for mark out)
//         final filteredEntries = responseData.entries.where((visitor) {
//           return visitor.status?.toLowerCase() == 'mark_in';
//         }).toList();
        
//         print("[DEBUG] Filtered markout visitors count: ${filteredEntries.length}");
        
//         return MarkoutVisitorResponse(entries: filteredEntries, status: '');
//       } else {
//         throw Exception('Failed to load markout visitors. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       print("[ERROR] Error fetching markout visitors: $e");
//       throw Exception('Failed to load markout visitors: $e');
//     }
//   }

//   Future<Map<String, dynamic>> markVisitorOut(int visitorEntryId) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.markOutUrl}');
    
//     try {
//       print('[DEBUG] Marking out visitor ID: $visitorEntryId');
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

//       print('[DEBUG] Mark Out Response Status: ${response.statusCode}');
//       print('[DEBUG] Mark Out Response Body: ${response.body}');

//       if (response.body.trim().startsWith('<!DOCTYPE html>')) {
//         throw Exception('Authentication required - received HTML response');
//       }

//       final responseBody = json.decode(response.body);
      
//       if (response.statusCode == 200) {
//         return {
//           'success': true,
//           'message': responseBody['message'] ?? 'Visitor marked out successfully',
//           'new_status': responseBody['new_status'],
//           'outtime': responseBody['outtime'],
//         };
//       } else {
//         throw Exception(responseBody['message'] ?? 'Server error: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('[ERROR] Error marking visitor out: $e');
//       throw Exception('Failed to mark visitor out: $e');
//     }
//   }
// }