import 'package:material_ui/material_ui.dart';

import '../../data/models/user_model.dart';
import '../../screens/first_screen/first_screen.dart';
import '../../screens/second_screen/second_screen.dart';
import '../../screens/third_screen/third_screen.dart';

abstract final class AppRoutes {
  static const String first = '/';
  static const String second = '/second';
  static const String third = '/third';
}

abstract final class AppRouter {
  static Route<Object?> onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppRoutes.second => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const SecondScreen(),
      ),
      AppRoutes.third => MaterialPageRoute<UserModel>(
        settings: settings,
        builder: (_) => const ThirdScreen(),
      ),
      _ => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const FirstScreen(),
      ),
    };
  }

  static Future<void> openSecondScreen(BuildContext context) =>
      Navigator.of(context).pushNamed<void>(AppRoutes.second);

  /// Completes with the tapped user, or `null` when the user goes back.
  static Future<UserModel?> openUserPicker(BuildContext context) =>
      Navigator.of(context).pushNamed<UserModel>(AppRoutes.third);
}
