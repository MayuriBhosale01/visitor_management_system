// //working code with oneSignal / PlayerId Generated and Shared to backend------------29/08/2025---------
class LoginResponse {
  final int userId;
  final String name;
  final String email;
  final String role;
  final String? playerId;

  LoginResponse({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    this.playerId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      playerId: json['player_id'],
    );
  }
}

