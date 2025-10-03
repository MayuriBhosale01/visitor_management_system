
//All things are working image also
class CreateVisitorModel {
  final String name;
  final String mobile;
  final String email;
  final String street1;
  final String street2;
  final String? country;
  final int? countryId;
  final String? state;
  final int? stateId;
  final String? city;
  final int? cityId;
  final String? newCity; // For adding new cities
  final String? idType;
  final String? aadhaarcard;
  final String? pancard;
  final String? voterId;
  final String? photo; // Will be base64 encoded

  CreateVisitorModel({
    required this.name,
    required this.mobile,
    required this.email,
    required this.street1,
    required this.street2,
    this.country,
    this.countryId,
    this.state,
    this.stateId,
    this.city,
    this.cityId,
    this.newCity,
    this.idType,
    this.aadhaarcard,
    this.pancard,
    this.voterId,
    this.photo,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile': mobile,
      'email': email,
      'street1': street1,
      'street2': street2,
      'country': country,
      'country_id': countryId,
      'state': state,
      'state_id': stateId,
      'city': city,
      'city_id': cityId,
      'new_city': newCity,
      'id_type': idType,
      'aadhaarcard': aadhaarcard,
      'pancard': pancard,
      'voter_id': voterId,
      'photo': photo,
    };
  }
}

class IdTypeOption {
  final String key;
  final String label;
  final String inputField;

  IdTypeOption({
    required this.key,
    required this.label,
    required this.inputField,
  });

  factory IdTypeOption.fromJson(Map<String, dynamic> json) {
    return IdTypeOption(
      key: json['key'],
      label: json['label'],
      inputField: json['input_field'],
    );
  }
}

class LocationOption {
  final int id;
  final String name;
  final int? countryId;
  final int? stateId;

  LocationOption({
    required this.id,
    required this.name,
    this.countryId,
    this.stateId,
  });
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
  
  factory LocationOption.fromJson(Map<String, dynamic> json) {
    return LocationOption(
      id: json['id'],
      name: json['name'],
      countryId: json['country_id'],
      stateId: json['state_id'],
    );
  }
  
  int? get parentId => countryId ?? stateId;
}














// class CreateVisitorModel {
//   final String name;
//   final String mobile;
//   final String email;
//   final String street1;
//   final String street2;
//   final String? country;
//   final int? countryId;
//   final String? state;
//   final int? stateId;
//   final String? city;
//   final int? cityId;
//   final String? newCity; // For adding new cities
//   final String? idType;
//   final String? aadhaarcard;
//   final String? pancard;
//   final String? voterId;
//   final String? photo; // Will be base64 encoded

//   CreateVisitorModel({
//     required this.name,
//     required this.mobile,
//     required this.email,
//     required this.street1,
//     required this.street2,
//     this.country,
//     this.countryId,
//     this.state,
//     this.stateId,
//     this.city,
//     this.cityId,
//     this.newCity,
//     this.idType,
//     this.aadhaarcard,
//     this.pancard,
//     this.voterId,
//     this.photo,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'name': name,
//       'mobile': mobile,
//       'email': email,
//       'street1': street1,
//       'street2': street2,
//       'country': country,
//       'country_id': countryId,
//       'state': state,
//       'state_id': stateId,
//       'city': city,
//       'city_id': cityId,
//       'new_city': newCity,
//       'id_type': idType,
//       'aadhaarcard': aadhaarcard,
//       'pancard': pancard,
//       'voter_id': voterId,
//       'photo': photo,
//     };
//   }
// }

// class IdTypeOption {
//   final String key;
//   final String label;
//   final String inputField;

//   IdTypeOption({
//     required this.key,
//     required this.label,
//     required this.inputField,
//   });

//   factory IdTypeOption.fromJson(Map<String, dynamic> json) {
//     return IdTypeOption(
//       key: json['key'],
//       label: json['label'],
//       inputField: json['input_field'],
//     );
//   }
// }

// class LocationOption {
//   final int id;
//   final String name;
//   final int? countryId;
//   final int? stateId;

//   LocationOption({
//     required this.id,
//     required this.name,
//     this.countryId,
//     this.stateId,
//   });
  
//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is LocationOption &&
//           runtimeType == other.runtimeType &&
//           id == other.id;

//   @override
//   int get hashCode => id.hashCode;
  
//   factory LocationOption.fromJson(Map<String, dynamic> json) {
//     return LocationOption(
//       id: json['id'],
//       name: json['name'],
//       countryId: json['country_id'],
//       stateId: json['state_id'],
//     );
//   }
  
//   int? get parentId => countryId ?? stateId;
// }

