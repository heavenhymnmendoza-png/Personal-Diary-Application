import 'package:flutter/material.dart';

import 'models/diary_entry.dart';
import 'screens/about_screen.dart';
import 'screens/auth_gate.dart';
import 'screens/create_diary_screen.dart';
import 'screens/diary_details_screen.dart';
import 'screens/diary_list_screen.dart';
import 'screens/edit_diary_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PersonalDiaryApp());
}

class PersonalDiaryApp extends StatelessWidget {
  const PersonalDiaryApp({super.key});

  Widget _pageFor(RouteSettings settings) {
    if (settings.name == '/login') return const LoginScreen();
    if (settings.name == '/register') return const RegisterScreen();
    if (settings.name == '/home') return const AuthGate(child: HomeScreen());
    if (settings.name == '/diaries') return const AuthGate(child: DiaryListScreen());
    if (settings.name == '/create') return const AuthGate(child: CreateDiaryScreen());
    if (settings.name == '/details') {
      return AuthGate(
        child: DiaryDetailsScreen(entry: settings.arguments as DiaryEntry),
      );
    }
    if (settings.name == '/edit') {
      return AuthGate(
        child: EditDiaryScreen(entry: settings.arguments as DiaryEntry),
      );
    }
    if (settings.name == '/search') return const AuthGate(child: SearchScreen());
    if (settings.name == '/about') return const AuthGate(child: AboutScreen());
    return const SplashScreen();
  }

  Route<dynamic> _route(RouteSettings settings) {
    return MaterialPageRoute<void>(
      builder: (_) => _pageFor(settings),
      settings: settings,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'My Personal Diary',
        debugShowCheckedModeBanner: false,
        theme: buildDiaryTheme(),
        onGenerateRoute: _route,
        home: const SplashScreen(),
      );
  }
}