import 'package:flutter_test/flutter_test.dart';
import 'package:sportmap/services/cloudinary_service.dart';

void main() {
  test('acepta JPG dentro del límite', () {
    expect(
      () => validateCourtImage('cancha.jpg', 'image/jpeg', 5 * 1024 * 1024),
      returnsNormally,
    );
  });
  test('rechaza imágenes mayores de 5 MB', () {
    expect(
      () => validateCourtImage('cancha.jpg', 'image/jpeg', 5 * 1024 * 1024 + 1),
      throwsFormatException,
    );
  });
  test('rechaza formatos ajenos a imágenes permitidas', () {
    expect(
      () => validateCourtImage('archivo.pdf', 'application/pdf', 100),
      throwsFormatException,
    );
  });
  test('rechaza archivos vacíos', () {
    expect(
      () => validateCourtImage('cancha.jpg', 'image/jpeg', 0),
      throwsFormatException,
    );
  });
}
