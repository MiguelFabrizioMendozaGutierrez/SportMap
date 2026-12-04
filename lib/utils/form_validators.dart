class FormValidators {
  static String? requiredText(String? value, String label, int min, int max) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Ingresa $label';
    if (text.length < min) return 'Mínimo $min caracteres';
    if (text.length > max) return 'Máximo $max caracteres';
    return null;
  }

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.length > 254 ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Correo electrónico inválido';
    }
    return null;
  }

  static String? password(String? value, {bool registration = false}) {
    final text = value ?? '';
    if (text.length < (registration ? 8 : 1)) {
      return registration ? 'Mínimo 8 caracteres' : 'Ingresa tu contraseña';
    }
    if (text.length > 128) return 'Máximo 128 caracteres';
    return null;
  }

  static String? price(String? value) {
    final number = double.tryParse((value ?? '').trim());
    if (number == null || !number.isFinite || number < 0 || number > 100000) {
      return 'Ingresa un precio entre 0 y 100000 Bs';
    }
    return null;
  }

  static String? coordinate(String? value, {required bool latitude}) {
    final number = double.tryParse((value ?? '').trim());
    final limit = latitude ? 90 : 180;
    if (number == null ||
        !number.isFinite ||
        number < -limit ||
        number > limit) {
      return latitude ? 'Latitud inválida' : 'Longitud inválida';
    }
    return null;
  }
}
