import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/osm_map.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../donations/presentation/donation_labels.dart';
import '../application/impact_providers.dart';
import '../domain/impact_stats.dart';

/// The public Impact page (website: /impact): only real numbers, counted from what happens
/// in the app. One Firestore read (`stats/impact`). Works logged out too.
class ImpactScreen extends ConsumerWidget {
  const ImpactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final impact = ref.watch(impactProvider);

    Future<void> refresh() async {
      ref.invalidate(impactProvider);
      await ref.read(impactProvider.future).catchError((_) => ImpactStats.empty);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.impactTitle)),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: switch (impact) {
          AsyncValue(:final value?) => _ImpactBody(stats: value),
          AsyncValue(:final error?) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              FormMessage(friendlyError(l10n, error)),
              const SizedBox(height: 12),
              Center(
                child: OutlinedButton(onPressed: refresh, child: Text(l10n.retry)),
              ),
            ],
          ),
          _ => const _ImpactSkeleton(),
        },
      ),
    );
  }
}

/// The whole page, built from one document.
class _ImpactBody extends StatelessWidget {
  const _ImpactBody({required this.stats});

  final ImpactStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final count = NumberFormat.decimalPattern(l10n.localeName);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Text(l10n.impactIntro, style: text.bodyLarge!.copyWith(color: AppColors.muted)),
        const SizedBox(height: 18),
        StatGrid(
          children: [
            StatCard(
              icon: Icons.task_alt,
              label: l10n.kpiCompletedPickups,
              value: Text(count.format(stats.completedPickups)),
              highlight: true,
            ),
            StatCard(
              icon: Icons.volunteer_activism_outlined,
              label: l10n.kpiDonationsShared,
              value: Text(count.format(stats.totalDonations)),
            ),
            StatCard(
              icon: Icons.storefront_outlined,
              label: l10n.kpiActiveDonors,
              value: Text(count.format(stats.donors)),
            ),
            StatCard(
              icon: Icons.groups_outlined,
              label: l10n.kpiActiveReceivers,
              value: Text(count.format(stats.receivers)),
            ),
          ],
        ),
        _Section(
          title: l10n.rescuedTitle,
          summary: stats.rescued.isEmpty ? l10n.rescuedEmpty : l10n.rescuedText,
          child: stats.rescued.isEmpty ? null : _RescuedList(stats.rescued),
        ),
        _Section(
          title: l10n.foodTypesTitle,
          summary: stats.byFoodType.isEmpty
              ? l10n.foodTypesEmpty
              : l10n.foodTypesSummary(
                  l10n.foodType(stats.foodTypesSorted.first.key),
                  stats.foodTypesSorted.first.value,
                  stats.totalDonations,
                ),
          child: stats.byFoodType.isEmpty ? null : _FoodTypeBars(stats),
        ),
        _PerDaySection(stats: stats),
        _Section(
          title: l10n.mapTitle,
          summary: stats.areas.isEmpty ? l10n.mapEmpty : l10n.mapSummary(stats.areas.length),
          child: stats.areas.isEmpty ? null : _AreaMap(stats.areas),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 18, color: AppColors.subtle),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n.impactFootnote, style: text.bodySmall!.copyWith(color: AppColors.subtle)),
            ),
          ],
        ),
      ],
    );
  }
}

/// A titled card: the chart, and a one-line summary that says what the chart shows
/// (also what screen readers read instead of the chart).
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.summary, this.child});

  final String title;
  final String summary;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(title, style: text.titleMedium)),
            const SizedBox(height: 4),
            Text(summary, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
            if (child != null) ...[const SizedBox(height: 14), ExcludeSemantics(child: child!)],
          ],
        ),
      ),
    );
  }
}

/// "12.5 kg · 3 pickups" per unit. Units are never added together.
class _RescuedList extends StatelessWidget {
  const _RescuedList(this.rescued);

