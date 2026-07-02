class AuthSessionEntity {
  final String accessToken;
  final String refreshToken;
  final int userId;
  final String email;
  final bool isConfirmed;

  const AuthSessionEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.email,
    required this.isConfirmed,
  });
}
