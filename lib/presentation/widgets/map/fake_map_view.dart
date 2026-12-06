import 'package:flutter/material.dart';

import 'habit_map.dart';

/// Заглушка карты для widget-тестов (`MapsConfig.backend = MapBackend.fake`):
/// настоящие карты в тестах не работают — им нужны платформенные виджеты
/// и сеть. Маркеры показываются списком, долгое нажатие — кнопкой.
class FakeMapView extends StatelessWidget {
  const FakeMapView({super.key, required this.map});

  final HabitMap map;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        TextButton(
          key: const Key('fakeMapLongPress'),
          onPressed: map.onLongPress == null
              ? null
              : () => map.onLongPress!(map.center),
          child: const Text('long press'),
        ),
        if (map.myLocation != null)
          const Text('me', key: Key('fakeMyLocation')),
        for (final m in map.markers)
          ListTile(
            key: Key('marker_${m.id}'),
            title: Text(m.title),
            onTap: () => map.onInfoTap?.call(m.id),
          ),
      ],
    );
  }
}
