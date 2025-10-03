import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Model/currently_inside_model.dart';
import 'package:visitor_management_system/Controller/app_constants.dart';

class CurrentlyInsideService {
  Future<List<CurrentlyInsideVisitor>> fetchCurrentlyInsideVisitors() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/visitor-entry/list'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'success') {
          List<CurrentlyInsideVisitor> visitors = [];
          
          // Check if entries exists and is a List
          if (data['entries'] != null && data['entries'] is List) {
            for (var entry in data['entries']) {
              if (entry is Map<String, dynamic>) {
                // Filter for visitors who have intime but no outtime (marked in/checked in)
                final intime = entry['intime']?.toString() ?? '';
                final outtime = entry['outtime']?.toString() ?? '';
                
                // Check if visitor is marked in (has intime but no outtime)
                if (intime.isNotEmpty && intime != 'null' && 
                    (outtime.isEmpty || outtime == 'null')) {
                  visitors.add(CurrentlyInsideVisitor.fromJson(entry));
                }
              }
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














// //01/09/2025---------------------------------------------------------------------------
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/currently_inside_model.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class CurrentlyInsideService {
//   Future<List<CurrentlyInsideVisitor>> fetchCurrentlyInsideVisitors() async {
//     try {
//       final response = await http.get(
//         Uri.parse('${AppConstants.baseUrl}/api/visitor-entry/list'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         if (data['status'] == 'success') {
//           List<CurrentlyInsideVisitor> visitors = [];
          
//           // Check if entries exists and is a List
//           if (data['entries'] != null && data['entries'] is List) {
//             for (var entry in data['entries']) {
//               if (entry is Map<String, dynamic>) {
//                 // Filter for visitors who are APPROVED and have intime but no outtime (ongoing meeting)
//                 final status = entry['status']?.toString().toUpperCase() ?? '';
//                 final intime = entry['intime']?.toString() ?? '';
//                 final outtime = entry['outtime']?.toString() ?? '';
                
//                 if (status == 'APPROVED' && intime.isNotEmpty && outtime.isEmpty) {
//                   visitors.add(CurrentlyInsideVisitor.fromJson(entry));
//                 }
//               }
//             }
//           }
          
//           return visitors;
//         } else {
//           throw Exception(data['message'] ?? 'Failed to load visitors');
//         }
//       } else {
//         throw Exception('Failed to load visitors: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching visitors: $e');
//     }
//   }
// }


















// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/currently_inside_model.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class CurrentlyInsideService {
//   Future<List<CurrentlyInsideVisitor>> fetchCurrentlyInsideVisitors() async {
//     try {
//       final response = await http.get(
//         Uri.parse('${AppConstants.baseUrl}/api/visitor-entry/list'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         if (data['status'] == 'success') {
//           List<CurrentlyInsideVisitor> visitors = [];
          
//           for (var entry in data['entries']) {
//             // Filter for visitors who are APPROVED and MARKED IN (ongoing meeting)
//             final status = entry['status']?.toString().toLowerCase() ?? '';
//             if (status == 'mark_in') {
//               visitors.add(CurrentlyInsideVisitor.fromJson(entry));
//             }
//           }
          
//           return visitors;
//         } else {
//           throw Exception(data['message'] ?? 'Failed to load visitors');
//         }
//       } else {
//         throw Exception('Failed to load visitors: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching visitors: $e');
//     }
//   }
// }







//working with without data------------------------------------------------------------------
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/currently_inside_model.dart';

// class CurrentlyInsideService {
//   final String baseUrl;

//   CurrentlyInsideService({required this.baseUrl});

//   Future<List<CurrentlyInsideVisitor>> fetchCurrentlyInsideVisitors() async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/api/visitor-entry/list'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'success') {
//           List<CurrentlyInsideVisitor> visitors = [];
//           for (var entry in data['entries']) {
//             if (entry['status']?.toLowerCase() == 'mark_in') {
//               visitors.add(CurrentlyInsideVisitor.fromJson(entry));
//             }
//           }
//           return visitors;
//         } else {
//           throw Exception(data['message'] ?? 'Failed to load visitors');
//         }
//       } else {
//         throw Exception('Failed to load visitors: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching visitors: $e');
//     }
//   }
// }




// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/currently_inside_model.dart';

// class CurrentlyInsideService {
//   final String baseUrl;

//   CurrentlyInsideService({required this.baseUrl});

//   Future<List<CurrentlyInsideVisitor>> fetchCurrentlyInsideVisitors() async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/api/visitor-entry/list'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'success') {
//           List<CurrentlyInsideVisitor> visitors = [];
//           for (var entry in data['entries']) {
//             visitors.add(CurrentlyInsideVisitor.fromJson(entry));
//           }
//           return visitors;
//         } else {
//           throw Exception(data['message'] ?? 'Failed to load visitors');
//         }
//       } else {
//         throw Exception('Failed to load visitors: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching visitors: $e');
//     }
//   }
//}
