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
  test('cancha multideportiva aparece en sus deportes', () {
    const multi = Court(
      id: '3',
      name: 'Cancha Multifuncional',
      sport: 'Multideportivo',
      sports: ['Baloncesto', 'Voleibol', 'Fútbol de salón'],
      description: '',
      address: '',
      isPublic: true,
      hours: '',
      price: 0,
      imageUrl: '',
      latitude: 0,
      longitude: 0,
      ownerId: 'a',
    );
    expect(filterCourts([multi], '', 'Voleibol').map((c) => c.id), ['3']);
    expect(filterCourts([multi], '', 'Tenis'), isEmpty);
  });
}
