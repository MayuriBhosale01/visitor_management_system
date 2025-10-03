
//All things are Working image also
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Model/create_visitor_model.dart';
import 'package:visitor_management_system/Controller/app_constants.dart';

class CreateVisitorService {
  // Helper method to build full URL
  static String _buildUrl(String endpoint) => '${AppConstants.baseUrl}$endpoint';

  // Get ID type options
  static Future<List<IdTypeOption>> getIdTypeOptions() async {
    final url = _buildUrl(AppConstants.idTypesUrl);
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['id_type_options'] as List)
            .map((item) => IdTypeOption.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load ID types: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching ID types: $e');
    }
  }

  // Get countries
  static Future<List<LocationOption>> getCountries() async {
    final url = _buildUrl(AppConstants.getCountriesUrl);
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List)
            .map((item) => LocationOption.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load countries: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching countries: $e');
    }
  }

  // Get states
  static Future<List<LocationOption>> getStates(int countryId) async {
    final url = '${_buildUrl(AppConstants.getStatesUrl)}?country_id=$countryId';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List)
            .map((item) => LocationOption.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load states: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching states: $e');
    }
  }

  // Get cities
  static Future<List<LocationOption>> getCities(int stateId) async {
    final url = '${_buildUrl(AppConstants.getCitiesUrl)}?state_id=$stateId';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List)
            .map((item) => LocationOption.fromJson(item))
            .toList();
      } else {
        throw Exception('');
      }
    } catch (e) {
        throw Exception('');
    }
  }

  static Future<String> _imageToBase64(String? imagePath) async {
    if (imagePath == null) return '';
    try {
      final bytes = await File(imagePath).readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      throw Exception('Failed to convert image to base64: $e');
    }
  }

  static Future<Map<String, dynamic>> createVisitor(CreateVisitorModel visitor) async {
    try {
      // Convert image to base64 with error handling
      String photoBase64 = '';
      if (visitor.photo != null && visitor.photo!.isNotEmpty) {
        try {
          photoBase64 = await _imageToBase64(visitor.photo);
          if (photoBase64.isEmpty) {
            return {
              'status': false,
              'message': 'Failed to process the image'
            };
          }
        } catch (e) {
          return {
            'status': false,
            'message': 'Image processing error: $e'
          };
        }
      }

      // Prepare the request body
      final body = {
        'name': visitor.name,
        'mobile': visitor.mobile,
        'email': visitor.email,
        'street1': visitor.street1,
        'street2': visitor.street2,
        if (visitor.country != null) 'country': visitor.country!,
        if (visitor.countryId != null) 'country_id': visitor.countryId,
        if (visitor.state != null) 'state': visitor.state!,
        if (visitor.stateId != null) 'state_id': visitor.stateId,
        if (visitor.city != null) 'city': visitor.city!,
        if (visitor.cityId != null) 'city_id': visitor.cityId,
        if (visitor.newCity != null) 'new_city': visitor.newCity!,
        if (visitor.idType != null) 'id_type': visitor.idType!,
        if (visitor.aadhaarcard != null) 'aadhaarcard': visitor.aadhaarcard!,
        if (visitor.pancard != null) 'pancard': visitor.pancard!,
        if (visitor.voterId != null) 'voter_id': visitor.voterId!,
        if (photoBase64.isNotEmpty) 'photo': 'data:image/jpeg;base64,$photoBase64',
      };

      final response = await http.post(
        Uri.parse(_buildUrl(AppConstants.createVisitorUrl)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'status': true,
          'message': responseData['message'] ?? 'Visitor created successfully',
          'data': responseData
        };
      } else {
        return {
          'status': false,
          'message': responseData['message'] ?? 'Failed to create visitor'
        };
      }
    } catch (error) {
      return {
        'status': false,
        'message': 'Failed to create visitor: $error'
      };
    }
  }
}







// //All things are working without image only
// import 'dart:convert';
// import 'dart:io';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/create_visitor_model.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class CreateVisitorService {
//   // Helper method to build full URL
//   static String _buildUrl(String endpoint) => '${AppConstants.baseUrl}$endpoint';

//   // Get ID type options
//   static Future<List<IdTypeOption>> getIdTypeOptions() async {
//     final url = _buildUrl(AppConstants.idTypesUrl);
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['id_type_options'] as List)
//             .map((item) => IdTypeOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load ID types: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching ID types: $e');
//     }
//   }

//   // Get countries
//   static Future<List<LocationOption>> getCountries() async {
//     final url = _buildUrl(AppConstants.getCountriesUrl);
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load countries: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching countries: $e');
//     }
//   }

