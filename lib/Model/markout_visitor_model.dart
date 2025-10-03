class MarkoutVisitor {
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

  MarkoutVisitor({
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

  factory MarkoutVisitor.fromJson(Map<String, dynamic> json) {
    return MarkoutVisitor(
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

class MarkoutVisitorResponse {
  final String status;
  final List<MarkoutVisitor> entries;

  MarkoutVisitorResponse({
    required this.status,
    required this.entries,
  });

  factory MarkoutVisitorResponse.fromJson(Map<String, dynamic> json) {
    var entriesJson = json['entries'] as List? ?? [];
    List<MarkoutVisitor> entries = entriesJson
        .map((entryJson) => MarkoutVisitor.fromJson(entryJson))
        .where((visitor) => visitor.status == 'in') // Changed from 'mark_in' to 'in'
        .toList();

    return MarkoutVisitorResponse(
      status: json['status']?.toString() ?? 'error',
      entries: entries,
    );
  }
}








// class MarkoutVisitor {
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

//   MarkoutVisitor({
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

//   factory MarkoutVisitor.fromJson(Map<String, dynamic> json) {
//     return MarkoutVisitor(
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

// class MarkoutVisitorResponse {
//   final String status;
//   final List<MarkoutVisitor> entries;

//   MarkoutVisitorResponse({
//     required this.status,
//     required this.entries,
//   });

//   factory MarkoutVisitorResponse.fromJson(Map<String, dynamic> json) {
//     var entriesJson = json['entries'] as List? ?? [];
//     List<MarkoutVisitor> entries = entriesJson
//         .map((entryJson) => MarkoutVisitor.fromJson(entryJson))
//         .where((visitor) => visitor.status == 'mark_in')
//         .toList();

//     return MarkoutVisitorResponse(
//       status: json['status']?.toString() ?? 'error',
//       entries: entries,
//     );
//   }
// }