//api is working properly with rejected visitors data-------------------------------------------------
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/rejected_visitor_model.dart';

class RejectedVisitorService {
  Future<RejectedVisitorResponse> fetchRejectedVisitors() async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.getPendingApprovalsUrl}');
    
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return RejectedVisitorResponse.fromJson(jsonResponse);
      } else {
        throw Exception('Failed to load rejected visitors: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load rejected visitors: $e');
    }
  }
}