//   // Get states
//   static Future<List<LocationOption>> getStates(int countryId) async {
//     final url = '${_buildUrl(AppConstants.getStatesUrl)}?country_id=$countryId';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load states: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching states: $e');
//     }
//   }

//   // Get cities
//   static Future<List<LocationOption>> getCities(int stateId) async {
//     final url = '${_buildUrl(AppConstants.getCitiesUrl)}?state_id=$stateId';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('');
//       }
//     } catch (e) {
//         throw Exception('');
//     }
//   }

//   static Future<String> _imageToBase64(String? imagePath) async {
//     if (imagePath == null) return '';
//     final bytes = await File(imagePath).readAsBytes();
//     return base64Encode(bytes);
//   }

//   static Future<Map<String, dynamic>> createVisitor(CreateVisitorModel visitor) async {
//     try {
//       // Convert image to base64
//       final photoBase64 = await _imageToBase64(visitor.photo);

//       // Prepare the request body
//       final body = {
//         'name': visitor.name,
//         'mobile': visitor.mobile,
//         'email': visitor.email,
//         'street1': visitor.street1,
//         'street2': visitor.street2,
//         if (visitor.country != null) 'country': visitor.country!,
//         if (visitor.countryId != null) 'country_id': visitor.countryId,
//         if (visitor.state != null) 'state': visitor.state!,
//         if (visitor.stateId != null) 'state_id': visitor.stateId,
//         if (visitor.city != null) 'city': visitor.city!,
//         if (visitor.cityId != null) 'city_id': visitor.cityId,
//         if (visitor.newCity != null) 'new_city': visitor.newCity!,
//         if (visitor.idType != null) 'id_type': visitor.idType!,
//         if (visitor.aadhaarcard != null) 'aadhaarcard': visitor.aadhaarcard!,
//         if (visitor.pancard != null) 'pancard': visitor.pancard!,
//         if (visitor.voterId != null) 'voter_id': visitor.voterId!,
//         if (photoBase64.isNotEmpty) 'photo': photoBase64,
//       };

//       final response = await http.post(
//         Uri.parse(_buildUrl(AppConstants.createVisitorUrl)),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(body),
//       );

//       final responseData = jsonDecode(response.body);
      
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return {
//           'status': true,
//           'message': responseData['message'] ?? 'Visitor created successfully',
//           'data': responseData
//         };
//       } else {
//         return {
//           'status': false,
//           'message': responseData['message'] ?? 'Failed to create visitor'
//         };
//       }
//     } catch (error) {
//       return {
//         'status': false,
//         'message': 'Failed to create visitor: $error'
//       };
//     }
//   }
// }










// import 'dart:convert';
// import 'dart:io';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/create_visitor_model.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class CreateVisitorService {
//   // Helper method to build full URL
//   static String _buildUrl(String endpoint) => '${AppConstants.baseUrl}$endpoint';

//   // Get ID type options
//   static Future<List<IdTypeOption>> getIdTypeOptions() async {
//     final url = _buildUrl(AppConstants.idTypesUrl);
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['id_type_options'] as List)
//             .map((item) => IdTypeOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load ID types: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching ID types: $e');
//     }
//   }

//   // Get countries
//   static Future<List<LocationOption>> getCountries() async {
//     final url = _buildUrl(AppConstants.getCountriesUrl);
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load countries: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching countries: $e');
//     }
//   }

//   // Get states
//   static Future<List<LocationOption>> getStates(int countryId) async {
//     final url = '${_buildUrl(AppConstants.getStatesUrl)}?country_id=$countryId';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load states: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching states: $e');
//     }
//   }

//   // Get cities
//   static Future<List<LocationOption>> getCities(int stateId) async {
//     final url = '${_buildUrl(AppConstants.getCitiesUrl)}?state_id=$stateId';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('');
//         //throw Exception('Failed to load cities: ${response.statusCode}');
//       }
//     } catch (e) {
//         throw Exception('');
//        // throw Exception('Error fetching cities: $e');
//     }
//   }

//   static Future<String> _imageToBase64(String? imagePath) async {
//     if (imagePath == null) return '';
//     final bytes = await File(imagePath).readAsBytes();
//     return base64Encode(bytes);
//   }

//   static Future<Map<String, dynamic>> createVisitor(CreateVisitorModel visitor) async {
//     try {
//       // Convert image to base64
//       final photoBase64 = await _imageToBase64(visitor.photo);

