import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/device_info.dart';
import '../../domain/repositories/device_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../services/sensors_controller.dart';

/// «Устройство и датчики» (неделя 11): данные из собственного Platform
/// Channel на Kotlin — заряд, модель, время экрана — и шагомер.
class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen>
    with WidgetsBindingObserver {
  late final DeviceRepository _device = context.read<DeviceRepository>();
  late final SensorsController _sensors = context.read<SensorsController>();
  late Future<(int?, DeviceInfo?)> _info = _load();

  Future<(int?, DeviceInfo?)> _load() async =>
      (await _device.batteryLevel(), await _device.deviceInfo());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sensors.checkScreenTime();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Вернулись из настроек (выдали доступ) — обновляем данные.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    setState(() => _info = _load());
    _sensors.checkScreenTime();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deviceTitle),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gaps.m),
        children: [
          if (!_device.isSupported)
            Card(
              key: const Key('deviceUnsupported'),
              color: theme.colorScheme.tertiaryContainer,
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.deviceAndroidOnly),
              ),
            ),
          FutureBuilder(
            future: _info,
            builder: (context, snapshot) {
              final (battery, info) = snapshot.data ?? (null, null);
              return Card(
                child: Column(
                  children: [
                    ListTile(
                      key: const Key('batteryTile'),
                      leading: Icon(
                        battery == null
                            ? Icons.battery_unknown
                            : battery > 20
                            ? Icons.battery_full
                            : Icons.battery_alert,
                      ),
                      title: Text(l10n.deviceBattery),
                      trailing: Text(
                        battery == null ? '—' : '$battery%',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone_android),
                      title: Text(l10n.deviceModel),
                      subtitle: Text(
                        info == null
                            ? '—'
                            : '${info.manufacturer} ${info.model} · '
                                  'Android ${info.androidVersion} '
                                  '(API ${info.sdkInt})',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: Gaps.m),
          _StepsCard(sensors: _sensors, supported: _device.isSupported),
          const SizedBox(height: Gaps.m),
          _ScreenTimeCard(sensors: _sensors, device: _device),
          const SizedBox(height: Gaps.m),
          Text(
            l10n.deviceChannelHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.sensors, required this.supported});

  final SensorsController sensors;
  final bool supported;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Gaps.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_walk),
                const SizedBox(width: Gaps.s),
                Text(l10n.deviceSteps, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: Gaps.s),
            ValueListenableBuilder(
              valueListenable: sensors.stepsToday,
              builder: (context, steps, _) => Text(
                steps == null ? '—' : '$steps',
                key: const Key('stepsValue'),
                style: theme.textTheme.displaySmall,
              ),
            ),
            ValueListenableBuilder(
              valueListenable: sensors.stepsError,
              builder: (context, error, _) => error == null
                  ? const SizedBox.shrink()
                  : Text(
                      l10n.deviceStepsDenied,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
            ),
            const SizedBox(height: Gaps.s),
            Text(l10n.deviceStepsHint, style: theme.textTheme.bodySmall),
            if (supported && !sensors.stepsEnabled) ...[
              const SizedBox(height: Gaps.s),
              FilledButton.tonalIcon(
                key: const Key('enableSteps'),
                onPressed: sensors.enableSteps,
                icon: const Icon(Icons.directions_walk),
                label: Text(l10n.deviceStepsEnable),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScreenTimeCard extends StatelessWidget {
  const _ScreenTimeCard({required this.sensors, required this.device});

  final SensorsController sensors;
  final DeviceRepository device;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: ValueListenableBuilder(
        valueListenable: sensors.screenTime,
        builder: (context, result, _) => ListTile(
          key: const Key('screenTimeTile'),
          leading: const Icon(Icons.phonelink_erase_outlined),
          title: Text(l10n.deviceScreenTime),
          subtitle: Text(switch (result) {
            ScreenTimeMinutes(:final minutes) => l10n.deviceScreenTimeValue(
              minutes ~/ 60,
              minutes % 60,
            ),
            ScreenTimeNoPermission() => l10n.deviceScreenTimeNoAccess,
            ScreenTimeUnsupported() || null => l10n.deviceAndroidOnly,
          }),
          trailing: result is ScreenTimeNoPermission
              ? TextButton(
                  key: const Key('grantUsageAccess'),
                  onPressed: device.openUsageAccessSettings,
                  child: Text(l10n.locationOpenSettings),
                )
              : null,
          subtitleTextStyle: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}
