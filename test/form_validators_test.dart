import 'package:flutter_test/flutter_test.dart';
import 'package:sportmap/utils/form_validators.dart';

void main() {
  test('registro rechaza correo inválido y contraseñas cortas', () {
    expect(FormValidators.email('usuario@'), isNotNull);
    expect(FormValidators.email(' persona@example.com '), isNull);
    expect(FormValidators.password('1234567', registration: true), isNotNull);
    expect(FormValidators.password('12345678', registration: true), isNull);
  });

  test('cancha rechaza campos fuera de límites', () {
    expect(FormValidators.requiredText(' ', 'el nombre', 2, 120), isNotNull);
    expect(FormValidators.requiredText('A', 'el nombre', 2, 120), isNotNull);
    expect(FormValidators.requiredText('Cancha', 'el nombre', 2, 120), isNull);
    expect(FormValidators.price('-1'), isNotNull);
    expect(FormValidators.price('NaN'), isNotNull);
    expect(FormValidators.price('0'), isNull);
    expect(FormValidators.coordinate('91', latitude: true), isNotNull);
    expect(FormValidators.coordinate('-66.2618', latitude: false), isNull);
  });
}
