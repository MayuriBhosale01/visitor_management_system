class UpcomingVisit {
  final int? id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String email;
  final String visitorPassNo;
  final String intime;
  final String outtime;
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

  UpcomingVisit({
    this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.email,
    required this.visitorPassNo,
    required this.intime,
    required this.outtime,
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

  factory UpcomingVisit.fromVisitorEntry(Map<String, dynamic> json) {
    return UpcomingVisit(
      id: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorName: _parseString(json['visitor_name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      visitorPassNo: _parseString(json['visitor_pass_no']),
      intime: _parseString(json['intime']),
      outtime: _parseString(json['outtime']),
      personToVisit: _parseString(json['person_to_visit']),
      roomName: _parseString(json['room_name']),
      status: _parseString(json['status']),
      noOfPerson: _parseInt(json['no_of_person']),
      vehicleNo: _parseString(json['vehicle_no']),
      street1: _parseString(json['street1']),
      street2: _parseString(json['street2']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
      city: _parseString(json['city']),
      idType: _parseString(json['id_type']),
      aadhaarcard: _parseString(json['aadhaarcard']),
      pancard: _parseString(json['pancard']),
      voterId: _parseString(json['voter_id']),
      other: _parseString(json['other']),
      natureOfWork: _parseString(json['nature_of_work']),
      otpEntered: _parseString(json['otp_entered']),
      photo: _parseString(json['photo']),
    );
  }

  factory UpcomingVisit.fromPreapprovedEntry(Map<String, dynamic> json) {
    return UpcomingVisit(
      id: _parseInt(json['id']),
      visitNo: _parseString(json['visit_no']),
      visitorName: _parseString(json['visitor_name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      visitorPassNo: '',
      intime: _parseString(json['from_date']),
      outtime: _parseString(json['to_date']),
      personToVisit: _parseString(json['person_to_visit_name']),
      roomName: '',
      status: _parseString(json['status']),
      noOfPerson: _parseInt(json['no_of_person']),
      vehicleNo: _parseString(json['vehicle_no']),
      street1: _parseString(json['street1']),
      street2: _parseString(json['street2']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
      city: _parseString(json['city']),
      idType: '',
      aadhaarcard: '',
      pancard: '',
      voterId: '',
      other: '',
      natureOfWork: _parseString(json['nature_of_work']),
      otpEntered: '',
      photo: '',
    );
  }

  // Helper methods to handle type conversion
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        return 0;
      }
    }
    if (value is double) return value.toInt();
    if (value is bool) return value ? 1 : 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'visit_no': visitNo,
      'visitor_name': visitorName,
      'mobile': mobile,
      'email': email,
      'visitor_pass_no': visitorPassNo,
      'intime': intime,
      'outtime': outtime,
      'person_to_visit': personToVisit,
      'room_name': roomName,
      'status': status,
      'no_of_person': noOfPerson,
      'vehicle_no': vehicleNo,
      'street1': street1,
      'street2': street2,
      'country': country,
      'state': state,
      'city': city,
      'id_type': idType,
      'aadhaarcard': aadhaarcard,
      'pancard': pancard,
      'voter_id': voterId,
      'other': other,
      'nature_of_work': natureOfWork,
      'otp_entered': otpEntered,
      'photo': photo,
    };
  }
}

class UpcomingVisitsResponse {
  final List<UpcomingVisit> visitorEntries;
  final List<UpcomingVisit> preapprovedEntries;
  final String? error;

  UpcomingVisitsResponse({
    required this.visitorEntries,
    required this.preapprovedEntries,
    this.error,
  });

  factory UpcomingVisitsResponse.fromJson(Map<String, dynamic> json) {
    try {
      List<UpcomingVisit> visitorEntries = [];
      List<UpcomingVisit> preapprovedEntries = [];

      // Safely parse visitor entries
      if (json['visitor_entries'] is List) {
        for (var item in json['visitor_entries']) {
          if (item is Map<String, dynamic>) {
            try {
              visitorEntries.add(UpcomingVisit.fromVisitorEntry(item));
            } catch (e) {
              print('Error parsing visitor entry: $e');
            }
          }
        }
      }

      // Safely parse preapproved entries
      if (json['preapproved_entries'] is List) {
        for (var item in json['preapproved_entries']) {
          if (item is Map<String, dynamic>) {
            try {
              preapprovedEntries.add(UpcomingVisit.fromPreapprovedEntry(item));
            } catch (e) {
              print('Error parsing preapproved entry: $e');
            }
          }
        }
      }

      return UpcomingVisitsResponse(
        visitorEntries: visitorEntries,
        preapprovedEntries: preapprovedEntries,
      );
    } catch (e) {
      print('Error in UpcomingVisitsResponse.fromJson: $e');
      return UpcomingVisitsResponse(
        visitorEntries: [],
        preapprovedEntries: [],
        error: 'Failed to parse response: $e',
      );
    }
  }

  factory UpcomingVisitsResponse.withError(String error) {
    return UpcomingVisitsResponse(
      visitorEntries: [],
      preapprovedEntries: [],
      error: error,
    );
  }
}