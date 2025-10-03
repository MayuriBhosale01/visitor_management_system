//api is working and visitor log is also properly working-----------------------------------
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Model/visitor_log_model.dart';

class VisitorLogService {
  final String baseUrl;

  VisitorLogService({required this.baseUrl});

  Future<List<VisitorLog>> fetchVisitorLogs() async {
    final url = Uri.parse('$baseUrl/api/visitor-entry/list');
    print('🔄 Fetching visitor logs from: $url');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('ℹ️ Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final entries = jsonResponse['entries'] as List;
        print('📥 Received ${entries.length} entries');

        final visitors = <VisitorLog>[];
        for (var entry in entries) {
          try {
            visitors.add(VisitorLog.fromJson(entry));
          } catch (e) {
            print('❌ Error parsing entry: $e\nEntry data: $entry');
          }
        }

        print('✅ Successfully parsed ${visitors.length} visitors');
        return visitors.where((v) => v.checkIn != null).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Network error: $e');
      throw Exception('Failed to load visitor logs: $e');
    }
  }
}









// //api is working and visitor log is also properly working-----------------------------------
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/visitor_log_model.dart';

// class VisitorLogService {
//   final String baseUrl;

//   VisitorLogService({required this.baseUrl});

//   Future<List<VisitorLog>> fetchVisitorLogs() async {
//     final url = Uri.parse('$baseUrl/api/visitor-entry/list');
//     print('🔄 Fetching visitor logs from: $url');

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       print('ℹ️ Response status: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final jsonResponse = json.decode(response.body);
//         final entries = jsonResponse['entries'] as List;
//         print('📥 Received ${entries.length} entries');

//         final visitors = <VisitorLog>[];
//         for (var entry in entries) {
//           try {
//             visitors.add(VisitorLog.fromJson(entry));
//           } catch (e) {
//             print('❌ Error parsing entry: $e\nEntry data: $entry');
//           }
//         }

//         print('✅ Successfully parsed ${visitors.length} visitors');
//         return visitors.where((v) => v.checkIn != null).toList();
//       } else {
//         throw Exception('Server error: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Network error: $e');
//       throw Exception('Failed to load visitor logs: $e');
//     }
//   }
// }

