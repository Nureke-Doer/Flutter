import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/place.dart';

part 'place_model.g.dart';

@JsonSerializable()
class PlaceModel {
  const PlaceModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.kind = PlaceKind.other,
    this.radiusMeters = 150,
    this.note = '',
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) =>
      _$PlaceModelFromJson(json);

  factory PlaceModel.fromEntity(Place p) => PlaceModel(
    id: p.id,
    name: p.name,
    latitude: p.latitude,
    longitude: p.longitude,
    kind: p.kind,
    radiusMeters: p.radiusMeters,
    note: p.note,
  );

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  @JsonKey(unknownEnumValue: PlaceKind.other)
  final PlaceKind kind;
  final double radiusMeters;
  final String note;

  Map<String, dynamic> toJson() => _$PlaceModelToJson(this);

  Place toEntity() => Place(
    id: id,
    name: name,
    latitude: latitude,
    longitude: longitude,
    kind: kind,
    radiusMeters: radiusMeters,
    note: note,
  );
}