//       // Prepare the request body
//       final body = {
//         'name': visitor.name,
//         'mobile': visitor.mobile,
//         'email': visitor.email,
//         'street1': visitor.street1,
//         'street2': visitor.street2,
//         if (visitor.country != null) 'country': visitor.country!,
//         if (visitor.countryId != null) 'country_id': visitor.countryId,
//         if (visitor.state != null) 'state': visitor.state!,
//         if (visitor.stateId != null) 'state_id': visitor.stateId,
//         if (visitor.city != null) 'city': visitor.city!,
//         if (visitor.cityId != null) 'city_id': visitor.cityId,
//         if (visitor.newCity != null) 'new_city': visitor.newCity!,
//         if (visitor.idType != null) 'id_type': visitor.idType!,
//         if (visitor.aadhaarcard != null) 'aadhaarcard': visitor.aadhaarcard!,
//         if (visitor.pancard != null) 'pancard': visitor.pancard!,
//         if (visitor.voterId != null) 'voter_id': visitor.voterId!,
//         if (photoBase64.isNotEmpty) 'photo': photoBase64,
//       };

//       final response = await http.post(
//         Uri.parse(_buildUrl(AppConstants.createVisitorUrl)),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(body),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return jsonDecode(response.body);
//       } else {
//         throw Exception('Failed to create visitor: ${response.statusCode}');
//       }
//     } catch (error) {
//       throw Exception('Failed to create visitor: $error');
//     }
//   }
// }






// import 'dart:convert';
// import 'dart:io';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Model/create_visitor_model.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';

// class CreateVisitorService {
//   // Helper method to build full URL
//   static String _buildUrl(String endpoint) => '${AppConstants.baseUrl}$endpoint';

//   // Get ID type options
//   static Future<List<IdTypeOption>> getIdTypeOptions() async {
//     final url = _buildUrl(AppConstants.idTypesUrl);
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['id_type_options'] as List)
//             .map((item) => IdTypeOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load ID types: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching ID types: $e');
//     }
//   }

//   // Get countries
//   static Future<List<LocationOption>> getCountries() async {
//     final url = _buildUrl(AppConstants.getCountriesUrl);
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load countries: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching countries: $e');
//     }
//   }

//   // Get states
//   static Future<List<LocationOption>> getStates(int countryId) async {
//     final url = '${_buildUrl(AppConstants.getStatesUrl)}?country_id=$countryId';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('Failed to load states: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching states: $e');
//     }
//   }

//   // Get cities
//   static Future<List<LocationOption>> getCities(int stateId) async {
//     final url = '${_buildUrl(AppConstants.getCitiesUrl)}?state_id=$stateId';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return (data['data'] as List)
//             .map((item) => LocationOption.fromJson(item))
//             .toList();
//       } else {
//         throw Exception('');
//         //throw Exception('Failed to load cities: ${response.statusCode}');
//       }
//     } catch (e) {
//         throw Exception('');
//        // throw Exception('Error fetching cities: $e');
//     }
//   }

//   static Future<String> _imageToBase64(String? imagePath) async {
//     if (imagePath == null) return '';
//     final bytes = await File(imagePath).readAsBytes();
//     return base64Encode(bytes);
//   }

//   static Future<Map<String, dynamic>> createVisitor(CreateVisitorModel visitor) async {
//     try {
//       // Convert image to base64
//       final photoBase64 = await _imageToBase64(visitor.photo);

//       // Prepare the request body
//       final body = {
//         'name': visitor.name,
//         'mobile': visitor.mobile,
//         'email': visitor.email,
//         'street1': visitor.street1,
//         'street2': visitor.street2,
//         if (visitor.country != null) 'country': visitor.country!,
//         if (visitor.countryId != null) 'country_id': visitor.countryId,
//         if (visitor.state != null) 'state': visitor.state!,
//         if (visitor.stateId != null) 'state_id': visitor.stateId,
//         if (visitor.city != null) 'city': visitor.city!,
//         if (visitor.cityId != null) 'city_id': visitor.cityId,
//         if (visitor.newCity != null) 'new_city': visitor.newCity!,
//         if (visitor.idType != null) 'id_type': visitor.idType!,
//         if (visitor.aadhaarcard != null) 'aadhaarcard': visitor.aadhaarcard!,
//         if (visitor.pancard != null) 'pancard': visitor.pancard!,
//         if (visitor.voterId != null) 'voter_id': visitor.voterId!,
//         if (photoBase64.isNotEmpty) 'photo': photoBase64,
//       };

//       final response = await http.post(
//         Uri.parse(_buildUrl(AppConstants.createVisitorUrl)),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(body),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return jsonDecode(response.body);
//       } else {
//         throw Exception('Failed to create visitor: ${response.statusCode}');
//       }
//     } catch (error) {
//       throw Exception('Failed to create visitor: $error');
//     }
//   }
// }