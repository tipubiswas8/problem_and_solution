
// // entry point
// import 'package:flutter/material.dart';
// import 'app/app.dart';
// import 'core/di/injection_container.dart' as di;
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await di.init(); // dependency injection
//   runApp(const MyApp());
// }

// import 'package:flutter/material.dart';
// import 'core/services/rfc_api/service_locator.dart';
// import 'features/auth/presentation/pages/user/register_screen.dart';
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   ServiceLocator().initialize();
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter API Client',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: RegisterScreen(),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'features/auth/presentation/pages/user/validation_example_screen.dart';
import 'core/services/json_api/service_locator.dart';
import 'features/auth/presentation/pages/user/upload_screen_for_json_api.dart';
import 'features/auth/presentation/pages/user/user_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ServiceLocator().initialize();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter API Client',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: UserListScreen(),
      routes: {
        '/upload': (context) => UploadScreen(),
        '/register': (context) => ValidationExampleScreen(),
      },
    );
  }
}