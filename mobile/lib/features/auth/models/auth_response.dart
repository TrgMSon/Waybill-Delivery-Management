class AuthResponse {
  final bool success;
  final String message;
  final String? role;

  const AuthResponse({required this.success, required this.message, this.role});
}
