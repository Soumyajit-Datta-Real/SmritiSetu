import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/providers/providers.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.favorite, size: 72, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(l10n.appTitle, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(l10n.welcomeSubtitle, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600)),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => context.push('/doctor/login'),
                child: Text(l10n.iAmDoctor),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => context.push('/patient/pair'),
                child: Text(l10n.iAmPatient),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DoctorLoginScreen extends ConsumerStatefulWidget {
  const DoctorLoginScreen({super.key});

  @override
  ConsumerState<DoctorLoginScreen> createState() => _DoctorLoginScreenState();
}

class _DoctorLoginScreenState extends ConsumerState<DoctorLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      final auth = ref.read(authRepositoryProvider);
      final session = _isRegister
          ? await auth.registerDoctor(
              email: _emailController.text.trim(),
              password: _passwordController.text,
              name: _nameController.text.trim(),
            )
          : await auth.loginDoctor(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      await ref.read(sessionProvider.notifier).setSession(session);
      if (mounted) context.go('/doctor');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.doctorLogin)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isRegister)
              TextField(controller: _nameController, decoration: InputDecoration(labelText: l10n.name)),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: l10n.email), keyboardType: TextInputType.emailAddress),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: l10n.password), obscureText: true),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading ? const CircularProgressIndicator() : Text(_isRegister ? l10n.register : l10n.login),
            ),
            TextButton(
              onPressed: () => setState(() => _isRegister = !_isRegister),
              child: Text(_isRegister ? l10n.login : l10n.register),
            ),
          ],
        ),
      ),
    );
  }
}

class PatientPairScreen extends ConsumerStatefulWidget {
  const PatientPairScreen({super.key});

  @override
  ConsumerState<PatientPairScreen> createState() => _PatientPairScreenState();
}

class _PatientPairScreenState extends ConsumerState<PatientPairScreen> {
  final _codeController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _pair() async {
    setState(() { _loading = true; _error = null; });
    try {
      final auth = ref.read(authRepositoryProvider);
      final session = await auth.pairPatient(
        pairingCode: _codeController.text.trim(),
        deviceId: 'device-${DateTime.now().millisecondsSinceEpoch}',
      );
      await ref.read(sessionProvider.notifier).setSession(session);
      if (mounted) context.go('/patient');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.patientSetup)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.enterPairingCode, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            TextField(
              controller: _codeController,
              decoration: InputDecoration(labelText: l10n.pairingCode),
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontSize: 24, letterSpacing: 4),
              textAlign: TextAlign.center,
            ),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _pair,
              child: _loading ? const CircularProgressIndicator() : Text(l10n.pair),
            ),
          ],
        ),
      ),
    );
  }
}
