import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sportmap/views/auth_page.dart';

void main() {
  test('credenciales incorrectas tienen mensaje comprensible', () {
    expect(
      friendlyAuthError(FirebaseAuthException(code: 'invalid-credential')),
      'Correo o contraseña incorrectos.',
    );
  });
  test('fallo de red tiene mensaje comprensible', () {
    expect(
      friendlyAuthError(FirebaseAuthException(code: 'network-request-failed')),
      'Sin conexión. Intenta nuevamente.',
    );
  });
}
