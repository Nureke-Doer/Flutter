import 'package:equatable/equatable.dart';

/// Тип места — для иконки маркера на карте.
enum PlaceKind { gym, library, study, park, home, other }

/// Место, к которому можно привязать привычку (спортзал, библиотека,
/// место для учёбы). Неделя 9.
class Place extends Equatable {
  const Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.kind = PlaceKind.other,
    this.radiusMeters = 150,
    this.note = '',
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final PlaceKind kind;

  /// Радиус «я на месте» в метрах (для подсказки на экране «Сегодня»).
  final double radiusMeters;
  final String note;

  Place copyWith({
    String? name,
    double? latitude,
    double? longitude,
    PlaceKind? kind,
    double? radiusMeters,
    String? note,
  }) => Place(
    id: id,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    kind: kind ?? this.kind,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    latitude,
    longitude,
    kind,
    radiusMeters,
    note,
  ];
}
