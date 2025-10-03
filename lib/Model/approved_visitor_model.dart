// // //api is working with approved visitors, markin data is storing in the backend-------------without print api----------
class ApprovedVisitor {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String visitorPassNo;
  final String? inTime;
  final String? outTime;
  final String personToVisit;
  final String roomName;
  final String status;
  final int noOfPerson;
  final String vehicleNo;
  final String photoUrl;

  ApprovedVisitor({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.visitorPassNo,
    this.inTime,
    this.outTime,
    required this.personToVisit,
    required this.roomName,
    required this.status,
    required this.noOfPerson,
    required this.vehicleNo,
    required this.photoUrl,
  });

  factory ApprovedVisitor.fromJson(Map<String, dynamic> json) {
    return ApprovedVisitor(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      visitNo: json['visit_no']?.toString() ?? '',
      visitorName: json['visitor_name']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      visitorPassNo: json['visitor_pass_no']?.toString() ?? '',
      inTime: json['intime']?.toString(),
      outTime: json['outtime']?.toString(),
      personToVisit: json['person_to_visit']?.toString() ?? '',
      roomName: json['room_name']?.toString() ?? '',
      status: json['status']?.toString()?.toLowerCase() ?? '',
      noOfPerson: json['no_of_person'] is int ? json['no_of_person'] : int.tryParse(json['no_of_person'].toString()) ?? 0,
      vehicleNo: json['vehicle_no']?.toString() ?? '',
      photoUrl: json['photo']?.toString() ?? '',
    );
  }
}

class ApprovedVisitorResponse {
  final String status;
  final List<ApprovedVisitor> entries;

  ApprovedVisitorResponse({
    required this.status,
    required this.entries,
  });

  factory ApprovedVisitorResponse.fromJson(Map<String, dynamic> json) {
    var entriesJson = json['entries'] as List? ?? [];
    List<ApprovedVisitor> entries = entriesJson
        .map((entryJson) => ApprovedVisitor.fromJson(entryJson))
        .where((visitor) => visitor.status == 'approved' || visitor.status == 'mark_in')
        .toList();

    return ApprovedVisitorResponse(
      status: json['status']?.toString() ?? 'error',
      entries: entries,
    );
  }
}















// // // //api is working with approved visitors, markin data is storing in the backend-----------------------
// class ApprovedVisitor {
//   final int id;
//   final String visitNo;
//   final String visitorName;
//   final String mobile;
//   final String email;
//   final String visitorPassNo;
//   final String? inTime;
//   final String? outTime;
//   final String personToVisit;
//   final String roomName;
//   final String status;
//   final int noOfPerson;
//   final String vehicleNo;
//   final String photoUrl;

//   ApprovedVisitor({
//     required this.id,
//     required this.visitNo,
//     required this.visitorName,
//     required this.mobile,
//     required this.email,
//     required this.visitorPassNo,
//     this.inTime,
//     this.outTime,
//     required this.personToVisit,
//     required this.roomName,
//     required this.status,
//     required this.noOfPerson,
//     required this.vehicleNo,
//     required this.photoUrl,
//   });

//   factory ApprovedVisitor.fromJson(Map<String, dynamic> json) {
//     return ApprovedVisitor(
//       id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
//       visitNo: json['visit_no']?.toString() ?? '',
//       visitorName: json['visitor_name']?.toString() ?? '',
//       mobile: json['mobile']?.toString() ?? '',
//       email: json['email']?.toString() ?? '',
//       visitorPassNo: json['visitor_pass_no']?.toString() ?? '',
//       inTime: json['intime']?.toString(),
//       outTime: json['outtime']?.toString(),
//       personToVisit: json['person_to_visit']?.toString() ?? '',
//       roomName: json['room_name']?.toString() ?? '',
//       status: json['status']?.toString()?.toLowerCase() ?? '',
//       noOfPerson: json['no_of_person'] is int ? json['no_of_person'] : int.tryParse(json['no_of_person'].toString()) ?? 0,
//       vehicleNo: json['vehicle_no']?.toString() ?? '',
//       photoUrl: json['photo']?.toString() ?? '',
//     );
//   }
// }

// class ApprovedVisitorResponse {
//   final String status;
//   final List<ApprovedVisitor> entries;

//   ApprovedVisitorResponse({
//     required this.status,
//     required this.entries,
//   });

//   factory ApprovedVisitorResponse.fromJson(Map<String, dynamic> json) {
//     var entriesJson = json['entries'] as List? ?? [];
//     List<ApprovedVisitor> entries = entriesJson
//         .map((entryJson) => ApprovedVisitor.fromJson(entryJson))
//         .where((visitor) => visitor.status == 'approved' || visitor.status == 'mark_in')
//         .toList();

//     return ApprovedVisitorResponse(
//       status: json['status']?.toString() ?? 'error',
//       entries: entries,
//     );
//   }
// }
