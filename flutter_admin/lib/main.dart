import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/setup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final creds = await SupabaseConfig.load();
  bool configured = false;

  if (creds.url.isNotEmpty && creds.anonKey.isNotEmpty) {
    await Supabase.initialize(
      url: creds.url,
      publishableKey: creds.anonKey,
    );
    configured = true;
  }

  runApp(PortfolioAdminApp(initiallyConfigured: configured));
}

class PortfolioAdminApp extends StatefulWidget {
  const PortfolioAdminApp({super.key, this.initiallyConfigured = false});

  final bool initiallyConfigured;

  @override
  State<PortfolioAdminApp> createState() => _PortfolioAdminAppState();
}

class _PortfolioAdminAppState extends State<PortfolioAdminApp> {
  late bool _configured = widget.initiallyConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Portfolio Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          onPrimary: Colors.black,
          surface: Color(0xFF111114),
        ),
        useMaterial3: true,
      ),
      home: _configured
          ? _AuthGate(
              onChangeProject: () => setState(() => _configured = false),
            )
          : SetupScreen(onConfigured: () => setState(() => _configured = true)),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.onChangeProject});

  final VoidCallback onChangeProject;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session == null) {
          return AuthScreen(onChangeProject: onChangeProject);
        }
        return const DashboardScreen();
      },
    );
  }
}
