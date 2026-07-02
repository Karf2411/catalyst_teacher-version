import 'package:catalyst/core/keys/api_constant.dart';
import 'package:catalyst/core/services/session_service.dart';
import 'package:dio/dio.dart';

class TokenRefreshService {
  final Dio dio;
  final SessionService sessionService;

  TokenRefreshService({required this.dio, required this.sessionService}) {
    dio.options.baseUrl = EndPoint.baseUrl;
  }

  Future<bool> refreshToken() async {
    final refreshToken = await sessionService.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final response = await dio.post(
        EndPoint.refreshToken,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data['data'];

      final String? newAccessToken = data['accessToken'];
      final String? newRefreshToken = data['refreshToken'];

      if (newAccessToken == null ||
          newAccessToken.isEmpty ||
          newRefreshToken == null ||
          newRefreshToken.isEmpty) {
        return false;
      }

      await sessionService.saveSession(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      return true;
    } catch (_) {
      return false;
    }
  }
}
