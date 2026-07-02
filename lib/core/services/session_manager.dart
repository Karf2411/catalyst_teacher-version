import 'dart:async';
import 'package:catalyst/core/di/user_scope.dart';
import 'package:catalyst/core/services/session_service.dart';
import 'package:catalyst/features/auth/domain/entities/auth_session_entity.dart';
import 'package:get_it/get_it.dart';

class SessionManager {
  final SessionService sessionService;

  final _sessionEndedController = StreamController<void>.broadcast();
  Stream<void> get onSessionEnded => _sessionEndedController.stream;

  SessionManager({required this.sessionService});

  Future<bool> isAuthenticated() => sessionService.isAuthenticated();

  Future<void> start({required AuthSessionEntity session}) async {
    await sessionService.saveSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );

    final sl = GetIt.instance;

    if (!sl.hasScope('user')) {
      sl.pushNewScope(scopeName: 'user', init: registerUserDependencies);
    }
  }

  Future<void> restore() async {
    final sl = GetIt.instance;

    if (!sl.hasScope('user')) {
      sl.pushNewScope(scopeName: 'user', init: registerUserDependencies);
    }
  }

  Future<void> end() async {
    await sessionService.clearSession();

    final sl = GetIt.instance;

    if (sl.hasScope('user')) {
      await sl.popScope();
    }

    _sessionEndedController.add(null);
  }
}
