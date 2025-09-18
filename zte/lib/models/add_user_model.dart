// Updated RegisterResponse model without refreshToken
class RegisterResponse {
  final bool success;
  final String message;
  final User? user; // Made nullable for safety
  final String? token; // Made nullable for safety

  RegisterResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? 'Unknown error',
      user: json['data'] != null && json['data']['user'] != null 
          ? User.fromJson(json['data']['user']) 
          : null,
      token: json['data'] != null ? json['data']['token'] : null,
    );
  }
}

class User {
  User();
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User();
  }
}