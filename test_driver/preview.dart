import 'package:flutter/material.dart';
import 'package:int_pateint/main.dart';
import 'package:int_pateint/catalog.dart';
import 'package:int_pateint/brand.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: PatientForm(
      initialValues: [
        'QA-MARENGO',
        '16/12/2026',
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
      ],
    ),
  ),
);
