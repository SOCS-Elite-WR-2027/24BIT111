import 'package:flutter_test/flutter_test.dart';
import 'package:workiva/main.dart';

void main() {
  testWidgets('Workiva app renders bottom navigation', (tester) async {
    await tester.pumpWidget(const WorkivaApp());

    expect(find.text('Workiva'), findsOneWidget);
    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Workshops'), findsOneWidget);
    expect(find.text('Organizers'), findsOneWidget);
    expect(find.text('Follow-ups'), findsOneWidget);
  });
}
