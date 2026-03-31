import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/app_repository.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/teacher/teacher_shell_page.dart';
import 'theme/app_tokens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}

  final url = _readEnv('SUPABASE_URL');
  final anonKey = _readEnv('SUPABASE_ANON_KEY');
  final supabaseConfigured = url.isNotEmpty && anonKey.isNotEmpty;

  if (supabaseConfigured) {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  runApp(MyApp(supabaseConfigured: supabaseConfigured));
}

String _readEnv(String key) {
  final fromDotenv = dotenv.env[key] ?? '';
  if (fromDotenv.isNotEmpty) return fromDotenv.trim();
  return String.fromEnvironment(key).trim();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Class Notes',
      theme: ThemeData(
        scaffoldBackgroundColor: AppTokens.scaffold,
        colorScheme: const ColorScheme.dark(primary: AppTokens.accent),
      ),
      home: AuthGate(supabaseConfigured: supabaseConfigured),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _loading = true;
  Widget? _destination;

  @override
  void initState() {
    super.initState();
    _resolveDestination();
  }

  Future<void> _resolveDestination() async {
    if (!widget.supabaseConfigured) {
      setState(() {
        _destination = LoginPage(
          supabaseConfigured: false,
          onLoginSuccess: _resolveDestination,
        );
        _loading = false;
      });
      return;
    }

    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      setState(() {
        _destination = LoginPage(
          supabaseConfigured: true,
          onLoginSuccess: _resolveDestination,
        );
        _loading = false;
      });
      return;
    }

    final user = session.user;
    final role = await AppRepository.fetchRole(user.id);
    final profile = await AppRepository.fetchProfile(user.id);

    setState(() {
      _destination = role == 'teacher'
          ? TeacherShellPage(profile: profile ?? const {})
          : const HomePage();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _destination ?? const SizedBox.shrink();
  }
}
