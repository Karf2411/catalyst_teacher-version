import 'package:catalyst/core/keys/api_constant.dart';

class ForgotPasswordRequest {
  final String email;

  ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() => {BodyRequest.email: email};
}
