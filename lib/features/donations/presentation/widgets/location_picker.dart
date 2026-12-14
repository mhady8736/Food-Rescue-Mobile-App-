import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/geo/geo.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/osm_map.dart';

/// A small map to choose the pickup point: tap the map to put the pin there, or
/// drag the pin. [onActive] tells the page when a finger is on the map, so the
/// page stops scrolling while the person moves the map.
class LocationPicker extends StatefulWidget {
  const LocationPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.onActive,
    this.height = 240,
  });

  final GeoPoint2? value;
  final ValueChanged<GeoPoint2> onChanged;
  final ValueChanged<bool>? onActive;
  final double height;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _controller = MapController();
  final _mapKey = GlobalKey();
  bool _draggingPin = false;

  /// Where on the pin the finger grabbed it, so the pin doesn't jump under the finger.
  Offset _grab = Offset.zero;

  @override
  void didUpdateWidget(LocationPicker old) {
    super.didUpdateWidget(old);
    // A new point from outside ("use my current location"): show it.
    final v = widget.value;
    if (v != null && v != old.value && !_draggingPin) {
      _controller.move(v.latLng, _controller.camera.zoom < 15 ? 16 : _controller.camera.zoom);
    }
  }

  Offset _local(Offset global) =>
      (_mapKey.currentContext!.findRenderObject()! as RenderBox).globalToLocal(global);

  void _pinDown(PointerDownEvent e) {
    final pin = _controller.camera.latLngToScreenOffset(widget.value!.latLng);
    _grab = pin - _local(e.position);
    setState(() => _draggingPin = true);
  }

  void _pinMove(PointerMoveEvent e) {
    if (!_draggingPin) return;
    final point = _controller.camera.screenOffsetToLatLng(_local(e.position) + _grab);
    widget.onChanged(point.geo);
  }

  void _pinUp(PointerEvent _) => setState(() => _draggingPin = false);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = widget.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Listener(
          onPointerDown: (_) => widget.onActive?.call(true),
          onPointerUp: (_) => widget.onActive?.call(false),
          onPointerCancel: (_) => widget.onActive?.call(false),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              height: widget.height,
              child: Semantics(
                label: l10n.mapPickHint,
                child: FlutterMap(
                  key: _mapKey,
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: (value ?? cairo).latLng,
                    initialZoom: value == null ? 11 : 16,
                    maxZoom: osmMaxZoom,
                    interactionOptions: InteractionOptions(
                      flags: _draggingPin
                          ? InteractiveFlag.none
                          : InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onTap: (_, point) => widget.onChanged(point.geo),
                  ),
                  children: [
                    osmTileLayer(),
                    if (value != null)
                      MarkerLayer(
                        markers: [
                          pinMarker(
                            value,
                            size: 48,
                            child: Semantics(
                              label: l10n.pinLabel,
                              child: Listener(
                                onPointerDown: _pinDown,
                                onPointerMove: _pinMove,
                                onPointerUp: _pinUp,
                                onPointerCancel: _pinUp,
                                child: MapPin(size: 48, color: _draggingPin ? AppColors.accentInk : AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const OsmAttribution(),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.mapPickHint,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
