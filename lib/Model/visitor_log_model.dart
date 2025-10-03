//api is working and visitor log is also properly working-----------------------------------
import 'package:intl/intl.dart';

class VisitorLog {
  final int id;
  final String visitNo;
  final String name;
  final String mobile;
  final DateTime checkIn;
  final DateTime? checkOut;
  final String? personToVisit;
  final String? roomName;
  final String? photoUrl;

  VisitorLog({
    required this.id,
    required this.visitNo,
    required this.name,
    required this.mobile,
    required this.checkIn,
    this.checkOut,
    this.personToVisit,
    this.roomName,
    this.photoUrl,
  });

  factory VisitorLog.fromJson(Map<String, dynamic> json) {
    try {
      DateTime? parseDateTime(dynamic dateValue) {
        if (dateValue == null) return null;
        final dateString = dateValue.toString();
        if (dateString.isEmpty) return null;

        try {
          return DateTime.parse(dateString);
        } catch (e) {
          try {
            return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateString);
          } catch (e) {
            print('Failed to parse date: $dateString');
            return null;
          }
        }
      }

      final checkIn = parseDateTime(json['intime']) ?? DateTime.now();
      final checkOut = parseDateTime(json['outtime']);

      return VisitorLog(
        id: json['id'] ?? 0,
        visitNo: json['visit_no']?.toString() ?? 'N/A',
        name: json['visitor_name']?.toString() ?? 'Unknown',
        mobile: json['mobile']?.toString() ?? '',
        checkIn: checkIn,
        checkOut: checkOut,
        personToVisit: json['person_to_visit']?.toString(),
        roomName: json['room_name']?.toString(),
        photoUrl: json['photo']?.toString(),
      );
    } catch (e) {
      print('Error creating VisitorLog: $e\nJSON: $json');
      rethrow;
    }
  }
}










// //api is working and visitor log is also properly working-----------------------------------
// import 'package:intl/intl.dart';

// class VisitorLog {
//   final int id;
//   final String visitNo;
//   final String name;
//   final String mobile;
//   final DateTime checkIn;
//   final DateTime? checkOut;
//   final String? personToVisit;
//   final String? roomName;
//   final String? photoUrl;

//   VisitorLog({
//     required this.id,
//     required this.visitNo,
//     required this.name,
//     required this.mobile,
//     required this.checkIn,
//     this.checkOut,
//     this.personToVisit,
//     this.roomName,
//     this.photoUrl,
//   });

//   factory VisitorLog.fromJson(Map<String, dynamic> json) {
//     try {
//       DateTime? parseDateTime(dynamic dateValue) {
//         if (dateValue == null) return null;
//         final dateString = dateValue.toString();
//         if (dateString.isEmpty) return null;

//         try {
//           return DateTime.parse(dateString);
//         } catch (e) {
//           try {
//             return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateString);
//           } catch (e) {
//             print('Failed to parse date: $dateString');
//             return null;
//           }
//         }
//       }

//       final checkIn = parseDateTime(json['intime']) ?? DateTime.now();
//       final checkOut = parseDateTime(json['outtime']);

//       return VisitorLog(
//         id: json['id'] ?? 0,
//         visitNo: json['visit_no']?.toString() ?? 'N/A',
//         name: json['visitor_name']?.toString() ?? 'Unknown',
//         mobile: json['mobile']?.toString() ?? '',
//         checkIn: checkIn,
//         checkOut: checkOut,
//         personToVisit: json['person_to_visit']?.toString(),
//         roomName: json['room_name']?.toString(),
//         photoUrl: json['photo']?.toString(),
//       );
//     } catch (e) {
//       print('Error creating VisitorLog: $e\nJSON: $json');
//       rethrow;
//     }
//   }
// }
