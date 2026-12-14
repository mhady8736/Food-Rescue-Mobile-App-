import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/impact_repository.dart';
import '../domain/impact_stats.dart';

/// Read once when the page opens; pull to refresh reads again (one document each time).
final impactProvider = FutureProvider.autoDispose<ImpactStats>((ref) => ref.watch(impactRepositoryProvider).fetch());
