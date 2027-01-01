import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/admin_login_screen.dart';
import 'screens/dashboard_shell.dart';
import 'theme/admin_theme.dart';

// Pass credentials at build/run time via --dart-define:
//   flutter run -d chrome \
//     --dart-define=SUPABASE_URL=https://your-project.supabase.co \
//     --dart-define=SUPABASE_ANON_KEY=your_supabase_anon_key
const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://placeholder.supabase.co',
);
const _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'placeholder-anon-key',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabaseAnonKey,
  );

  runApp(const AdminDashboardApp());
}

class AdminDashboardApp extends StatelessWidget {
  const AdminDashboardApp({super.key});

  Session? _currentSessionOrNull() {
    try {
      return Supabase.instance.client.auth.currentSession;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = _currentSessionOrNull();

    return MaterialApp(
      title: 'Tripline Web Admin Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.themeData,
      initialRoute: session != null ? '/dashboard' : '/login',
      routes: {
        '/login': (context) => const AdminLoginScreen(),
        '/dashboard': (context) => const DashboardShell(),
      },
    );
  }
}
