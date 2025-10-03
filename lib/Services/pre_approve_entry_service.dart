// //working api with country,state,city,visit type,employee,create------------------------------------------------------
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/pre_approve_entry_model.dart';

class PreApproveEntryService {
  static final PreApproveEntryService _instance = PreApproveEntryService._internal();
  factory PreApproveEntryService() => _instance;
  PreApproveEntryService._internal();

  final String baseUrl = AppConstants.baseUrl;
  final http.Client _client = http.Client();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<http.Response> _get(String url) async {
    try {
      final response = await _client.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(const Duration(seconds: 30));

      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<LocationOption>> getCountries() async {
    final url = '$baseUrl${AppConstants.preApproveCountryUrl}';
    print('Fetching countries from: $url');
    
    final response = await _get(url);
    
    // Debug output
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      try {
        final dynamic parsed = json.decode(response.body);
        
        if (parsed is Map<String, dynamic>) {
          if (parsed['status'] == 'success') {
            final List<dynamic> countriesData = parsed['data'];
            return countriesData.map((json) => LocationOption.fromJson(json)).toList();
          } else {
            throw Exception('API error: ${parsed['message']}');
          }
        } else if (parsed is List) {
          return parsed.map((json) => LocationOption.fromJson(json)).toList();
        } else {
          throw Exception('Unexpected response format: $parsed');
        }
      } catch (e) {
        throw Exception('JSON parsing failed: $e. Response: ${response.body}');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  Future<List<LocationOption>> getStates(int countryId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${AppConstants.preApproveStateUrl}?country_id=$countryId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> statesData = data['data'];
          return statesData.map((json) => LocationOption.fromJson(json)).toList();
        } else {
          throw Exception('Failed to load states: ${data['message']}');
        }
      } else {
        throw Exception('Failed to load states. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching states: $e');
    }
  }

  Future<List<LocationOption>> getCities(int stateId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${AppConstants.preApproveCityUrl}?state_id=$stateId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> citiesData = data['data'];
          return citiesData.map((json) => LocationOption.fromJson(json)).toList();
        } else {
          throw Exception('Failed to load cities: ${data['message']}');
        }
      } else {
        throw Exception('Failed to load cities. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching cities: $e');
    }
  }

  Future<List<PersonToMeet>> getEmployees() async {
    final url = '$baseUrl${AppConstants.preApproveEmployeesUrl}';
    print('Fetching employees from: $url');
    
    final response = await _get(url);
    
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      try {
        final dynamic parsed = json.decode(response.body);
        
        print('Parsed response type: ${parsed.runtimeType}');
        if (parsed is Map) {
          print('Response keys: ${parsed.keys}');
        }

        if (parsed is Map<String, dynamic>) {
          if (parsed['status'] == 'success') {
            final List<dynamic> employeesData = parsed['data'];
            return employeesData.map((json) => PersonToMeet.fromJson(json)).toList();
          } else {
            throw Exception('API error: ${parsed['message']}');
          }
        } else if (parsed is List) {
          return parsed.map((json) => PersonToMeet.fromJson(json)).toList();
        } else {
          throw Exception('Unexpected response format: $parsed');
        }
      } catch (e) {
        throw Exception('JSON parsing failed: $e. Response: ${response.body}');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  Future<List<VisitTypeOption>> getVisitTypes() async {
    final url = '$baseUrl${AppConstants.preApproveVisitTypesUrl}';
    print('Fetching visit types from: $url');
    
    final response = await _get(url);
    
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> parsed = json.decode(response.body);
        
        if (parsed['status'] == 'success') {
          final List<dynamic> visitTypesData = parsed['data'];
          return visitTypesData.map((json) => VisitTypeOption.fromJson(json)).toList();
        } else {
          throw Exception('API error: ${parsed['message']}');
        }
      } catch (e) {
        throw Exception('JSON parsing failed: $e. Response: ${response.body}');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

Future<Map<String, dynamic>> createPreApprovedEntry(PreApproveEntryModel entry) async {
  try {
    final url = '$baseUrl/api/preapproved-entry/create';
    
    // Create the payload with visitor_id
    final payload = entry.toJson();
    
    // Add visitor_id to the payload - you need to determine how to get this value
    payload['visitor_id'] = entry.name; // Or generate a unique ID
    
    final response = await _client.post(
      Uri.parse(url),
      headers: _headers,
      body: json.encode(payload),
    );

    // Debug output
    print('API Response Status: ${response.statusCode}');
    print('API Response Body: ${response.body}');

    final responseData = json.decode(response.body);
    
    if (response.statusCode == 200) {
      // Handle JSON-RPC format response
      if (responseData.containsKey('result')) {
        final result = responseData['result'];
        
        // Check if the API response itself indicates success
        if (result['status'] == 'SUCCESS') {
          return result;
        } else {
          // If the API returns 200 but with an error status
          throw Exception(result['message'] ?? 'Form submission failed');
        }
      } else {
        // Handle non-JSON-RPC format response
        if (responseData['status'] == 'SUCCESS') {
          return responseData;
        } else {
          throw Exception(responseData['message'] ?? 'Form submission failed');
        }
      }
    } else {
      throw Exception('Failed to create entry. Status code: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error creating pre-approved entry: $e');
  }
}
}

