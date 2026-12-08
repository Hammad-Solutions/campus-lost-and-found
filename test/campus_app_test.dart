import 'package:campus_lost_and_found/main.dart';
// Keep this import compatible with older Flutter SDKs.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('searches by location and opens a report', (tester) async {
    await tester.pumpWidget(const CampusApp());
    await tester.enterText(find.byKey(const ValueKey('search')), 'library');
    await tester.pumpAndSettle();
    expect(find.text('USB-C charger'), findsOneWidget);
    expect(find.text('Graphing calculator'), findsNothing);
    await tester.tap(find.text('USB-C charger'));
    await tester.pumpAndSettle();
    expect(find.text('Report details'), findsOneWidget);
    expect(find.text('Library, first floor'), findsOneWidget);
  });

  testWidgets('filter and search can produce an empty state', (tester) async {
    await tester.pumpWidget(const CampusApp());
    await tester.tap(find.widgetWithText(ChoiceChip, 'Found'));
    await tester.pumpAndSettle();
    expect(find.text('Graphing calculator'), findsOneWidget);
    expect(find.text('Blue sketchbook'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('search')), 'nonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No matching reports.'), findsOneWidget);
  });

  testWidgets('validates and adds a report in the current session', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusApp());
    await tester.tap(find.text('Report item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save report'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(3));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item name'),
      'Bike helmet',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Campus location'),
      'West Gate',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'White helmet.',
    );
    await tester.ensureVisible(find.text('Save report'));
    await tester.tap(find.text('Save report'));
    await tester.pumpAndSettle();
    expect(find.text('Bike helmet'), findsOneWidget);
  });
}
