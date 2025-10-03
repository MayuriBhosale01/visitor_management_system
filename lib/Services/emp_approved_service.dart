import 'dart:convert';
//import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Model/approved_visitor_model.dart';

class EmpApprovedService {
  final String baseUrl;

  EmpApprovedService({required this.baseUrl});

  Future<List<ApprovedVisitor>> fetchApprovedVisitors() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/visitor-entry/list'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          List<ApprovedVisitor> visitors = [];
          for (var entry in data['entries']) {
            if (entry['status']?.toLowerCase() == 'approved') {
              visitors.add(ApprovedVisitor.fromJson(entry));
            }
          }
          return visitors;
        } else {
          throw Exception(data['message'] ?? 'Failed to load visitors');
        }
      } else {
        throw Exception('Failed to load visitors: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching visitors: $e');
    }
  }
}