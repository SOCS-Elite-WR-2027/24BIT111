import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workiva/main.dart';
import 'package:workiva/models/workshop.dart';
import 'package:workiva/state/workiva_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Workiva shows seeded overview and navigates across tabs',
      (tester) async {
    final store = WorkivaStore();
    await store.init();

    await tester.pumpWidget(WorkivaApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Workiva'), findsOneWidget);
    expect(find.text('Neighbourhood Workshop Hub'), findsOneWidget);

    await tester.tap(find.text('Workshops'));
    await tester.pumpAndSettle();
    expect(find.text('Balcony Composting & Soil Health'), findsOneWidget);

    await tester.tap(find.text('Organizers'));
    await tester.pumpAndSettle();
    expect(find.text('Meera Nair'), findsOneWidget);

    await tester.tap(find.text('Follow-ups'));
    await tester.pumpAndSettle();
    expect(
      find.text('Print 25 large-font scam safety checklists'),
      findsOneWidget,
    );
  });

  test('WorkivaStore updates workshop status and toggles follow-ups', () async {
    final store = WorkivaStore();
    await store.init();

    final initialId = store.workshops.first.id;
    await store.updateWorkshopStatus(initialId, WorkshopStatus.completed);
    expect(store.workshopById(initialId)?.status, WorkshopStatus.completed);

    final pendingBefore = store.pendingFollowUpsCount;
    final firstPending = store.followUps.firstWhere((f) => !f.isResolved);
    await store.toggleFollowUpResolved(firstPending.id);
    expect(store.pendingFollowUpsCount, pendingBefore - 1);
  });
}
