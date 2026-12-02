import '../models/court.dart';

List<Court> filterCourts(List<Court> courts, String query, String sport) {
  final normalized = query.trim().toLowerCase();
  return courts.where((court) {
    final matchesName = court.name.toLowerCase().contains(normalized);
    final matchesSport = sport == 'Todos' || court.sport == sport;
    return matchesName && matchesSport;
  }).toList();
}
