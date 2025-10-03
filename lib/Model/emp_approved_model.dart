class ApprovedVisitor {
  final int id;
  final String visitNo;
  final String visitorName;
  final String mobile;
  final String visitDate;
  final String purpose;
  final String status;
  final String? photoUrl;

  ApprovedVisitor({
    required this.id,
    required this.visitNo,
    required this.visitorName,
    required this.mobile,
    required this.visitDate,
    required this.purpose,
    required this.status,
    this.photoUrl,
  });

  factory ApprovedVisitor.fromJson(Map<String, dynamic> json) {
    return ApprovedVisitor(
      id: json['id'],
      visitNo: json['visit_no'] ?? '',
      visitorName: json['visitor_name'] ?? '',
      mobile: json['mobile'] ?? '',
      visitDate: json['intime'] ?? '',
      purpose: json['nature_of_work'] ?? '',
      status: json['status'] ?? '',
      photoUrl: json['photo'],
    );
  }
}