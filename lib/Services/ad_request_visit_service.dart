import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/ad_request_visit_model.dart';

class AdRequestVisitService {
  static final AdRequestVisitService _instance = AdRequestVisitService._internal();
  
  factory AdRequestVisitService() {
    return _instance;
  }

  AdRequestVisitService._internal();

  Future<VisitRequestResponse> getVisitorRequests() async {
    try {
      final url = '${AppConstants.baseUrl}${AppConstants.adminVisitorListUrl}';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('API Response: $data'); // Debug print
        return VisitRequestResponse.fromJson(data);
      } else {
        throw Exception('Failed to load visitor requests: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching visitor requests: $e'); // Debug print
      throw Exception('Error fetching visitor requests: $e');
    }
  }

  // Get all waiting approval entries (both regular and pre-approved)
  List<VisitRequest> getWaitingApprovalEntries(VisitRequestResponse response) {
    final List<VisitRequest> allEntries = [];
    
    // Add regular visitor entries
    allEntries.addAll(response.visitorEntries);
    
    // Add pre-approved entries
    allEntries.addAll(response.preapprovedEntries);
    
    print('Total entries: ${allEntries.length}'); // Debug print
    print('Regular entries: ${response.visitorEntries.length}'); // Debug print
    print('Pre-approved entries: ${response.preapprovedEntries.length}'); // Debug print
    
    // Filter for waiting approval status
    final waitingApproval = allEntries.where((entry) {
      final status = entry.status.toLowerCase();
      final isWaiting = status.contains('waiting') || status == 'waiting approval';
      print('Entry: ${entry.visitorName}, Status: ${entry.status}, IsWaiting: $isWaiting'); // Debug print
      return isWaiting;
    }).toList();
    
    print('Waiting approval count: ${waitingApproval.length}'); // Debug print
    return waitingApproval;
  }
}

