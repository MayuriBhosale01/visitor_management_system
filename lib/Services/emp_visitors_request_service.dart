// // // // //Here the list api and details api and Approve/Reject api is working, QR Code working and data fetching properly----------------------------------
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';

class EmpVisitorsRequestService {
  Future<List<Map<String, dynamic>>> fetchPreApprovedEntries() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.preApproveListUrl}'),
        headers: {'Content-Type': 'application/json'},
      );

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'success') {
          if (data['entries'] is List) {
            return List<Map<String, dynamic>>.from(data['entries']);
          } else {
            throw Exception('Invalid entries format in response');
          }
        } else if (data.containsKey('success') && data['success'] == true) {
          if (data['data'] is List) {
            return List<Map<String, dynamic>>.from(data['data']);
          } else {
            throw Exception('Invalid data format in response');
          }
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch pre-approved entries');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in fetchPreApprovedEntries: $e');
      throw Exception('Failed to fetch pre-approved entries: $e');
    }
  }

  Future<Map<String, dynamic>> fetchRequestDetails(int preapprovedEntryId) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.preApproveDetailUrl}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'preapproved_entry_id': preapprovedEntryId}),
      );

      print('Details API Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['entry'] ?? data
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Unknown error'
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Error in fetchRequestDetails: $e');
      return {
        'success': false,
        'message': 'Failed to fetch request details: $e'
      };
    }
  }

  Future<Map<String, dynamic>> approvePreApprovedEntry(int preapprovedEntryId) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.preApproveApproveUrl}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'preapproved_entry_id': preapprovedEntryId}),
      );

      print('Approve API Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'SUCCESS') {
          return {
            'success': true,
            'message': data['message'] ?? 'Entry approved successfully',
            'new_status': data['new_status']
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to approve entry'
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Error in approvePreApprovedEntry: $e');
      return {
        'success': false,
        'message': 'Failed to approve entry: $e'
      };
    }
  }

  Future<Map<String, dynamic>> rejectPreApprovedEntry(int preapprovedEntryId, String reason) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.preApproveRejectUrl}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'preapproved_entry_id': preapprovedEntryId,
          'reason': reason
        }),
      );

      print('Reject API Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'SUCCESS') {
          return {
            'success': true,
            'message': data['message'] ?? 'Entry rejected successfully',
            'new_status': data['new_status']
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to reject entry'
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Error in rejectPreApprovedEntry: $e');
      return {
        'success': false,
        'message': 'Failed to reject entry: $e'
      };
    }
  }

  Future<Map<String, dynamic>> shareQRCode(int preapprovedEntryId) async {
    try {
      print('Starting QR code sharing for entry ID: $preapprovedEntryId');
      
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.preApproveShareQrUrl}/$preapprovedEntryId'),
        headers: {'Content-Type': 'application/json'},
      );

      print('Share QR API Response Status: ${response.statusCode}');
      print('Share QR API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['status'] == 'success') {
          print('QR code shared successfully via WhatsApp');
          return {
            'success': true,
            'message': data['message'] ?? 'QR code shared successfully via WhatsApp',
          };
        } else {
          print('Failed to share QR code: ${data['message']}');
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to share QR code'
          };
        }
      } else {
        print('Server error: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Error in shareQRCode: $e');
      return {
        'success': false,
        'message': 'Failed to share QR code: $e'
      };
    }
  }
}





