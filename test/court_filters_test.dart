import 'package:flutter_test/flutter_test.dart';
import 'package:sportmap/models/court.dart';
import 'package:sportmap/utils/court_filters.dart';

void main() {
  const courts = [
    Court(
      id: '1',
      name: 'Cancha Central',
      sport: 'Fútbol',
      description: '',
      address: '',
      isPublic: true,
      hours: '',
      price: 0,
      imageUrl: '',
      latitude: 0,
      longitude: 0,
      ownerId: 'a',
    ),
    Court(
      id: '2',
      name: 'Arena Norte',
      sport: 'Tenis',
      description: '',
      address: '',
      isPublic: false,
      hours: '',
      price: 0,
      imageUrl: '',
      latitude: 0,
      longitude: 0,
      ownerId: 'b',
    ),
  ];
  test('busca por nombre sin distinguir mayúsculas', () {
    expect(filterCourts(courts, ' CENTRAL ', 'Todos').map((c) => c.id), ['1']);
  });
  test('filtra por deporte', () {
    expect(filterCourts(courts, '', 'Tenis').map((c) => c.id), ['2']);
  });
}
