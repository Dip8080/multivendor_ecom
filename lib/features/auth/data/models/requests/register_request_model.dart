/// JSON request body for `POST /auth/register` (`role = "user"`).
class RegisterRequestModel {
  const RegisterRequestModel({
    required this.name,
    required this.email,
    required this.password,
    this.role = 'user',
  });

  final String name;
  final String email;
  final String password;
  final String role;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    };
  }
}
