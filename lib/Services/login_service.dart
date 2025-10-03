// //working code with oneSignal / PlayerId Generated and Shared to backend------------29/08/2025--------
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/login_model.dart';
import 'package:visitor_management_system/Services/oneSignal_service.dart';

class LoginService {
  static String? _sessionCookie;

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.authEndpoint}');

    try {
      // ✅ Get playerId from OneSignalService
      String? playerId = await OneSignalService.getPlayerId();
      print("📲 Player ID used in login: $playerId");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'db': AppConstants.databaseName,
          'player_id': playerId ?? "",
          'device_type': 'android',
          'app_version': '1.0.0',
        }),
      );

      // Debug: Print all response headers
      print("📋 Response Headers:");
      response.headers.forEach((key, value) {
        print("$key: $value");
      });

      // Debug: Print response body
      print("📦 Response Body: ${response.body}");

      // Extract session cookie from response headers
      if (response.statusCode == 200) {
        final rawCookie = response.headers['set-cookie'];
        if (rawCookie != null) {
          // Extract the session cookie (usually starts with 'session_id=' or similar)
          final cookies = rawCookie.split(';');
          for (String cookie in cookies) {
            if (cookie.trim().startsWith('session') || 
                cookie.trim().startsWith('Session') ||
                cookie.trim().contains('id')) {
              _sessionCookie = cookie.trim();
              break;
            }
          }
          
          // If no specific session cookie found, use the first one
          if (_sessionCookie == null) {
            _sessionCookie = cookies.first.trim();
          }
          
          print("🍪 Session Cookie: $_sessionCookie");
        }

        final jsonResponse = jsonDecode(response.body);
        final loginData = LoginResponse.fromJson(jsonResponse);
        return {
          'success': true,
          'user': loginData,
          'token': jsonResponse['token'],
        };
      } else {
        final jsonResponse = jsonDecode(response.body);
        return {
          'success': false,
          'message': jsonResponse['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Something went wrong: $e',
      };
    }
  }

  static void setSessionCookie(String session) {
    _sessionCookie = session;
  }

  static String? getSessionCookie() {
    return _sessionCookie;
  }

  static void clearSessionCookie() {
    _sessionCookie = null;
  }
}











// //working code with oneSignal-----------------------------------------------------------------------------
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/login_model.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class LoginService {
//   static String? _sessionCookie;

//   static void setSessionCookie(String? cookie) {
//     _sessionCookie = cookie;
//   }

//   static String? getSessionCookie() {
//     return _sessionCookie;
//   }

//   static Future<Map<String, dynamic>> login(String email, String password) async {
//     final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.authEndpoint}');

//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'email': email,
//           'password': password,
//           'db': AppConstants.databaseName,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final rawCookie = response.headers['set-cookie'];
//         if (rawCookie != null) {
//           final session = rawCookie.split(';').first;
//           setSessionCookie(session);
//         }

//         final jsonResponse = jsonDecode(response.body);
//         final loginData = LoginResponse.fromJson(jsonResponse);
//         return {
//           'success': true,
//           'user': loginData,
//           'token': jsonResponse['token'], // Add this if your backend returns a token
//         };
//       } else {
//         final jsonResponse = jsonDecode(response.body);
//         return {
//           'success': false,
//           'message': jsonResponse['message'] ?? 'Login failed',
//         };
//       }
//     } catch (e) {
//       return {
//         'success': false,
//         'message': 'Something went wrong: $e',
//       };
//     }
//   }
// }
