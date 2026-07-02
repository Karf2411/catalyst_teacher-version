import 'dart:async';

import 'package:catalyst/core/keys/api_constant.dart';
import 'package:catalyst/core/services/refresh_token_service.dart';
import 'package:catalyst/core/services/session_manager.dart';
import 'package:catalyst/core/services/session_service.dart';
import 'package:dio/dio.dart';

class ApiInterceptors extends Interceptor {
  final SessionService sessionService;
  final SessionManager sessionManager;
  final TokenRefreshService tokenRefreshService;
  final Dio dio;

  ApiInterceptors({
    required this.sessionService,
    required this.sessionManager,
    required this.tokenRefreshService,
    required this.dio,
  });

  bool _isRefreshing = false;

  final List<Map<String, dynamic>> _failedRequestsQueue = [];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await sessionService.getAccessToken();

    if (token != null && token.isNotEmpty) {
      final isAuthRequest =
          options.path == EndPoint.login ||
          options.path == EndPoint.signUp ||
          options.path == EndPoint.refreshToken ||
          options.path == EndPoint.resendVerification ||
          options.path == EndPoint.forgotPassword;

      if (!isAuthRequest) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final isRetry = err.requestOptions.extra['isRetry'] == true;
    if (isRetry) {
      return handler.next(err);
    }

    final statusCode = err.response?.statusCode;

    if (statusCode != 401) {
      return handler.next(err);
    }

    final path = err.requestOptions.path;
    final isAuthRequest =
        path == EndPoint.login ||
        path == EndPoint.signUp ||
        path == EndPoint.refreshToken ||
        path == EndPoint.resendVerification ||
        path == EndPoint.forgotPassword;

    if (isAuthRequest) {
      return handler.next(err);
    }

    final requestOptions = err.requestOptions;

    if (_isRefreshing) {
      final completer = Completer<Response>();

      _failedRequestsQueue.add({
        'completer': completer,
        'options': requestOptions,
      });

      try {
        final response = await completer.future;
        return handler.resolve(response);
      } catch (_) {
        return handler.reject(err);
      }
    }

    _isRefreshing = true;

    try {
      final refreshed = await tokenRefreshService.refreshToken();

      if (!refreshed) {
        return _handleRefreshFailure(err, handler);
      }

      final response = await _retryRequest(requestOptions);

      for (final request in _failedRequestsQueue) {
        final completer = request['completer'] as Completer<Response>;
        final options = request['options'] as RequestOptions;

        try {
          final retryResponse = await _retryRequest(options);
          completer.complete(retryResponse);
        } catch (e) {
          completer.completeError(e);
        }
      }

      _failedRequestsQueue.clear();

      return handler.resolve(response);
    } catch (_) {
      return _handleRefreshFailure(err, handler);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final token = await sessionService.getAccessToken();

    final options = Options(
      method: requestOptions.method,
      headers: {...requestOptions.headers, 'Authorization': 'Bearer $token'},
      contentType: requestOptions.contentType,
      responseType: requestOptions.responseType,
      followRedirects: requestOptions.followRedirects,
      validateStatus: requestOptions.validateStatus,
      receiveTimeout: requestOptions.receiveTimeout,
      sendTimeout: requestOptions.sendTimeout,
      extra: {...requestOptions.extra, 'isRetry': true},
    );

    return dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
      cancelToken: requestOptions.cancelToken,
      onReceiveProgress: requestOptions.onReceiveProgress,
      onSendProgress: requestOptions.onSendProgress,
    );
  }

  Future<void> _handleRefreshFailure(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    _failedRequestsQueue.clear();

    await sessionManager.end();

    handler.next(err);
  }
}
