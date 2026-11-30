import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../routing/application/places.dart';
import '../../routing/application/route_query.dart';
import '../../routing/domain/routing.dart';
import '../application/recurring_trips.dart';
import '../application/saved_places.dart';
import 'place_editor_screen.dart';

/// `/planner/trip/:id` · create or edit a recurring trip.
class TripEditorScreen extends ConsumerStatefulWidget {
  const TripEditorScreen({super.key, required this.tripId});

  /// `new` to create.
  final String tripId;

  @override
  ConsumerState<TripEditorScreen> createState() => _TripEditorScreenState();
}

class _TripEditorScreenState extends ConsumerState<TripEditorScreen> {
  late final RecurringTrip? _existing = ref
      .read(recurringTripsProvider.notifier)
      .byId(widget.tripId);
  late Place? _from = _existing?.from ?? _savedOf(SavedPlaceKind.home);
  late Place? _to = _existing?.to ?? _savedOf(SavedPlaceKind.uni);
  late Set<int> _days = {
    ...(_existing?.days ?? const {1, 2, 3, 4, 5}),
  };
  late TimeOfDay _arrive =
      _existing?.arriveBy ?? const TimeOfDay(hour: 8, minute: 0);
  late RouteCriterion _criterion =
      _existing?.criterion ?? RouteCriterion.fastest;
  late bool _notify = _existing?.notify ?? false;

  Place? _savedOf(SavedPlaceKind k) {
    for (final p in ref.read(savedPlacesProvider)) {
      if (p.kind == k) return p.asPlace;
    }
    return null;
  }

  bool get _valid => _from != null && _to != null && _days.isNotEmpty;

  void _save() {
    if (!_valid) return;
    ref
        .read(recurringTripsProvider.notifier)
        .upsert(
          RecurringTrip(
            id: _existing?.id ?? 't${DateTime.now().microsecondsSinceEpoch}',
            from: _from!.kind == PlaceKind.currentLocation
                ? Place.point(_from!.position, name: 'Punto de salida')
                : _from!,
            to: _to!,
            days: _days,
            arriveBy: _arrive,
            criterion: _criterion,
            notify: _notify,
          ),
        );
    _close();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/planner');

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _existing == null ? 'Nuevo viaje frecuente' : 'Editar viaje',
        ),
        actions: [
          if (_existing != null)
            IconButton(
              tooltip: 'Eliminar viaje',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final deleted = await confirmDelete(
                  context,
                  title: '¿Eliminar este viaje?',
                  message:
                      '${_existing.from.name} → ${_existing.to.name} dejará de '
                      'aparecer en tus viajes frecuentes.',
                  toast: 'Viaje eliminado',
                  onDelete: () => ref
                      .read(recurringTripsProvider.notifier)
                      .remove(_existing.id),
                );
                if (deleted && mounted) _close();
              },
            ),
        ],
      ),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          children: [
            PlaceField(
              label: 'Desde',
              value: _from,
              onChanged: (p) => setState(() => _from = p),
            ),
            const SizedBox(height: AppSpacing.md),
            PlaceField(
              label: 'Hasta',
              value: _to,
              allowCurrentLocation: false,
              onChanged: (p) => setState(() => _to = p),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Días', style: tt.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var d = 1; d <= 7; d++)
                  Semantics(
                    label: kDayNames[d - 1],
                    excludeSemantics: true,
                    selected: _days.contains(d),
                    button: true,
                    child: FilterChip(
                      label: Text(kDayLetters[d - 1]),
                      showCheckmark: false,
                      selected: _days.contains(d),
                      onSelected: (v) => setState(() {
                        _days = {..._days};
                        v ? _days.add(d) : _days.remove(d);
                      }),
                    ),
                  ),
              ],
            ),
            if (_days.isEmpty)
              Text('Elige al menos un día.', style: tt.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: const Text('Llegar a las'),
              trailing: NumText(
                Fmt.timeOfDay(_arrive),
                style: tt.titleLarge!.copyWith(
                  fontFeatures: AppTypography.tabular,
                ),
              ),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: _arrive,
                );
                if (t != null && mounted) setState(() => _arrive = t);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Preferir', style: tt.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final c in RouteCriterion.values)
                  ChoiceChip(
                    label: Text(c.uiLabel),
                    selected: _criterion == c,
                    onSelected: (_) => setState(() => _criterion = c),
                  ),
              ],
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _notify,
              onChanged: (v) => setState(() => _notify = v),
              title: const Text('Aviso antes de salir'),
              subtitle: const Text(
                'Las notificaciones llegarán en una próxima versión.',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _valid ? _save : null,
              child: const Text('Guardar viaje'),
            ),
          ],
        ),
      ),
    );
  }
}
