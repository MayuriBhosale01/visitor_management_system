// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/user_profile_model.dart';

// class UserProfileService {
//   static final UserProfileService _instance = UserProfileService._internal();
  
//   factory UserProfileService() {
//     return _instance;
//   }
  
//   UserProfileService._internal();

//   Future<String?> _getAuthToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(AppConstants.authTokenKey);
//   }

//   Future<UserProfile> fetchUserProfile() async {
//     try {
//       final String? authToken = await _getAuthToken();
      
//       if (authToken == null) {
//         throw Exception('Authentication token not found');
//       }

//       final response = await http.get(
//         Uri.parse('${AppConstants.baseUrl}${AppConstants.profileEndpoint}'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $authToken',
//         },
//       );

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> responseData = json.decode(response.body);
        
//         if (responseData.containsKey('error')) {
//           throw Exception(responseData['error']);
//         }

//         return UserProfile.fromJson(responseData);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized - Please login again');
//       } else if (response.statusCode == 403) {
//         throw Exception('Access forbidden');
//       } else if (response.statusCode == 404) {
//         throw Exception('Profile not found');
//       } else {
//         throw Exception('Failed to load profile: ${response.statusCode}');
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<void> updateUserProfile(UserProfile profile) async {
//     try {
//       final String? authToken = await _getAuthToken();
      
//       if (authToken == null) {
//         throw Exception('Authentication token not found');
//       }

//       final response = await http.post(
//         Uri.parse('${AppConstants.baseUrl}${AppConstants.profileEndpoint}'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $authToken',
//         },
//         body: json.encode(profile.toJson()),
//       );

//       if (response.statusCode != 200) {
//         throw Exception('Failed to update profile: ${response.statusCode}');
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }
// }