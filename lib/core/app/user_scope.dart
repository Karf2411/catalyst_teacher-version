import 'package:flutter/widgets.dart';

class UserScope extends StatelessWidget {
  final Widget child;

  const UserScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
