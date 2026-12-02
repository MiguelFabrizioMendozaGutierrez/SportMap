import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';

enum AuthMode { login, register, reset }

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sports_tennis, color: Color(0xFFB9F567), size: 92),
          const Text(
            'SPORTMAP',
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
          ),
          const Text('Encuentra tu próxima cancha'),
          const SizedBox(height: 48),
          FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('Comenzar'),
          ),
        ],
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
      password = TextEditingController();
  bool loading = false, obscure = true;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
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
                    const Icon(
                      Icons.sports_tennis,
                      color: Color(0xFFB9F567),
                      size: 76,
                    ),
                    const SizedBox(height: 32),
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
                        validator: (v) => (v ?? '').trim().length < 2
                            ? 'Ingresa tu nombre'
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                      ),
                      validator: (v) =>
                          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(v ?? '')
                          ? null
                          : 'Correo inválido',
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
                            (v ?? '').length < 6 ? 'Mínimo 6 caracteres' : null,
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
