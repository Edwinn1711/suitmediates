import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/repositories/user_repository.dart';
import 'data/services/api_service.dart';

void main() {
  runApp(App(userRepository: RemoteUserRepository(ApiService())));
}
