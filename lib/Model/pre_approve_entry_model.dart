// //working api with country,state,city,visit type,employee,create------------------------------------------------------
class LocationOption {
  final int id;
  final String name;

  LocationOption({
    required this.id,
    required this.name,
  });

  factory LocationOption.fromJson(Map<String, dynamic> json) {
    return LocationOption(
      id: _parseInt(json['id']),
      name: _parseString(json['name']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  @override
  String toString() {
    return name;
  }

  // Helper methods for safe parsing
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }
}

class PersonToMeet {
  final int id;
  final String name;
  final String email;
  final String department;
  final String phone;
  final bool isActive;

  PersonToMeet({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.phone,
    required this.isActive,
  });

  factory PersonToMeet.fromJson(Map<String, dynamic> json) {
    return PersonToMeet(
      id: _parseInt(json['id']),
      name: _parseString(json['name']),
      email: _parseString(json['email']),
      department: _parseString(json['department']),
      phone: _parseString(json['phone']),
      isActive: _parseBool(json['is_active'] ?? json['isActive']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'department': department,
      'phone': phone,
      'is_active': isActive,
    };
  }

  @override
  String toString() {
    return name;
  }

  // Helper methods for safe parsing
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value == 1;
    if (value is double) return value == 1.0;
    return false;
  }
}

class VisitTypeOption {
  final String key;
  final String label;

  VisitTypeOption({
    required this.key,
    required this.label,
  });

  factory VisitTypeOption.fromJson(Map<String, dynamic> json) {
    return VisitTypeOption(
      key: _parseString(json['key']),
      label: _parseString(json['label']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'label': label,
    };
  }

  @override
  String toString() {
    return label;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }
}

class PreApproveEntryModel {
  final String name;
  final String mobile;
  final String email;
  final int numberOfPersons;
  final String vehicleNumber;
  final String street1;
  final String street2;
  final int countryId;
  final int stateId;
  final int cityId;
  final String visitType;
  final int personToMeetId;
  final String natureOfVisit;
  final String roomAssigned;
  final bool isAlumni;
  final String? organization;
  final String? photoPath;
  final DateTime fromDate; // Add this
  final DateTime toDate;   // Add this
  

  PreApproveEntryModel({
    required this.name,
    required this.mobile,
    required this.email,
    required this.numberOfPersons,
    required this.vehicleNumber,
    required this.street1,
    required this.street2,
    required this.countryId,
    required this.stateId,
    required this.cityId,
    required this.visitType,
    required this.personToMeetId,
    required this.natureOfVisit,
    required this.roomAssigned,
    required this.isAlumni,
    this.organization,
    this.photoPath,
    required this.fromDate, // Add this
    required this.toDate,   // Add this
  });

  Map<String, dynamic> toJson() {
    return {
      'visitor_id': name, // or whatever you determine visitor_id should be
      //'name': name,
      'mobile': mobile,
      'email': email,
      'no_of_person': numberOfPersons, // Note: Changed to match backend
      'vehicle_no': vehicleNumber, // Note: Changed to match backend
      'street1': street1,
      'street2': street2,
      'country_id': countryId,
      'state_id': stateId,
      'city_id': cityId,
      'visit_type': visitType,
      'person_to_visit': personToMeetId, // Note: Changed to match backend
      'nature_of_work': natureOfVisit, // Note: Changed to match backend
      'room_assigned': roomAssigned,
      'is_alumni': isAlumni,
      'organization': organization,
      'from_date': _formatDateForBackend(fromDate), // Use formatted date
      'to_date': _formatDateForBackend(toDate),     // Use formatted date
      if (photoPath != null) 'photo': photoPath,
    };
  }

  // Helper method to format date for backend (YYYY-MM-DD HH:MM:SS)
  String _formatDateForBackend(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
           '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
  }

  factory PreApproveEntryModel.fromJson(Map<String, dynamic> json) {
    return PreApproveEntryModel(
      name: _parseString(json['name']),
      mobile: _parseString(json['mobile']),
      email: _parseString(json['email']),
      numberOfPersons: _parseInt(json['number_of_persons']),
      vehicleNumber: _parseString(json['vehicle_number']),
      street1: _parseString(json['street1']),
      street2: _parseString(json['street2']),
      countryId: _parseInt(json['country_id']),
      stateId: _parseInt(json['state_id']),
      cityId: _parseInt(json['city_id']),
      visitType: _parseString(json['visit_type']),
      personToMeetId: _parseInt(json['person_to_meet_id']),
      natureOfVisit: _parseString(json['nature_of_visit']),
      roomAssigned: _parseString(json['room_assigned']),
      isAlumni: _parseBool(json['is_alumni']),
      organization: _parseString(json['organization']),
      fromDate: DateTime.parse(_parseString(json['from_date'])), // Add this
      toDate: DateTime.parse(_parseString(json['to_date'])),     // Add this
      photoPath: _parseString(json['photo']),
    );
  }

  // Helper methods for safe parsing
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value == 1;
    if (value is double) return value == 1.0;
    return false;
  }
}

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final List<T>? items;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.items,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic) fromJsonT) {
    return ApiResponse<T>(
      success: json['status'] == 'success',
      message: _parseString(json['message']),
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      items: json['data'] is List ? (json['data'] as List).map((item) => fromJsonT(item)).toList() : null,
    );
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }
}

class ErrorResponse {
  final int statusCode;
  final String message;
  final dynamic error;

  ErrorResponse({
    required this.statusCode,
    required this.message,
    this.error,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return ErrorResponse(
      statusCode: _parseInt(json['statusCode']),
      message: _parseString(json['message']),
      error: json['error'],
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return value.toString();
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    return value.toString();
  }
}


