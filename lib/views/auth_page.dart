import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../utils/form_validators.dart';
import '../widgets/sportmap_brand.dart';

enum AuthMode { login, register, reset }

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.65, -0.55),
          radius: 1.2,
          colors: [Color(0xFF344B28), Color(0xFF121714)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: EntranceFade(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: SportMapBrand()),
                  const SizedBox(height: 34),
                  Text(
                    'TU PRÓXIMA CANCHA\nESTÁ MÁS CERCA.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Encuentra tu próxima cancha',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 42),
                  FilledButton.icon(
                    onPressed: () => context.go('/login'),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Comenzar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.mode});
  final AuthMode mode;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirmPassword = TextEditingController();
  bool loading = false, obscure = true;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final auth = context.read<AuthViewModel>();
      switch (widget.mode) {
        case AuthMode.login:
          await auth.login(email.text, password.text);
        case AuthMode.register:
          await auth.register(name.text, email.text, password.text);
        case AuthMode.reset:
          await auth.resetPassword(email.text);
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Correo de recuperación enviado')),
            );
      }
      if (mounted && widget.mode == AuthMode.reset) context.go('/login');
    } catch (e) {
      if (mounted) setState(() => error = friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.mode == AuthMode.register,
        reset = widget.mode == AuthMode.reset;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SportMapBrand()),
                    const SizedBox(height: 40),
                    Text(
                      reset
                          ? 'Recuperar contraseña'
                          : register
                          ? 'Crea tu cuenta'
                          : 'Bienvenido de nuevo',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text('Encuentra tu próxima cancha'),
                    const SizedBox(height: 32),
                    if (register) ...[
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(labelText: 'Nombre'),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            FormValidators.requiredText(v, 'tu nombre', 2, 120),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                      ),
                      validator: FormValidators.email,
                    ),
                    if (!reset) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: password,
                        obscureText: obscure,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => obscure = !obscure),
                            icon: Icon(
                              obscure ? Icons.visibility : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (v) =>
                            FormValidators.password(v, registration: register),
                      ),
                    ],
                    if (register) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: confirmPassword,
                        obscureText: obscure,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                        ),
                        validator: (v) => v == password.text
                            ? null
                            : 'Las contraseñas no coinciden',
                      ),
                    ],
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          error!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: loading ? null : submit,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: loading
                            ? const CircularProgressIndicator()
                            : Text(
                                reset
                                    ? 'Enviar correo'
                                    : register
                                    ? 'Registrarme'
                                    : 'Entrar',
                              ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(
                        register || reset ? '/login' : '/register',
                      ),
                      child: Text(
                        register || reset ? 'Ya tengo cuenta' : 'Crear cuenta',
                      ),
                    ),
                    if (!register && !reset)
                      TextButton(
                        onPressed: () => context.go('/reset'),
                        child: const Text('Olvidé mi contraseña'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String friendlyAuthError(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => 'El correo electrónico no es válido.',
      'email-already-in-use' => 'Este correo ya tiene una cuenta.',
      'weak-password' => 'La contraseña es demasiado débil.',
      'wrong-password' ||
      'invalid-credential' ||
      'user-not-found' => 'Correo o contraseña incorrectos.',
      'network-request-failed' => 'Sin conexión. Intenta nuevamente.',
      _ => 'No se pudo completar la operación: ${error.code}',
    };
  }
  return 'No se pudo completar la operación. Intenta nuevamente.';
}
