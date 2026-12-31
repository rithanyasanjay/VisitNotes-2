import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visit_notes_2/app.dart';

void main() {
  testWidgets('Visit Notes 2.0 renders home screen and bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    expect(find.text('Visit Notes 2.0'), findsOneWidget);
    expect(find.text('Service Categories'), findsOneWidget);
    expect(find.text('Aadhaar'), findsOneWidget);
    expect(find.text('PAN'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Popular Government Services'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Popular Government Services'), findsOneWidget);
  });

  testWidgets('Tapping a category navigates to its services screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();

    expect(find.text('Aadhaar Address & Demographic Update'), findsOneWidget);
    expect(find.text('Mobile Number & Email Linking'), findsOneWidget);
  });

  testWidgets('Navigating between tabs displays expected screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Visit Notes'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming Schedule'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Dark Mode'), findsOneWidget);
  });

  testWidgets('Tapping New Note opens the create note form',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('New Note'));
    await tester.pumpAndSettle();

    expect(find.text('New Visit Note'), findsOneWidget);
    expect(find.text('Save Visit Note'), findsOneWidget);
  });
}
