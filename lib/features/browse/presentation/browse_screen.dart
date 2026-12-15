import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/geo/geo.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/location_prompt.dart';
import '../../../shared/widgets/osm_map.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../donations/application/donation_providers.dart';
import '../../donations/domain/browse_filter.dart';
import '../../donations/domain/donation.dart';
import '../../donations/presentation/donation_labels.dart';
import '../../donations/presentation/widgets/donation_card.dart';

/// Receiver tab "Browse food": available donations, nearest first, with filters
/// (food type, search, distance) and a list / map switch.
class BrowseScreen extends ConsumerStatefulWidget {
  const BrowseScreen({super.key});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends ConsumerState<BrowseScreen> {
  /// We offer the location popup automatically once per app run, not on every visit.
  static bool _offeredLocation = false;

  /// Remembered while the app runs, so switching tabs doesn't lose it.
  static GeoPoint2? _lastLocation;

  final _search = TextEditingController();
  GeoPoint2? _me = _lastLocation;
  bool _locating = false;
  FoodType? _foodType;
  int? _maxKm = defaultBrowseKm;
  bool _mapView = false;

  @override
  void initState() {
    super.initState();
    if (!_offeredLocation) {
      _offeredLocation = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _locate(quiet: true));
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _locate({bool quiet = false}) async {
    setState(() => _locating = true);
    final point = await askForLocation(context, ref, quiet: quiet);
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (point != null) _me = _lastLocation = point;
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(availableDonationsProvider);
    await ref.read(availableDonationsProvider.future).catchError((_) => const <Donation>[]);
  }

  bool get _filtered => _foodType != null || _search.text.trim().isNotEmpty || (_me != null && _maxKm != null);

  void _clearFilters() => setState(() {
    _foodType = null;
    _search.clear();
    _maxKm = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final donations = ref.watch(availableDonationsProvider);
    final now = DateTime.now();

    final items = browseResults(
      donations.value ?? const [],
      now: now,
      me: _me,
      foodType: _foodType,
      search: _search.text,
      maxKm: _maxKm,
      foodTypeLabel: l10n.foodType,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.browseFood),
        actions: [
          IconButton(
            tooltip: _mapView ? l10n.viewList : l10n.viewMap,
            icon: Icon(_mapView ? Icons.view_list_outlined : Icons.map_outlined),
            onPressed: () => setState(() => _mapView = !_mapView),
          ),
        ],
      ),
      body: Column(
        children: [
          _Filters(
            search: _search,
            foodType: _foodType,
            maxKm: _maxKm,
            hasLocation: _me != null,
            onSearch: () => setState(() {}),
            onFoodType: (t) => setState(() => _foodType = t),
            onMaxKm: (km) => setState(() => _maxKm = km),
          ),
          if (_me == null) _LocationBanner(locating: _locating, onUse: _locate) else const SizedBox(height: 4),
          if (donations.hasValue)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.browseCount(items.length), style: text.titleSmall)),
                  Text(
                    _me != null ? l10n.sortedByDistance : l10n.sortedBySoonest,
                    style: text.bodySmall!.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          Expanded(
            child: switch (donations) {
              AsyncValue(:final error?, hasValue: false) => RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(padding: const EdgeInsets.all(20), children: [FormMessage(friendlyError(l10n, error))]),
              ),
              AsyncValue(hasValue: false) => const SkeletonList(),
              _ when _mapView => _BrowseMap(items: items, me: _me, now: now, onRefresh: _refresh),
              _ => RefreshIndicator(
                onRefresh: _refresh,
                child: items.isEmpty
                    ? _EmptyState(filtered: _filtered, onClear: _clearFilters)
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => DonationCard(
                          donation: items[i].donation,
                          km: items[i].km,
                          now: now,
                          onTap: () => context.push(AppRoutes.donation(items[i].donation.id)),
                        ),
                      ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// The search box, the food type and the maximum distance. The screen owns the values.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.search,
    required this.foodType,
    required this.maxKm,
    required this.hasLocation,
    required this.onSearch,
    required this.onFoodType,
    required this.onMaxKm,
  });

  final TextEditingController search;
  final FoodType? foodType;
  final int? maxKm;
  final bool hasLocation;
  final VoidCallback onSearch;
  final ValueChanged<FoodType?> onFoodType;
  final ValueChanged<int?> onMaxKm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const dense = InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        children: [
          TextField(
            controller: search,
            textInputAction: TextInputAction.search,
            onChanged: (_) => onSearch(),
            decoration: dense.copyWith(
              hintText: l10n.searchPlaceholder,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        search.clear();
                        onSearch();
                      },
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<FoodType?>(
                  initialValue: foodType,
                  key: ValueKey(foodType),
                  isExpanded: true,
                  decoration: dense.copyWith(labelText: l10n.fieldFoodType),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.allFoodTypes, overflow: TextOverflow.ellipsis)),
                    for (final t in FoodType.values)
                      DropdownMenuItem(
                        value: t,
                        child: Text(l10n.foodType(t), overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: onFoodType,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: hasLocation ? maxKm : null,
                  key: ValueKey((maxKm, hasLocation)),
                  isExpanded: true,
                  decoration: dense.copyWith(labelText: l10n.maxDistanceLabel),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.anyDistance, overflow: TextOverflow.ellipsis)),
                    for (final km in browseDistances)
                      DropdownMenuItem(
                        value: km,
                        child: Text(l10n.withinKm(km), overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  // Distance needs the phone's location.
                  onChanged: hasLocation ? onMaxKm : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shown while we have no location: sorting by nearest and the distance filter need one.
class _LocationBanner extends StatelessWidget {
  const _LocationBanner({required this.locating, required this.onUse});

  final bool locating;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.accentSoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_off_outlined, color: AppColors.accentInk, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.locationOffBanner, style: Theme.of(context).textTheme.bodySmall)),
          TextButton(
            onPressed: locating ? null : onUse,
            child: locating
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.useMyLocation, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered, required this.onClear});

  final bool filtered;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
            child: Icon(
              filtered ? Icons.filter_alt_off_outlined : Icons.no_food_outlined,
              size: 40,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          filtered ? l10n.emptyFilteredTitle : l10n.emptyTitle,
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          filtered ? l10n.emptyFilteredText : l10n.emptyText,
          style: text.bodyMedium!.copyWith(color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
        if (filtered) ...[
          const SizedBox(height: 20),
          Center(
            child: OutlinedButton(onPressed: onClear, child: Text(l10n.clearFilters)),
          ),
        ],
      ],
    );
  }
}

/// The map view: one pin per donation, a blue dot for the phone. Tap a pin to
/// see the donation's card.
class _BrowseMap extends StatelessWidget {
  const _BrowseMap({required this.items, required this.me, required this.now, required this.onRefresh});

  final List<BrowseItem> items;
  final GeoPoint2? me;
  final DateTime now;
  final Future<void> Function() onRefresh;

  void _preview(BuildContext context, BrowseItem item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: DonationCard(
            donation: item.donation,
            km: item.km,
            now: now,
            onTap: () {
              Navigator.pop(sheet);
              context.push(AppRoutes.donation(item.donation.id));
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final points = [for (final i in items) i.donation.location.latLng];
    final fit = points.length >= 2 || (points.isNotEmpty && me != null)
        ? CameraFit.coordinates(coordinates: [...points, ?me?.latLng], padding: const EdgeInsets.all(48), maxZoom: 15)
        : null;

    return Stack(
      children: [
        FlutterMap(
          // A new map (and a new camera fit) whenever the filtered pins change.
          key: ValueKey(Object.hashAll([me, for (final i in items) i.donation.id])),
          options: MapOptions(
            initialCenter: (me ?? (items.isEmpty ? cairo : items.first.donation.location)).latLng,
            initialZoom: 13,
            initialCameraFit: fit,
            maxZoom: osmMaxZoom,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          ),
          children: [
            osmTileLayer(),
            MarkerLayer(
              markers: [
                if (me != null) meMarker(me!, l10n.youAreHere),
                for (final item in items)
                  pinMarker(
                    item.donation.location,
                    key: ValueKey(item.donation.id),
                    child: GestureDetector(
                      onTap: () => _preview(context, item),
                      child: Semantics(
                        button: true,
                        label: '${l10n.foodType(item.donation.foodType)}, ${l10n.viewDetails}',
                        child: MapPin(
                          icon: Icons.location_on,
                          color: item.donation.expiryTime.difference(now).inHours < 3
                              ? AppColors.accentInk
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const OsmAttribution(),
          ],
        ),
        PositionedDirectional(
          top: 8,
          end: 8,
          child: FloatingActionButton.small(
            heroTag: 'browse-refresh',
            tooltip: l10n.retry,
            onPressed: onRefresh,
            child: const Icon(Icons.refresh),
          ),
        ),
      ],
    );
  }
}
