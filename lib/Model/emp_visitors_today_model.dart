//corrected and API working with all the details--------------------------------
class TodayVisitor {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String visitorPassNo;
  final DateTime intime;
  final DateTime? outtime;
  final String personToVisit;
  final String roomName;
  final String status;
  final int noOfPerson;
  final String vehicleNo;
  final String street1;
  final String street2;
  final String country;
  final String state;
  final String city;
  final String idType;
  final String aadhaarcard;
  final String pancard;
  final String voterId;
  final String other;
  final String natureOfWork;
  final String otpEntered;
  final String photo;

  TodayVisitor({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.visitorPassNo,
    required this.intime,
    this.outtime,
    required this.personToVisit,
    required this.roomName,
    required this.status,
    required this.noOfPerson,
    required this.vehicleNo,
    required this.street1,
    required this.street2,
    required this.country,
    required this.state,
    required this.city,
    required this.idType,
    required this.aadhaarcard,
    required this.pancard,
    required this.voterId,
    required this.other,
    required this.natureOfWork,
    required this.otpEntered,
    required this.photo,
  });

  factory TodayVisitor.fromJson(Map<String, dynamic> json) {
    // Handle intime - parse only if not empty string
    DateTime parseIntime() {
      final intimeStr = json['intime']?.toString() ?? '';
      if (intimeStr.isEmpty) {
        return DateTime.now();
      }
      try {
        return DateTime.parse(intimeStr);
      } catch (e) {
        return DateTime.now();
      }
    }

    // Handle outtime - parse only if not empty string and not null
    DateTime? parseOuttime() {
      final outtimeStr = json['outtime']?.toString();
      if (outtimeStr == null || outtimeStr.isEmpty) {
        return null;
      }
      try {
        return DateTime.parse(outtimeStr);
      } catch (e) {
        return null;
      }
    }

    return TodayVisitor(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      visitNo: json['visit_no']?.toString() ?? '',
      visitorName: json['visitor_name']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      visitorPassNo: json['visitor_pass_no']?.toString() ?? '',
      intime: parseIntime(),
      outtime: parseOuttime(),
      personToVisit: json['person_to_visit']?.toString() ?? '',
      roomName: json['room_name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      noOfPerson: json['no_of_person'] is int ? json['no_of_person'] : int.tryParse(json['no_of_person']?.toString() ?? '0') ?? 0,
      vehicleNo: json['vehicle_no']?.toString() ?? '',
      street1: json['street1']?.toString() ?? '',
      street2: json['street2']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      idType: json['id_type']?.toString() ?? '',
      aadhaarcard: json['aadhaarcard']?.toString() ?? '',
      pancard: json['pancard']?.toString() ?? '',
      voterId: json['voter_id']?.toString() ?? '',
      other: json['other']?.toString() ?? '',
      natureOfWork: json['nature_of_work']?.toString() ?? '',
      otpEntered: json['otp_entered']?.toString() ?? '',
      photo: json['photo']?.toString() ?? '',
    );
  }
}

class TodayVisitorResponse {
  final bool success;
  final List<TodayVisitor> entries;
  final String? message;

  TodayVisitorResponse({
    required this.success,
    required this.entries,
    this.message,
  });

