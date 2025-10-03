//api is working properly with rejected visitors data-------------------------------------------------
class RejectedVisitor {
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
  final String? rejectionReason;

  RejectedVisitor({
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
    this.rejectionReason,
  });

  factory RejectedVisitor.fromJson(Map<String, dynamic> json) {
    return RejectedVisitor(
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
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }
}

class RejectedVisitorResponse {
  final String status;
  final List<RejectedVisitor> entries;

  RejectedVisitorResponse({
    required this.status,
    required this.entries,
  });

  factory RejectedVisitorResponse.fromJson(Map<String, dynamic> json) {
    var entriesJson = json['entries'] as List? ?? [];
    List<RejectedVisitor> entries = entriesJson
        .map((entryJson) => RejectedVisitor.fromJson(entryJson))
        .where((visitor) => visitor.status == 'rejected')
        .toList();

    return RejectedVisitorResponse(
      status: json['status']?.toString() ?? 'error',
      entries: entries,
    );
  }
}