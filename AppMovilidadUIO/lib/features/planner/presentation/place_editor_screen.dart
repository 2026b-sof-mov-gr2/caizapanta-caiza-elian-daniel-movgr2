import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../routing/application/places.dart';
import '../../routing/presentation/widgets/place_picker.dart';
import '../application/saved_places.dart';

/// Tappable field that shows a chosen [Place] and opens the picker.
class PlaceField extends StatelessWidget {
  const PlaceField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.allowCurrentLocation = true,
  });

  final String label;
  final Place? value;
  final ValueChanged<Place> onChanged;
  final bool allowCurrentLocation;

  @override
  Widget build(BuildContext context) {
    final v = value;
    Future<void> pick() async {
      final p = await showPlacePicker(
        context,
        title: label,
        allowCurrentLocation: allowCurrentLocation,
      );
      if (p != null && context.mounted) onChanged(p);
    }

    return Semantics(
      button: true,
      label: '$label: ${v?.name ?? 'sin elegir'}',
      excludeSemantics: true,
      onTap: pick,
      child: InkWell(
        borderRadius: AppRadii.field,
        onTap: pick,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(v?.icon ?? Icons.place_outlined),
            suffixIcon: const Icon(Icons.chevron_right),
          ),
          isEmpty: v == null,
          child: v == null
              ? null
              : Text(v.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

/// `/planner/place/:id` · create or edit a saved place.
class PlaceEditorScreen extends ConsumerStatefulWidget {
  const PlaceEditorScreen({super.key, required this.placeId, this.kind});

  /// `new` to create.
  final String placeId;
  final SavedPlaceKind? kind;

  @override
  ConsumerState<PlaceEditorScreen> createState() => _PlaceEditorScreenState();
}

class _PlaceEditorScreenState extends ConsumerState<PlaceEditorScreen> {
  late final SavedPlace? _existing = ref
      .read(savedPlacesProvider.notifier)
      .byId(widget.placeId);
  late SavedPlaceKind _kind =
      _existing?.kind ?? widget.kind ?? SavedPlaceKind.other;
  late final TextEditingController _label = TextEditingController(
    text: _existing?.label ?? _kind.defaultLabel,
  );
  late Place? _place = _existing?.place;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _save() {
    final place = _place;
    if (place == null) return;
    final label = _label.text.trim().isEmpty
        ? _kind.defaultLabel
        : _label.text.trim();
    ref
        .read(savedPlacesProvider.notifier)
        .upsert(
          SavedPlace(
            id: _existing?.id ?? 'p${DateTime.now().microsecondsSinceEpoch}',
            kind: _kind,
            label: label,
            // A GPS fix is stored as a plain point so it is not "Tu ubicación".
            place: place.kind == PlaceKind.currentLocation
                ? Place.point(place.position, name: label)
                : place,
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
        title: Text(_existing == null ? 'Nuevo lugar' : 'Editar lugar'),
        actions: [
          if (_existing != null)
            IconButton(
              tooltip: 'Eliminar lugar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final deleted = await confirmDelete(
                  context,
                  title: '¿Eliminar "${_existing.label}"?',
                  message: 'Se quitará de tus lugares guardados.',
                  toast: 'Lugar eliminado',
                  onDelete: () => ref
                      .read(savedPlacesProvider.notifier)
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
            Text('Tipo', style: tt.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final k in SavedPlaceKind.values)
                  ChoiceChip(
                    avatar: Icon(k.icon),
                    showCheckmark: false,
                    label: Text(k.defaultLabel),
                    selected: _kind == k,
                    onSelected: (_) => setState(() {
                      if (_label.text == _kind.defaultLabel) {
                        _label.text = k.defaultLabel;
                      }
                      _kind = k;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _label,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: AppSpacing.lg),
            PlaceField(
              label: 'Ubicación',
              value: _place,
              onChanged: (p) => setState(() => _place = p),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _place == null ? null : _save,
              child: const Text('Guardar'),
            ),
            if (_place == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  'Elige la ubicación para poder guardar.',
                  style: tt.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
