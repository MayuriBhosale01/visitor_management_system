import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:visitor_management_system/Controller/app_constants.dart';
import 'package:visitor_management_system/Model/emp_reports_model.dart';

class EmpReportsService extends GetxController {
  static EmpReportsService get instance => Get.find();

  final RxBool isLoading = false.obs;
  final Rx<VisitorReport?> visitorReport = Rx<VisitorReport?>(null);
  final RxString errorMessage = ''.obs;

  Future<void> fetchVisitorReports() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('Fetching reports from: ${AppConstants.baseUrl}${AppConstants.visitorReportsUrl}');

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.visitorReportsUrl}'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        // Debug print to see the actual response structure
        print('Response data: $responseData');
        
        // Handle different response formats
        if (responseData.containsKey('visitor_entries') || responseData.containsKey('preapproved_entries')) {
          visitorReport.value = VisitorReport.fromJson(responseData);
        } else if (responseData.containsKey('data')) {
          // Handle case where data is nested under 'data' key
          final data = responseData['data'];
          if (data is Map<String, dynamic>) {
            visitorReport.value = VisitorReport.fromJson(data);
          }
        } else {
          throw Exception('Invalid response format: ${responseData.keys}');
        }
      } else {
        throw Exception('Failed to load reports: ${response.statusCode}');
      }
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
      print('Error fetching reports: $e');
      Get.snackbar(
        'Error',
        'Failed to fetch reports: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Filter entries by date range
  List<ReportVisitorEntry> filterVisitorEntriesByDateRange(DateTimeRange dateRange) {
    if (visitorReport.value == null) return [];
    
    return visitorReport.value!.visitorEntries.where((entry) {
      if (entry.intime.isEmpty) return false;
      
      try {
        final entryDate = DateTime.parse(entry.intime.split(' ')[0]);
        return entryDate.isAfter(dateRange.start.subtract(const Duration(days: 1))) &&
               entryDate.isBefore(dateRange.end.add(const Duration(days: 1)));
      } catch (e) {
        return false;
      }
    }).toList();
  }

  List<ReportPreapprovedEntry> filterPreapprovedEntriesByDateRange(DateTimeRange dateRange) {
    if (visitorReport.value == null) return [];
    
    return visitorReport.value!.preapprovedEntries.where((entry) {
      if (entry.fromDate.isEmpty) return false;
      
      try {
        final fromDate = DateTime.parse(entry.fromDate.split(' ')[0]);
        return fromDate.isAfter(dateRange.start.subtract(const Duration(days: 1))) &&
               fromDate.isBefore(dateRange.end.add(const Duration(days: 1)));
      } catch (e) {
        return false;
      }
    }).toList();
  }

  // Calculate summary statistics
  Map<String, dynamic> calculateSummary(List<ReportVisitorEntry> entries, List<ReportPreapprovedEntry> preapprovedEntries) {
    int totalVisitors = entries.fold(0, (sum, entry) => sum + entry.noOfPerson);
    int totalPreapproved = preapprovedEntries.fold(0, (sum, entry) => sum + entry.noOfPerson);
    
    int approvedVisitors = entries.where((entry) => entry.status.toLowerCase() == 'approved').fold(0, (sum, entry) => sum + entry.noOfPerson);
    int pendingVisitors = entries.where((entry) => entry.status.toLowerCase() == 'pending').fold(0, (sum, entry) => sum + entry.noOfPerson);
    
    int totalAllVisitors = totalVisitors + totalPreapproved;
    int totalApproved = approvedVisitors + totalPreapproved;
    
    // Calculate average daily visitors
    final days = _getNumberOfDays(entries, preapprovedEntries);
    double avgDaily = days > 0 ? totalAllVisitors / days : 0;

    return {
      'totalVisitors': totalAllVisitors,
      'approved': totalApproved,
      'pending': pendingVisitors,
      'avgDaily': avgDaily,
    };
  }

  int _getNumberOfDays(List<ReportVisitorEntry> entries, List<ReportPreapprovedEntry> preapprovedEntries) {
    final allDates = <DateTime>{};
    
    // Add dates from visitor entries
    for (var entry in entries) {
      if (entry.intime.isNotEmpty) {
        try {
          final date = DateTime.parse(entry.intime.split(' ')[0]);
          allDates.add(DateTime(date.year, date.month, date.day));
        } catch (e) {
          continue;
        }
      }
    }
    
    // Add dates from preapproved entries
    for (var entry in preapprovedEntries) {
      if (entry.fromDate.isNotEmpty) {
        try {
          final date = DateTime.parse(entry.fromDate.split(' ')[0]);
          allDates.add(DateTime(date.year, date.month, date.day));
        } catch (e) {
          continue;
        }
      }
    }
    
    return allDates.length;
  }
}


















// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:get/get.dart';
// import 'package:visitor_management_system/Controller/app_constants.dart';
// import 'package:visitor_management_system/Model/emp_reports_model.dart';

