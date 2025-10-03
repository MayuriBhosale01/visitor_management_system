import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/ad_upcoming_visits_model.dart';

class UpcomingVisitsService {
  static final UpcomingVisitsService _instance = UpcomingVisitsService._internal();
  
  factory UpcomingVisitsService() {
    return _instance;
  }

  UpcomingVisitsService._internal();

  Future<UpcomingVisitsResponse> fetchUpcomingVisits() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.upcomingVisitsUrl}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['status'] == 'success') {
          return UpcomingVisitsResponse.fromJson(responseData);
        } else {
          return UpcomingVisitsResponse.withError(
            responseData['message'] ?? 'Failed to fetch upcoming visits',
          );
        }
      } else {
        return UpcomingVisitsResponse.withError(
          'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error in fetchUpcomingVisits: $e');
      return UpcomingVisitsResponse.withError(
        'Network error: ${e.toString()}',
      );
    }
  }

  // Helper method to get current date's approved visits
  Future<List<UpcomingVisit>> getCurrentDateApprovedVisits() async {
    final response = await fetchUpcomingVisits();
    
    if (response.error != null) {
      throw Exception(response.error);
    }

    // Combine both lists
    final allVisits = [...response.visitorEntries, ...response.preapprovedEntries];
    
    // Filter for current date and approved status
    final currentDateApprovedVisits = allVisits.where((visit) {
      final isCurrentDate = _isCurrentDate(visit.intime);
      final isApproved = visit.status.toLowerCase() == 'approved' || 
                         visit.status.toLowerCase() == 'confirmed';
      return isCurrentDate && isApproved;
    }).toList();

    // Sort by time
    currentDateApprovedVisits.sort((a, b) => a.intime.compareTo(b.intime));

    return currentDateApprovedVisits;
  }

  bool _isCurrentDate(String dateString) {
    try {
      if (dateString.isEmpty) return false;
      final visitDate = DateTime.parse(dateString);
      final now = DateTime.now();
      return visitDate.year == now.year &&
          visitDate.month == now.month &&
          visitDate.day == now.day;
    } catch (e) {
      return false;
    }
  }

  // Method to update visit status (approve/reject)
  Future<bool> updateVisitStatus({
    required int visitId,
    required bool isPreapproved,
    required String status, // 'approve' or 'reject'
  }) async {
    try {
      final endpoint = isPreapproved
          ? (status == 'approve' 
              ? AppConstants.preApproveApproveUrl 
              : AppConstants.preApproveRejectUrl)
          : (status == 'approve' 
              ? AppConstants.approveVisitorUrl 
              : AppConstants.rejectVisitorUrl);

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'visit_id': visitId,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['status'] == 'success';
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}


















// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/ad_upcoming_visits_model.dart';

// class UpcomingVisitsService {
//   static final UpcomingVisitsService _instance = UpcomingVisitsService._internal();
  
//   factory UpcomingVisitsService() {
//     return _instance;
//   }

//   UpcomingVisitsService._internal();

//   // Future<UpcomingVisitsResponse> fetchUpcomingVisits() async {
//   //   try {
//   //     final response = await http.get(
//   //       Uri.parse('${AppConstants.baseUrl}${AppConstants.upcomingVisitsUrl}'),
//   //       headers: {
//   //         'Content-Type': 'application/json',
//   //         'Accept': 'application/json',
//   //       },
//   //     ).timeout(const Duration(seconds: 30));

//   //     if (response.statusCode == 200) {
//   //       final Map<String, dynamic> responseData = json.decode(response.body);
        
//   //       if (responseData['status'] == 'success') {
//   //         return UpcomingVisitsResponse.fromJson(responseData);
//   //       } else {
//   //         return UpcomingVisitsResponse.withError(
//   //           responseData['message'] ?? 'Failed to fetch upcoming visits',
//   //         );
//   //       }
//   //     } else {
//   //       return UpcomingVisitsResponse.withError(
//   //         'Server error: ${response.statusCode}',
//   //       );
//   //     }
//   //   } catch (e) {
//   //     return UpcomingVisitsResponse.withError(
//   //       'Network error: ${e.toString()}',
//   //     );
//   //   }
//   // }
//   // Update in ad_upcoming_visits_service.dart
// Future<UpcomingVisitsResponse> fetchUpcomingVisits() async {
//   try {
//     final response = await http.get(
//       Uri.parse('${AppConstants.baseUrl}${AppConstants.upcomingVisitsUrl}'),
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//     ).timeout(const Duration(seconds: 30));

//     print('Response status: ${response.statusCode}');
//     print('Response body: ${response.body}');

//     if (response.statusCode == 200) {
//       final Map<String, dynamic> responseData = json.decode(response.body);
      
//       if (responseData['status'] == 'success') {
//         return UpcomingVisitsResponse.fromJson(responseData);
//       } else {
//         return UpcomingVisitsResponse.withError(
//           responseData['message'] ?? 'Failed to fetch upcoming visits',
//         );
//       }
//     } else {
//       return UpcomingVisitsResponse.withError(
//         'Server error: ${response.statusCode}',
//       );
//     }
//   } catch (e) {
//     print('Error in fetchUpcomingVisits: $e');
//     return UpcomingVisitsResponse.withError(
//       'Network error: ${e.toString()}',
//     );
//   }
// }

//   // Helper method to get all upcoming visits (combined from both sources)
//   Future<List<UpcomingVisit>> getAllUpcomingVisits() async {
//     final response = await fetchUpcomingVisits();
    
//     if (response.error != null) {
//       throw Exception(response.error);
//     }

//     // Combine both lists and filter for upcoming visits
//     final allVisits = [...response.visitorEntries, ...response.preapprovedEntries];
    
//     // Filter for upcoming visits (status should be pending or confirmed)
//     final upcomingVisits = allVisits.where((visit) {
//       return visit.status.toLowerCase() == 'pending' || 
//              visit.status.toLowerCase() == 'confirmed';
//     }).toList();

//     // Sort by date (assuming intime/from_date contains the visit date)
//     upcomingVisits.sort((a, b) => a.intime.compareTo(b.intime));

//     return upcomingVisits;
//   }

//   // Method to update visit status (approve/reject)
//   Future<bool> updateVisitStatus({
//     required int visitId,
//     required bool isPreapproved,
//     required String status, // 'approve' or 'reject'
//   }) async {
//     try {
//       final endpoint = isPreapproved
//           ? (status == 'approve' 
//               ? AppConstants.preApproveApproveUrl 
//               : AppConstants.preApproveRejectUrl)
//           : (status == 'approve' 
//               ? AppConstants.approveVisitorUrl 
//               : AppConstants.rejectVisitorUrl);

//       final response = await http.post(
//         Uri.parse('${AppConstants.baseUrl}$endpoint'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: json.encode({
//           'visit_id': visitId,
//         }),
//       ).timeout(const Duration(seconds: 30));

//       if (response.statusCode == 200) {
//         final responseData = json.decode(response.body);
//         return responseData['status'] == 'success';
//       } else {
//         return false;
//       }
//     } catch (e) {
//       return false;
//     }
//   }
// }