import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../blocs/location/location_cubit.dart';

/// Плашка о проблеме с геопозицией и что с ней сделать.
///
/// - отказ — «Разрешить» (системный диалог ещё раз);
/// - отказ «навсегда» — «Открыть настройки» (иначе разрешение не вернуть);
/// - геолокация выключена — «Включить геолокацию».
/// Карта и места при этом продолжают работать.
class LocationBanner extends StatelessWidget {
  const LocationBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<LocationCubit>();
    final status = context.select((LocationCubit c) => c.state.status);

    final (
      String text,
      String? action,
      VoidCallback? onAction,
    ) = switch (status) {
      LocationStatus.denied => (
        l10n.locationDenied,
        l10n.locationAllow,
        () => cubit.locate(),
      ),
      LocationStatus.deniedForever => (
        l10n.locationDeniedForever,
        kIsWeb ? null : l10n.locationOpenSettings,
        kIsWeb ? null : cubit.openAppSettings,
      ),
      LocationStatus.serviceDisabled => (
        l10n.locationServiceDisabled,
        l10n.locationEnable,
        cubit.openLocationSettings,
      ),
      LocationStatus.failed => (
        l10n.locationFailed,
        l10n.retry,
        () => cubit.locate(),
      ),
      _ => ('', null, null),
    };
    if (text.isEmpty) return const SizedBox.shrink();

    return Card(
      key: const Key('locationBanner'),
      color: scheme.errorContainer,
      margin: const EdgeInsets.all(Gaps.s),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gaps.m, Gaps.s, Gaps.s, Gaps.s),
        child: Row(
          children: [
            Icon(Icons.location_off_outlined, color: scheme.onErrorContainer),
            const SizedBox(width: Gaps.s),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
            if (action != null)
              TextButton(
                key: const Key('locationAction'),
                onPressed: onAction,
                child: Text(action),
              ),
          ],
        ),
      ),
    );
  }
}