  factory TodayVisitorResponse.fromJson(Map<String, dynamic> json) {
    List<TodayVisitor> entries = [];
    
    // Handle different possible JSON structures
    if (json['entries'] != null && json['entries'] is List) {
      for (var entry in json['entries']) {
        if (entry is Map<String, dynamic>) {
          try {
            entries.add(TodayVisitor.fromJson(entry));
          } catch (e) {
            // Skip invalid entries but continue processing others
            print('Error parsing visitor entry: $e');
          }
        }
      }
    } else if (json['data'] != null && json['data'] is List) {
      for (var entry in json['data']) {
        if (entry is Map<String, dynamic>) {
          try {
            entries.add(TodayVisitor.fromJson(entry));
          } catch (e) {
            // Skip invalid entries but continue processing others
            print('Error parsing visitor entry: $e');
          }
        }
      }
    }

    // Handle different success indicators
    bool success = false;
    if (json['status'] is bool) {
      success = json['status'] as bool;
    } else if (json['status'] is String) {
      success = (json['status'] as String).toLowerCase() == 'success';
    } else if (json['success'] is bool) {
      success = json['success'] as bool;
    } else if (json['success'] is String) {
      success = (json['success'] as String).toLowerCase() == 'true';
    }

    return TodayVisitorResponse(
      success: success,
      entries: entries,
      message: json['message']?.toString(),
    );
  }
}







// class TodayVisitor {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo;
//   final DateTime intime;
//   final DateTime? outtime;
//   final String personToVisit;
//   final String roomName;
//   final String status;
//   final int noOfPerson;
//   final String vehicleNo;
//   final String street1;
//   final String street2;
//   final String country;
//   final String state;
//   final String city;
//   final String idType;
//   final String aadhaarcard;
//   final String pancard;
//   final String voterId;
//   final String other;
//   final String natureOfWork;
//   final String otpEntered;
//   final String photo;

//   TodayVisitor({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     required this.intime,
//     this.outtime,
//     required this.personToVisit,
//     required this.roomName,
//     required this.status,
//     required this.noOfPerson,
//     required this.vehicleNo,
//     required this.street1,
//     required this.street2,
//     required this.country,
//     required this.state,
//     required this.city,
//     required this.idType,
//     required this.aadhaarcard,
//     required this.pancard,
//     required this.voterId,
//     required this.other,
//     required this.natureOfWork,
//     required this.otpEntered,
//     required this.photo,
//   });

//   factory TodayVisitor.fromJson(Map<String, dynamic> json) {
//     return TodayVisitor(
//       id: json['id'] ?? 0,
//       visitNo: json['visit_no'] ?? '',
//       visitorName: json['visitor_name'] ?? '',
//       mobile: json['mobile'] ?? '',
//       email: json['email'] ?? '',
//       visitorPassNo: json['visitor_pass_no'] ?? '',
//       intime: DateTime.parse(json['intime'] ?? DateTime.now().toString()),
//       outtime: json['outtime'] != null ? DateTime.parse(json['outtime']) : null,
//       personToVisit: json['person_to_visit'] ?? '',
//       roomName: json['room_name'] ?? '',
//       status: json['status'] ?? '',
//       noOfPerson: json['no_of_person'] ?? 0,
//       vehicleNo: json['vehicle_no'] ?? '',
//       street1: json['street1'] ?? '',
//       street2: json['street2'] ?? '',
//       country: json['country'] ?? '',
//       state: json['state'] ?? '',
//       city: json['city'] ?? '',
//       idType: json['id_type'] ?? '',
//       aadhaarcard: json['aadhaarcard'] ?? '',
//       pancard: json['pancard'] ?? '',
//       voterId: json['voter_id'] ?? '',
//       other: json['other'] ?? '',
//       natureOfWork: json['nature_of_work'] ?? '',
//       otpEntered: json['otp_entered'] ?? '',
//       photo: json['photo'] ?? '',
//     );
//   }
// }

// class TodayVisitorResponse {
//   final bool success;
//   final List<TodayVisitor> entries;
//   final String? message;

//   TodayVisitorResponse({
//     required this.success,
//     required this.entries,
//     this.message,
//   });

//   factory TodayVisitorResponse.fromJson(Map<String, dynamic> json) {
//     List<TodayVisitor> entries = [];
//     if (json['entries'] != null) {
//       entries = (json['entries'] as List)
//           .map((entry) => TodayVisitor.fromJson(entry))
//           .toList();
//     }

//     return TodayVisitorResponse(
//       success: json['status'] == 'success',
//       entries: entries,
//       message: json['message'],
//     );
//   }
// }