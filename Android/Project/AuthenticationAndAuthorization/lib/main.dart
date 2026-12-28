
// // 1. entry point
// import 'package:flutter/material.dart';
// import 'app/app.dart';
// import 'core/di/injection_container.dart' as di;
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await di.init(); // dependency injection
//   runApp(const MyApp());
// }

// // 2. api calling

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

// // 3. rfc and json api

// import 'package:flutter/material.dart';
// import 'features/auth/presentation/pages/user/validation_example_screen.dart';
// import 'core/services/json_api/service_locator.dart';
// import 'features/auth/presentation/pages/user/upload_screen_for_json_api.dart';
// import 'features/auth/presentation/pages/user/user_list_screen.dart';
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
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//       ),
//       home: UserListScreen(),
//       routes: {
//         '/upload': (context) => UploadScreen(),
//         '/register': (context) => ValidationExampleScreen(),
//       },
//     );
//   }
// }


// 4. authentication and authorization

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/auth_provider.dart';
import 'router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'Flutter Auth App',
        debugShowCheckedModeBanner: false,
        onGenerateRoute: AppRouter.generateRoute,
        initialRoute: AppRouter.splash, // Always start with splash
        // Splash screen will handle authentication check
      ),
    );
  }
}