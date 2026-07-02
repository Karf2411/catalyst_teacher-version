import 'package:catalyst/core/navigation/auth_router.dart';
import 'package:catalyst/core/navigation/user_router.dart';
import 'package:go_router/go_router.dart';

class RouterFactory {
  static GoRouter createAuthRouter() {
    return GoRouter(
      initialLocation: AuthRouter.login,
      routes: AuthRouter.routes,
    );
  }

  static GoRouter createAppRouter() {
    return GoRouter(
      initialLocation: UserRouter.root,
      routes: UserRouter.routes,
    );
  }
}