  final List<RescuedAmount> rescued;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final r in rescued)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.mint.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.quantity(r.quantity, r.unit), style: text.titleMedium!.copyWith(color: AppColors.primary)),
                Text(l10n.pickupsCount(r.pickups), style: text.bodySmall!.copyWith(color: AppColors.mintInk)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Donations per food type as horizontal bars: long food names stay readable, and the
/// bars grow from the start side, so they follow right-to-left by themselves.
class _FoodTypeBars extends StatelessWidget {
  const _FoodTypeBars(this.stats);

  final ImpactStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final rows = stats.foodTypesSorted;
    final max = rows.first.value;
    return Column(
      children: [
        for (final (i, MapEntry(key: type, value: n)) in rows.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 118,
                  child: Text(
                    l10n.foodType(type),
                    style: text.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: n / max),
                        duration: Duration(milliseconds: 500 + 60 * i),
                        curve: Curves.easeOutCubic,
                        builder: (_, f, _) => Container(
                          width: math.max(6, box.maxWidth * f),
                          height: 18,
                          decoration: BoxDecoration(
                            color: i == 0 ? AppColors.primary : AppColors.secondary.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 32,
                  child: Text('$n', style: text.titleSmall, textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Completed pickups per day, last 30 days (fl_chart). In Arabic the time axis runs
/// right to left, like the reading direction: today is on the left.
class _PerDaySection extends StatelessWidget {
  const _PerDaySection({required this.stats});

  final ImpactStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final days = stats.lastDays(DateTime.now());
    final total = days.fold(0, (a, d) => a + d.$2);
    final busiest = days.reduce((a, b) => b.$2 >= a.$2 ? b : a);
    // Western digits, like the counts next to them (Arabic dates would otherwise use ١٢٣).
    final short = DateFormat('d MMM', l10n.localeName)..useNativeDigits = false;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shown = rtl ? days.reversed.toList() : days;
    final maxY = math.max(3, busiest.$2).toDouble();

    return _Section(
      title: l10n.perDayTitle(impactDays),
      summary: total == 0
          ? l10n.perDayNone(impactDays)
          : l10n.perDaySummary(total, impactDays, short.format(dayDate(busiest.$1)), busiest.$2),
      child: SizedBox(
        height: 190,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            alignment: BarChartAlignment.spaceBetween,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.primary,
                getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                  '${short.format(dayDate(shown[group.x].$1))}\n${l10n.pickupsCount(rod.toY.toInt())}',
                  text.bodySmall!.copyWith(color: AppColors.white),
                ),
              ),
            ),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: (maxY / 3).ceilToDouble(),
              getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.line, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              leftTitles: rtl ? const AxisTitles() : _countTitles(maxY, text),
              rightTitles: rtl ? _countTitles(maxY, text) : const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    // A label every 7 days, counted from today, so "today" always has one.
                    final fromToday = rtl ? i : shown.length - 1 - i;
                    if (fromToday % 7 != 0) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                      child: Text(
                        short.format(dayDate(shown[i].$1)),
                        style: text.labelSmall!.copyWith(color: AppColors.subtle),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (final (i, (_, n)) in shown.indexed)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: n.toDouble(),
                      width: 6,
                      color: n == 0 ? AppColors.surfaceHigh : AppColors.primary,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: n == 0,
                        toY: maxY * 0.04,
                        color: AppColors.surfaceHigh,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  static AxisTitles _countTitles(double maxY, TextTheme text) => AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 28,
      interval: (maxY / 3).ceilToDouble(),
      getTitlesWidget: (value, meta) => SideTitleWidget(
        meta: meta,
        child: Text(value.toInt().toString(), style: text.labelSmall!.copyWith(color: AppColors.subtle)),
      ),
    ),
  );
}

/// Area cells (about 5 km each) with a circle sized by how many donations were posted
/// there. Never an exact address.
class _AreaMap extends StatelessWidget {
  const _AreaMap(this.areas);

  final List<AreaCount> areas;

  @override
  Widget build(BuildContext context) {
    final points = [for (final a in areas) a.center.latLng];
    final most = areas.map((a) => a.count).reduce(math.max);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: 260,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: points.first,
            initialZoom: 11,
            initialCameraFit: points.length > 1
                ? CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(40), maxZoom: 13)
                : null,
            // A still picture: inside a scrolling page, a draggable map would catch the
            // finger that only wanted to scroll.
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            osmTileLayer(),
            CircleLayer(
              circles: [
                for (final a in areas)
                  CircleMarker(
                    point: a.center.latLng,
                    radius: 10 + 18 * math.sqrt(a.count / most),
                    color: AppColors.accent.withValues(alpha: 0.45),
                    borderColor: AppColors.accentInk,
                    borderStrokeWidth: 1.5,
                  ),
              ],
            ),
            MarkerLayer(
              markers: [
                for (final a in areas)
                  Marker(
                    point: a.center.latLng,
                    width: 28,
                    height: 20,
                    child: Center(
                      child: Text(
                        '${a.count}',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                  ),
              ],
            ),
            const OsmAttribution(),
          ],
        ),
      ),
    );
  }
}

/// Grey boxes while loading, so the page does not jump when the numbers arrive.
class _ImpactSkeleton extends StatelessWidget {
  const _ImpactSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        const SkeletonBox(height: 18),
        const SizedBox(height: 8),
        const SkeletonBox(width: 220, height: 18),
        const SizedBox(height: 20),
        for (var row = 0; row < 2; row++) ...[
          const Row(
            children: [
              Expanded(child: SkeletonBox(height: 120, radius: AppRadius.card)),
              SizedBox(width: 12),
              Expanded(child: SkeletonBox(height: 120, radius: AppRadius.card)),
            ],
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        const SkeletonBox(height: 220, radius: AppRadius.card),
        const SizedBox(height: 18),
        const SkeletonBox(height: 220, radius: AppRadius.card),
      ],
    );
  }
}
