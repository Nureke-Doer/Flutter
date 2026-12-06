import 'package:flutter/material.dart';

import '../../domain/entities/place.dart';
import '../../l10n/generated/app_localizations.dart';

extension PlaceKindX on PlaceKind {
  IconData get iconData => switch (this) {
    PlaceKind.gym => Icons.fitness_center,
    PlaceKind.library => Icons.local_library_outlined,
    PlaceKind.study => Icons.school_outlined,
    PlaceKind.park => Icons.park_outlined,
    PlaceKind.home => Icons.home_outlined,
    PlaceKind.other => Icons.place_outlined,
  };

  String label(AppLocalizations l10n) => switch (this) {
    PlaceKind.gym => l10n.placeKindGym,
    PlaceKind.library => l10n.placeKindLibrary,
    PlaceKind.study => l10n.placeKindStudy,
    PlaceKind.park => l10n.placeKindPark,
    PlaceKind.home => l10n.placeKindHome,
    PlaceKind.other => l10n.placeKindOther,
  };
}

/// «350 м» / «1,2 км».
String formatDistance(double meters, AppLocalizations l10n) => meters < 1000
    ? l10n.distanceMeters(meters.round())
    : l10n.distanceKm((meters / 1000).toStringAsFixed(1));
