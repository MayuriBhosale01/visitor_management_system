class VisitRequest {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String personToVisit;
  final String status;
  final DateTime? inTime;
  final DateTime? outTime;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? vehicleNo;
  final int noOfPerson;
  final bool isPreApproved;

  VisitRequest({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.personToVisit,
    required this.status,
    this.inTime,
    this.outTime,
    this.fromDate,
    this.toDate,
    this.vehicleNo,
    required this.noOfPerson,
    required this.isPreApproved,
  });

  factory VisitRequest.fromVisitorJson(Map<String, dynamic> json) {
    int parseId(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }
    
    int parseNoOfPerson(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 1;
      return 1;
    }
    
    DateTime? parseDateTime(dynamic value) {
      if (value == null || value.toString().isEmpty || value.toString() == "false") return null;
      try {
        return DateTime.parse(value.toString());
      } catch (e) {
        return null;
      }
    }

    String parseStatus(dynamic value) {
      if (value == null || value.toString().isEmpty) return 'Pending';
      final status = value.toString().toLowerCase();
      if (status.contains('waiting')) return 'Waiting Approval';
      if (status.contains('approved')) return 'Approved';
      if (status.contains('rejected')) return 'Rejected';
      if (status.contains('completed')) return 'Completed';
      return value.toString();
    }

    return VisitRequest(
      id: parseId(json['id']),
      visitNo: json['visit_no']?.toString() ?? 'N/A',
      visitorName: json['visitor_name']?.toString() ?? 'Unknown Visitor',
      mobile: json['mobile']?.toString() ?? 'N/A',
      email: json['email']?.toString() ?? 'N/A',
      personToVisit: json['person_to_visit']?.toString() ?? 'Unknown Host',
      status: parseStatus(json['status']),
      inTime: parseDateTime(json['intime']),
      outTime: parseDateTime(json['outtime']),
      vehicleNo: json['vehicle_no']?.toString(),
      noOfPerson: parseNoOfPerson(json['no_of_person']),
      isPreApproved: false,
    );
  }

  factory VisitRequest.fromPreApprovedJson(Map<String, dynamic> json) {
    int parseId(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }
    
    int parseNoOfPerson(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 1;
      return 1;
    }
    
    DateTime? parseDateTime(dynamic value) {
      if (value == null || value.toString().isEmpty || value.toString() == "false") return null;
      try {
        return DateTime.parse(value.toString());
      } catch (e) {
        return null;
      }
    }

    String parseStatus(dynamic value) {
      if (value == null || value.toString().isEmpty) return 'Pending';
      final status = value.toString().toLowerCase();
      if (status.contains('waiting')) return 'Waiting Approval';
      if (status.contains('approved')) return 'Approved';
      if (status.contains('rejected')) return 'Rejected';
      if (status.contains('completed')) return 'Completed';
      return value.toString();
    }

    return VisitRequest(
      id: parseId(json['id']),
      visitNo: json['visit_no']?.toString() ?? 'N/A',
      visitorName: json['visitor_name']?.toString() ?? 'Unknown Visitor',
      mobile: json['mobile']?.toString() ?? 'N/A',
      email: json['email']?.toString() ?? 'N/A',
      personToVisit: json['person_to_visit_name']?.toString() ?? 
                    json['person_to_visit']?.toString() ?? 'Unknown Host',
      status: parseStatus(json['status']),
      fromDate: parseDateTime(json['from_date']),
      toDate: parseDateTime(json['to_date']),
      vehicleNo: json['vehicle_no']?.toString(),
      noOfPerson: parseNoOfPerson(json['no_of_person']),
      isPreApproved: true,
    );
  }
}

class VisitRequestResponse {
  final List<VisitRequest> visitorEntries;
  final List<VisitRequest> preapprovedEntries;

  VisitRequestResponse({
    required this.visitorEntries,
    required this.preapprovedEntries,
  });

  factory VisitRequestResponse.fromJson(Map<String, dynamic> json) {
    List<VisitRequest> visitorEntries = [];
    List<VisitRequest> preapprovedEntries = [];

    print('Raw JSON keys: ${json.keys}'); // Debug print

    // Parse regular visitor entries
    if (json['visitor_entries'] is List) {
      print('Found visitor_entries: ${json['visitor_entries'].length}'); // Debug print
      visitorEntries = (json['visitor_entries'] as List<dynamic>)
          .map((item) => VisitRequest.fromVisitorJson(item))
          .toList();
    } else {
      print('visitor_entries is not a list or missing'); // Debug print
    }

    // Parse pre-approved entries
    if (json['preapproved_entries'] is List) {
      print('Found preapproved_entries: ${json['preapproved_entries'].length}'); // Debug print
      preapprovedEntries = (json['preapproved_entries'] as List<dynamic>)
          .map((item) => VisitRequest.fromPreApprovedJson(item))
          .toList();
    } else {
      print('preapproved_entries is not a list or missing'); // Debug print
    }

    return VisitRequestResponse(
      visitorEntries: visitorEntries,
      preapprovedEntries: preapprovedEntries,
    );
  }
}







