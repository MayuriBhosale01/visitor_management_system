class UserProfile {
  final String name;
  final String email;
  final String group;
  final String? image;
  final String? employeeId;
  final String? mobile;
  final String? dob;
  final String? jobTitle;

  UserProfile({
    required this.name,
    required this.email,
    required this.group,
    this.image,
    this.employeeId,
    this.mobile,
    this.dob,
    this.jobTitle,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      group: json['group'] ?? 'User',
      image: json['image'],
      employeeId: json['employee_id'],
      mobile: json['mobile'],
      dob: json['dob'],
      jobTitle: json['job_title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'group': group,
      'image': image,
      'employee_id': employeeId,
      'mobile': mobile,
      'dob': dob,
      'job_title': jobTitle,
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? group,
    String? image,
    String? employeeId,
    String? mobile,
    String? dob,
    String? jobTitle,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      group: group ?? this.group,
      image: image ?? this.image,
      employeeId: employeeId ?? this.employeeId,
      mobile: mobile ?? this.mobile,
      dob: dob ?? this.dob,
      jobTitle: jobTitle ?? this.jobTitle,
    );
  }
}


















// class UserProfile {
//   final String name;
//   final String email;
//   final String group;
//   final String? image;
//   final String? employeeId;
//   final String? dob;
//   final String? mobile;
//   final String? jobTitle;

//   UserProfile({
//     required this.name,
//     required this.email,
//     required this.group,
//     this.image,
//     this.employeeId,
//     this.dob,
//     this.mobile,
//     this.jobTitle,
//   });

//   factory UserProfile.fromJson(Map<String, dynamic> json) {
//     return UserProfile(
//       name: json['name'] ?? '',
//       email: json['email'] ?? '',
//       group: json['group'] ?? '',
//       image: json['image'],
//       employeeId: json['employee_id'],
//       dob: json['dob'],
//       mobile: json['mobile'],
//       jobTitle: json['job_title'],
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'name': name,
//       'email': email,
//       'group': group,
//       'image': image,
//       'employee_id': employeeId,
//       'dob': dob,
//       'mobile': mobile,
//       'job_title': jobTitle,
//     };
//   }

//   UserProfile copyWith({
//     String? name,
//     String? email,
//     String? group,
//     String? image,
//     String? employeeId,
//     String? dob,
//     String? mobile,
//     String? jobTitle,
//   }) {
//     return UserProfile(
//       name: name ?? this.name,
//       email: email ?? this.email,
//       group: group ?? this.group,
//       image: image ?? this.image,
//       employeeId: employeeId ?? this.employeeId,
//       dob: dob ?? this.dob,
//       mobile: mobile ?? this.mobile,
//       jobTitle: jobTitle ?? this.jobTitle,
//     );
//   }
// }