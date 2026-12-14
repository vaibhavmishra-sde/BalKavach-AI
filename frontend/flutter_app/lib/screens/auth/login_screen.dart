import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(), _password = TextEditingController();
  bool _loading = false, _obscure = true;
  String? _error;

  @override void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() { _error = null; _loading = true; });
    try { await context.read<AuthProvider>().login(_email.text.trim(), _password.text); }
    catch (e) { if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override Widget build(BuildContext context) {
    final theme = Theme.of(context), dark = theme.brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width, accent = theme.colorScheme.primary;
    return Scaffold(body: Container(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: dark ? const [Color(0xFF0B1026), Color(0xFF171A3B)] : const [Color(0xFFF4F7FF), Color(0xFFE8EDFF)])),
      child: SafeArea(child: Center(child: SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: width < 520 ? 20 : 32, vertical: 28), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Card(
        elevation: dark ? 0 : 8, shadowColor: accent.withOpacity(.14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(padding: EdgeInsets.all(width < 520 ? 24 : 36), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.shield_rounded, color: Colors.white, size: 28)), const SizedBox(width: 12), Text('BalKavach', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))]),
          const SizedBox(height: 36), Text('Welcome back', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 8),
          Text("Sign in to keep your family's digital world safer.", style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)), const SizedBox(height: 28),
          _label(context, 'Email address'), const SizedBox(height: 8), TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.email], decoration: const InputDecoration(hintText: 'you@example.com', prefixIcon: Icon(Icons.mail_outline_rounded)), validator: (v) { final value = v?.trim() ?? ''; if (value.isEmpty) return 'Enter your email address'; if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) return 'Enter a valid email address'; return null; }),
          const SizedBox(height: 18), _label(context, 'Password'), const SizedBox(height: 8), TextFormField(controller: _password, obscureText: _obscure, textInputAction: TextInputAction.done, autofillHints: const [AutofillHints.password], onFieldSubmitted: (_) => _submit(), decoration: InputDecoration(hintText: 'Enter your password', prefixIcon: const Icon(Icons.lock_outline_rounded), suffixIcon: IconButton(tooltip: _obscure ? 'Show password' : 'Hide password', onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined))), validator: (v) => v == null || v.isEmpty ? 'Enter your password' : null),
          const SizedBox(height: 22), if (_error != null) _errorMessage(context, _error!), const SizedBox(height: 4),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _loading ? null : _submit, icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.login_rounded, size: 19), label: Text(_loading ? 'Signing in…' : 'Sign in'))),
          const SizedBox(height: 18), Center(child: TextButton(onPressed: _loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())), child: const Text('New to BalKavach?  Create an account'))), const SizedBox(height: 4),
          Center(child: Text('Your family’s safety starts here.', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
        ]))),
      ))))),
    ));
  }
  Widget _label(BuildContext c, String text) => Text(text, style: Theme.of(c).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700));
  Widget _errorMessage(BuildContext c, String message) => Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(c).colorScheme.errorContainer.withOpacity(.65), borderRadius: BorderRadius.circular(12)), child: Row(children: [Icon(Icons.error_outline_rounded, color: Theme.of(c).colorScheme.error, size: 20), const SizedBox(width: 8), Expanded(child: Text(message, style: TextStyle(color: Theme.of(c).colorScheme.onErrorContainer)))]));
}
