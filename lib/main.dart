import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final hasToken = await Session.hasToken();
  runApp(DuitKemanaApp(hasToken: hasToken));
}

class DuitKemanaApp extends StatelessWidget {
  final bool hasToken;
  const DuitKemanaApp({super.key, required this.hasToken});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duit Kemana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: hasToken ? const HomePage() : const LoginPage(),
    );
  }
}
