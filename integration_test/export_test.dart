import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:int_pateint/export.dart';
import 'package:int_pateint/catalog.dart';
import 'package:int_pateint/history.dart';
import 'package:int_pateint/main.dart';
import 'package:int_pateint/brand.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('four pages, all eight profiles, persistent library and delete', (
    tester,
  ) async {
    expect(doctors.length, 8);
    final baseline = await PdfLibrary.list();
    for (final doctor in doctors) {
      final values = [
        'QA-MARENGO',
        '16/12/2026',
        'Aanya Sharma',
        '',
        doctor.name,
        doctor.specialty,
        'Pending specialist evaluation',
        '',
        'Fictional test entry for layout verification.\nFollow-up after evaluation.',
        'Evaluation: USD 100\nFollow-up: USD 50 per visit',
        '1–2 days',
        '10 days',
      ];
      final bytes = await generate(values, doctor);
      final report = await channel.invokeMapMethod<String, dynamic>(
        'inspectTest',
        {'bytes': bytes, 'artifact': 'qa-${doctor.id}'},
      );
      expect(report!['pages'], 4);
      expect(report['text'], contains('Aanya Sharma'));
      expect(report['text'], contains(doctor.name));
      expect(report['text'], contains('6055482037'));
      expect(report['text'], contains('KKBK0000261'));
      expect(report['text'], isNot(contains('IQBAL')));
      expect(report['text'], isNot(contains('Asmeret')));
      if (doctor == doctors.first) {
        final a = await PdfLibrary.add(bytes, 'QA-library-duplicate.pdf');
        final b = await PdfLibrary.add(bytes, 'QA-library-duplicate.pdf');
        expect(a.id, isNot(b.id));
        expect((await PdfLibrary.list()).length, baseline.length + 2);
        expect(await PdfLibrary.read(a.id), bytes);
        await PdfLibrary.delete(a.id);
        expect((await PdfLibrary.list()).any((e) => e.id == a.id), false);
        expect(await PdfLibrary.read(b.id), bytes);
        await PdfLibrary.delete(b.id);
        expect((await PdfLibrary.list()).length, baseline.length);
        // Leave one fictional case for restart and library UI checks.
        await PdfLibrary.add(
          bytes,
          'Treatment_Estimate_Aanya_Sharma_QA-MARENGO.pdf',
        );
      }
    }
    final uiValues = [
      'QA-MARENGO-SCREEN',
      '16/12/2026',
      'Aanya Sharma',
      '',
      doctors.first.name,
      doctors.first.specialty,
      'Pending specialist evaluation',
      '',
      'Fictional UI verification.',
      'Evaluation: USD 100',
      '1–2 days',
      '10 days',
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: PatientForm(initialValues: uiValues),
      ),
    );
    await tester.tap(find.text('Generate PDF'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Review document'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Aanya Sharma'), findsOneWidget);
    await tester.tap(find.byTooltip('Generated PDFs'));
    await tester.pumpAndSettle();
    final uiName = filename('Aanya Sharma', 'QA-MARENGO-SCREEN');
    expect(find.text(uiName), findsOneWidget);
    await tester.tap(find.text(uiName));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Review document'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete PDF').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text(uiName), findsOneWidget);
    await tester.tap(find.byTooltip('Delete PDF').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text(uiName), findsNothing);
  });
}
