import 'package:flutter_test/flutter_test.dart';
import 'package:int_pateint/export.dart';
import 'package:int_pateint/catalog.dart';
import 'package:int_pateint/main.dart';

void main() {
  test('required fields reject empty input', () {
    expect(requiredValue('  '), 'Required');
    expect(requiredValue('QA-001'), null);
  });
  test('doctor profile mapping', () {
    expect(doctors.first.id, 'sumant-gupta');
    expect(doctors.first.profile, 'assets/marengo_sumant_gupta.pdf');
  });
  testWidgets('inline validation', (tester) async {
    await tester.pumpWidget(const PatientApp());
    await tester.tap(find.text('Generate PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsWidgets);
  });
}
