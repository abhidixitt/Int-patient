import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:int_pateint/export.dart';
import 'package:int_pateint/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final values = [
    'QA-001',
    '15/11/2026',
    'Aanya Sharma',
    'Nepal',
    doctors.first.name,
    doctors.first.specialty,
    'Pending specialist evaluation',
    '',
    'Fictional test entry for layout verification.\nFollow-up details to be entered after evaluation.',
    'Evaluation: USD 100\nFollow-up: USD 50 per visit',
    '1\u20132 days',
    '10 days',
  ];
  test('fictional estimate generates PDF', () async {
    final bytes = await estimatePage(values);
    expect(bytes.length, greaterThan(1000));
    await File('output/estimate_overlay.pdf').writeAsBytes(bytes);
    final long = [...values];
    long[8] = List.filled(200, 'long opinion').join('\n');
    String? error;
    await estimatePage(long, onOverflow: (message) => error = message);
    expect(error, contains('Consultant Opinion'));
  });
}