// class EmpReportsService extends GetxController {
//   static EmpReportsService get instance => Get.find();

//   final RxBool isLoading = false.obs;
//   final Rx<VisitorReport?> visitorReport = Rx<VisitorReport?>(null);
//   final RxString errorMessage = ''.obs;

//   Future<void> fetchVisitorReports() async {
//     try {
//       isLoading.value = true;
//       errorMessage.value = '';

//       final response = await http.get(
//         Uri.parse('${AppConstants.baseUrl}${AppConstants.visitorReportsUrl}'),
//         headers: {
//           'Content-Type': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> responseData = json.decode(response.body);
        
//         // Handle both string and boolean status values
//         final status = responseData['status'];
//         final isSuccess = status is bool ? status : (status is String ? status.toLowerCase() == 'success' : false);
        
//         if (isSuccess) {
//           visitorReport.value = VisitorReport.fromJson(responseData);
//         } else {
//           final message = responseData['message'] ?? 'Failed to fetch reports';
//           throw Exception(message is String ? message : message.toString());
//         }
//       } else {
//         throw Exception('Failed to load reports: ${response.statusCode}');
//       }
//     } catch (e) {
//       errorMessage.value = 'Error: ${e.toString()}';
//       Get.snackbar(
//         'Error',
//         'Failed to fetch reports: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   // Filter entries by date range
//   List<ReportVisitorEntry> filterVisitorEntriesByDateRange(DateTimeRange dateRange) {
//     if (visitorReport.value == null) return [];
    
//     return visitorReport.value!.visitorEntries.where((entry) {
//       if (entry.intime.isEmpty) return false;
      
//       try {
//         final entryDate = DateTime.parse(entry.intime.split(' ')[0]);
//         return entryDate.isAfter(dateRange.start.subtract(const Duration(days: 1))) &&
//                entryDate.isBefore(dateRange.end.add(const Duration(days: 1)));
//       } catch (e) {
//         return false;
//       }
//     }).toList();
//   }

//   List<ReportPreapprovedEntry> filterPreapprovedEntriesByDateRange(DateTimeRange dateRange) {
//     if (visitorReport.value == null) return [];
    
//     return visitorReport.value!.preapprovedEntries.where((entry) {
//       if (entry.fromDate.isEmpty) return false;
      
//       try {
//         final fromDate = DateTime.parse(entry.fromDate.split(' ')[0]);
//         return fromDate.isAfter(dateRange.start.subtract(const Duration(days: 1))) &&
//                fromDate.isBefore(dateRange.end.add(const Duration(days: 1)));
//       } catch (e) {
//         return false;
//       }
//     }).toList();
//   }

//   // Calculate summary statistics
//   Map<String, dynamic> calculateSummary(List<ReportVisitorEntry> entries, List<ReportPreapprovedEntry> preapprovedEntries) {
//     int totalVisitors = entries.fold(0, (sum, entry) => sum + entry.noOfPerson);
//     int totalPreapproved = preapprovedEntries.fold(0, (sum, entry) => sum + entry.noOfPerson);
    
//     int approvedVisitors = entries.where((entry) => entry.status.toLowerCase() == 'approved').fold(0, (sum, entry) => sum + entry.noOfPerson);
//     int pendingVisitors = entries.where((entry) => entry.status.toLowerCase() == 'pending').fold(0, (sum, entry) => sum + entry.noOfPerson);
    
//     int totalAllVisitors = totalVisitors + totalPreapproved;
//     int totalApproved = approvedVisitors + totalPreapproved; // Preapproved are automatically approved
    
//     // Calculate average daily visitors
//     final days = _getNumberOfDays(entries, preapprovedEntries);
//     double avgDaily = days > 0 ? totalAllVisitors / days : 0;

//     return {
//       'totalVisitors': totalAllVisitors,
//       'approved': totalApproved,
//       'pending': pendingVisitors,
//       'avgDaily': avgDaily,
//     };
//   }

//   int _getNumberOfDays(List<ReportVisitorEntry> entries, List<ReportPreapprovedEntry> preapprovedEntries) {
//     final allDates = <DateTime>{};
    
//     // Add dates from visitor entries
//     for (var entry in entries) {
//       if (entry.intime.isNotEmpty) {
//         try {
//           final date = DateTime.parse(entry.intime.split(' ')[0]);
//           allDates.add(DateTime(date.year, date.month, date.day));
//         } catch (e) {
//           continue;
//         }
//       }
//     }
    
//     // Add dates from preapproved entries
//     for (var entry in preapprovedEntries) {
//       if (entry.fromDate.isNotEmpty) {
//         try {
//           final date = DateTime.parse(entry.fromDate.split(' ')[0]);
//           allDates.add(DateTime(date.year, date.month, date.day));
//         } catch (e) {
//           continue;
//         }
//       }
//     }
    
//     return allDates.length;
//   }
// }