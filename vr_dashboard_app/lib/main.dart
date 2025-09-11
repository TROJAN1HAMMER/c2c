import 'package:flutter/material.dart';
import 'supabase_client.dart'; // Supabase auth manager
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/metrics_page.dart';
import 'pages/video_page.dart';
import 'pages/signup_page.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Supabase (Auth)
  await SupabaseManager.init();

  runApp(const VRDashboardApp());
}

class VRDashboardApp extends StatelessWidget {
  const VRDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VR Dashboard',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Colors.deepPurple,
          onPrimary: Colors.white,
          secondary: Colors.deepPurpleAccent,
          onSecondary: Colors.white,
          background: Colors.black,
          surface: Colors.grey.shade900,
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 4,
        ),
        cardTheme: CardThemeData(
          color: Colors.grey.shade900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/metrics': (context) => const MetricsPage(),
        '/video': (context) => const VideoPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}
