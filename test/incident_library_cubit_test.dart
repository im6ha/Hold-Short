import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/logic/incident_library_cubit.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late IncidentRepository incidents;
  late BillingRepository billing;
  late IncidentLibraryCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    incidents = IncidentRepository(latency: Duration.zero);
    billing = BillingRepository(
      store,
      latency: Duration.zero,
      purchaseLatency: Duration.zero,
    );
    cubit = IncidentLibraryCubit(incidents, billing);
    await cubit.load();
  });

  tearDown(() async {
    await cubit.close();
    incidents.dispose();
    billing.dispose();
  });

  List<String> visibleIds() => cubit.state.visibleEntries.map((e) => e.incident.id).toList();

  test('loads all six incidents', () {
    expect(cubit.state.status, LibraryStatus.loaded);
    expect(visibleIds().length, 6);
  });

  test('search matches names and aircraft', () {
    cubit.setQuery('qantas');
    expect(visibleIds(), ['qf32']);

    cubit.setQuery('airbus a320');
    expect(visibleIds().toSet(), {'us1549', 'ac759'});
  });

  test('category chips filter the list', () {
    cubit.selectCategory(IncidentCategory.fuel);
    expect(visibleIds().toSet(), {'ac143', 'at236'});

    cubit.selectCategory(null);
    expect(visibleIds().length, 6);
  });

  test('status filter uses replay progress', () {
    cubit.setStatusFilter(IncidentStatusFilter.completed);
    expect(visibleIds().toSet(), {'qf32', 'ac143'});

    cubit.setStatusFilter(IncidentStatusFilter.inProgress);
    expect(visibleIds(), ['us1549']);
  });

  test('sorting by newest puts the most recent incident first', () {
    cubit.setSort(IncidentSort.newest);
    expect(visibleIds().first, 'ac759');
  });

  test('resetFilters restores the default view', () {
    cubit.setQuery('qantas');
    cubit.selectCategory(IncidentCategory.mechanical);
    cubit.setSort(IncidentSort.shortest);
    cubit.resetFilters();

    expect(cubit.state.hasActiveFilters, isFalse);
    expect(visibleIds().length, 6);
  });

  test('Pro incidents are locked until Pro is unlocked', () async {
    bool locked(String id) =>
        cubit.state.entries.firstWhere((e) => e.incident.id == id).locked;

    expect(locked('ac759'), isTrue);
    expect(locked('ac143'), isFalse);

    await billing.purchase();
    await Future<void>.delayed(Duration.zero);

    expect(locked('ac759'), isFalse);
  });
}
