// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceModel _$PlaceModelFromJson(Map<String, dynamic> json) => PlaceModel(
  id: json['id'] as String,
  name: json['name'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  kind:
      $enumDecodeNullable(
        _$PlaceKindEnumMap,
        json['kind'],
        unknownValue: PlaceKind.other,
      ) ??
      PlaceKind.other,
  radiusMeters: (json['radiusMeters'] as num?)?.toDouble() ?? 150,
  note: json['note'] as String? ?? '',
);

Map<String, dynamic> _$PlaceModelToJson(PlaceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'kind': _$PlaceKindEnumMap[instance.kind]!,
      'radiusMeters': instance.radiusMeters,
      'note': instance.note,
    };

const _$PlaceKindEnumMap = {
  PlaceKind.gym: 'gym',
  PlaceKind.library: 'library',
  PlaceKind.study: 'study',
  PlaceKind.park: 'park',
  PlaceKind.home: 'home',
  PlaceKind.other: 'other',
};
