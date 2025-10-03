import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/ad_todays_visitor_model.dart';

class TodaysVisitorService {
  static const String visitorListUrl = '/api/admin/visitor-list';

  Future<VisitorListResponse> getTodaysVisitors() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}$visitorListUrl'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return VisitorListResponse.fromJson(responseData);
      } else {
        throw Exception('Failed to load visitors: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load visitors: $e');
    }
  }

  // Helper method to get status color and display text based on status
  static Map<String, dynamic> getStatusInfo(String status) {
    final lowerStatus = status.toLowerCase();
    
    if (lowerStatus.contains('checked_in') || lowerStatus.contains('checked in')) {
      return {'status': 'In', 'color': Colors.green, 'filterKey': 'In'};
    } else if (lowerStatus.contains('checked_out') || lowerStatus.contains('checked out')) {
      return {'status': 'Out', 'color': Colors.blue, 'filterKey': 'Out'};
    } else if (lowerStatus.contains('pending') || lowerStatus.contains('waiting')) {
      return {'status': 'Waiting Approval', 'color': Colors.orange, 'filterKey': 'Waiting Approval'};
    } else if (lowerStatus.contains('approved')) {
      return {'status': 'Approved', 'color': Colors.green, 'filterKey': 'Approved'};
    } else if (lowerStatus.contains('rejected')) {
      return {'status': 'Rejected', 'color': Colors.red, 'filterKey': 'Rejected'};
    } else if (lowerStatus.contains('scheduled')) {
      return {'status': 'Scheduled', 'color': Colors.orange, 'filterKey': 'Scheduled'};
    } else {
      return {'status': status, 'color': Colors.grey, 'filterKey': status};
    }
  }

  // Format time for display
  static String formatTime(String dateTimeString) {
    if (dateTimeString.isEmpty) return '';
    
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}';
    } catch (e) {
      return dateTimeString;
    }
  }
}


















// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/ad_todays_visitor_model.dart';

// class TodaysVisitorService {
//   static const String visitorListUrl = '/api/admin/visitor-list';

//   Future<VisitorListResponse> getTodaysVisitors() async {
//     try {
//       final response = await http.get(
//         Uri.parse('${AppConstants.baseUrl}$visitorListUrl'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       ).timeout(const Duration(seconds: 30));

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> responseData = json.decode(response.body);
//         return VisitorListResponse.fromJson(responseData);
//       } else {
//         throw Exception('Failed to load visitors: HTTP ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Failed to load visitors: $e');
//     }
//   }

//   // Helper method to get status color and display text based on status
//   static Map<String, dynamic> getStatusInfo(String status) {
//     final lowerStatus = status.toLowerCase();
    
//     if (lowerStatus.contains('checked_in') || lowerStatus.contains('checked in')) {
//       return {'status': 'In', 'color': Colors.green, 'filterKey': 'In'};
//     } else if (lowerStatus.contains('checked_out') || lowerStatus.contains('checked out')) {
//       return {'status': 'Out', 'color': Colors.blue, 'filterKey': 'Out'};
//     } else if (lowerStatus.contains('pending') || lowerStatus.contains('waiting')) {
//       return {'status': 'Waiting Approval', 'color': Colors.orange, 'filterKey': 'Waiting Approval'};
//     } else if (lowerStatus.contains('approved')) {
//       return {'status': 'Approved', 'color': Colors.green, 'filterKey': 'Approved'};
//     } else if (lowerStatus.contains('rejected')) {
//       return {'status': 'Rejected', 'color': Colors.red, 'filterKey': 'Rejected'};
//     } else if (lowerStatus.contains('scheduled')) {
//       return {'status': 'Scheduled', 'color': Colors.orange, 'filterKey': 'Scheduled'};
//     } else {
//       return {'status': status, 'color': Colors.grey, 'filterKey': status};
//     }
//   }

//   // Format time for display
//   static String formatTime(String dateTimeString) {
//     if (dateTimeString.isEmpty) return '';
    
//     try {
//       final dateTime = DateTime.parse(dateTimeString);
//       return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}';
//     } catch (e) {
//       return dateTimeString;
//     }
//   }
// }
