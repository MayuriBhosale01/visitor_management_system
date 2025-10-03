//corrected and API working with all the details---------------------------------------
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Model/emp_visitors_today_model.dart';

class TodayVisitorService {
  static const String baseUrl = 'http://143.110.185.182:8070';

  Future<TodayVisitorResponse> getVisitorEntries() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/visitor-entry/list'),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = json.decode(utf8.decode(response.bodyBytes));
          return TodayVisitorResponse.fromJson(data);
        } catch (e) {
          return TodayVisitorResponse(
            success: false,
            entries: [],
            message: 'Failed to parse response: $e',
          );
        }
      } else {
        return TodayVisitorResponse(
          success: false,
          entries: [],
          message: 'Failed to load visitor entries. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      return TodayVisitorResponse(
        success: false,
        entries: [],
        message: 'Failed to load visitor entries: $e',
      );
    }
  }
}








// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/emp_visitors_today_model.dart';

// class TodayVisitorService {
//   static const String baseUrl = 'http://143.110.185.182:8070'; // Replace with your server address

//   Future<TodayVisitorResponse> getVisitorEntries() async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/api/visitor-entry/list'),
//         headers: {
//           'Content-Type': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
//         return TodayVisitorResponse.fromJson(data);
//       } else {
//         return TodayVisitorResponse(
//           success: false,
//           entries: [],
//           message: 'Failed to load visitor entries. Status code: ${response.statusCode}',
//         );
//       }
//     } catch (e) {
//       return TodayVisitorResponse(
//         success: false,
//         entries: [],
//         message: 'Failed to load visitor entries: $e',
//       );
//     }
//   }
// }