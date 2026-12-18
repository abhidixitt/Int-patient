import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:int_pateint/catalog.dart';
import 'package:int_pateint/main.dart';

void main() {
  testWidgets('fixture catalog updates specialty and thumbnail', (
    tester,
  ) async {
    const fixtures = [
      Doctor(
        'alpha',
        'QA Alpha',
        'Cardiology fixture',
        'assets/marengo_brochure.pdf',
      ),
      Doctor(
        'beta',
        'QA Beta',
        'Neurology fixture',
        'assets/marengo_sumant_gupta.pdf',
      ),
    ];
    await tester.pumpWidget(
      const MaterialApp(home: PatientForm(catalog: fixtures)),
    );
    final dropdown = find.byType(DropdownButtonFormField<Doctor>);
    for (final record in fixtures) {
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(record.name).last);
      await tester.pumpAndSettle();
      expect(find.text(record.specialty), findsWidgets);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == record.thumbnail,
        ),
        findsOneWidget,
      );
    }
  });
}
