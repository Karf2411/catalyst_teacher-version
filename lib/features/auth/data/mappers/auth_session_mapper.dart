import 'package:catalyst/features/auth/data/models/auth_response_model.dart';
import 'package:catalyst/features/auth/domain/entities/auth_session_entity.dart';

extension AuthSessionMapper on AuthResponseModel {
  AuthSessionEntity toEntity() {
    return AuthSessionEntity(
      accessToken: data.accessToken,
      refreshToken: data.refreshToken,
      userId: data.id,
      email: data.email,
      isConfirmed: data.isConfirmed,
    );
  }
}
