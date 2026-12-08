import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard_screen.dart';

class BalKavachApp extends StatelessWidget {
  const BalKavachApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'BalKavach',
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        primaryColor: const Color(0xFF3B4CCA),
        scaffoldBackgroundColor: const Color(0xFFF5F7FF),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF3B4CCA), elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide(color: Color(0xFFE4E7F0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide(color: Color(0xFF3B4CCA), width: 2)),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        ),
        textTheme: const TextTheme(bodyLarge: TextStyle(color: Color(0xFF182033)), bodyMedium: TextStyle(color: Color(0xFF5E687D)), titleLarge: TextStyle(color: Color(0xFF182033), fontWeight: FontWeight.bold)),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.indigo).copyWith(secondary: Colors.cyanAccent),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        primaryColor: const Color(0xFF6C63FF),
        scaffoldBackgroundColor: const Color(0xFF0F132D),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF14172B), elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF1B2040),
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide(color: Colors.white12)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide(color: Color(0xFF8B7BFF), width: 2)),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        ),
        textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.white), bodyMedium: TextStyle(color: Colors.white70), titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark, primarySwatch: Colors.indigo).copyWith(secondary: Colors.cyanAccent),
      ),
      debugShowCheckedModeBanner: false,
      home: const _AuthenticationGate(),
    );
  }
}

/// Keeps the visible screen in sync with the session state. When login or
/// sign-up succeeds, AuthProvider notifies listeners and this swaps the form
/// for the protected application interface immediately.
class _AuthenticationGate extends StatefulWidget {
  const _AuthenticationGate();

  @override
  State<_AuthenticationGate> createState() => _AuthenticationGateState();
}

class _AuthenticationGateState extends State<_AuthenticationGate> {
  var _restoring = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    await context.read<AuthProvider>().restoreSession();
    if (mounted) setState(() => _restoring = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_restoring) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: isAuthenticated
          ? const DashboardScreen(key: ValueKey('dashboard'))
          : const LoginScreen(key: ValueKey('login')),
    );
  }
}
