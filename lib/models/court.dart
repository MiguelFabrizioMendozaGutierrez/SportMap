import 'package:cloud_firestore/cloud_firestore.dart';

class Court {
  const Court({
    required this.id,
    required this.name,
    required this.sport,
    this.sports = const [],
    required this.description,
    required this.address,
    required this.isPublic,
    required this.hours,
    required this.price,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.ownerId,
  });
  final String id, name, sport, description, address, hours, imageUrl, ownerId;
  final List<String> sports;
  List<String> get availableSports => sports.isEmpty ? [sport] : sports;
  final bool isPublic;
  final double price, latitude, longitude;
  factory Court.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Court(
      id: doc.id,
      name: d['name'] ?? '',
      sport: d['sport'] ?? '',
      sports:
          (d['sports'] as List<dynamic>?)?.whereType<String>().toList() ??
          const [],
      description: d['description'] ?? '',
      address: d['address'] ?? '',
      isPublic: d['isPublic'] ?? true,
      hours: d['hours'] ?? '',
      price: (d['price'] as num?)?.toDouble() ?? 0,
      imageUrl: d['imageUrl'] ?? '',
      latitude: (d['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (d['longitude'] as num?)?.toDouble() ?? 0,
      ownerId: d['ownerId'] ?? '',
    );
  }
  Map<String, dynamic> toMap() => {
    'name': name,
    'sport': sport,
    'sports': availableSports,
    'description': description,
    'address': address,
    'isPublic': isPublic,
    'hours': hours,
    'price': price,
    'imageUrl': imageUrl,
    'latitude': latitude,
    'longitude': longitude,
    'ownerId': ownerId,
  };
}
