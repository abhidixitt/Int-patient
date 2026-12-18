import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'catalog.dart';

const labels = [
  'Reference',
  'Date',
  'Patient Name',
  'Country',
  'Treating Doctor',
  'Specialty',
  'Investigations',
  'Success Rate',
  'Consultant Opinion',
  'Tentative Cost',
  'Hospital Stay',
  'India Stay',
];
const channel = MethodChannel('int_pateint/pdf');
String? requiredValue(String? value) =>
    value == null || value.trim().isEmpty ? 'Required' : null;
String filename(String name, String ref) =>
    'Treatment_Estimate_${name}_$ref.pdf'.replaceAll(RegExp(r'[^\w.\-]'), '_');
String exportDate(String value) {
  final parts = value.split('/');
  if (parts.length != 3) return value;
  final d = DateTime(
    int.parse(parts[2]),
    int.parse(parts[1]),
    int.parse(parts[0]),
  );
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
}

Future<Uint8List> estimatePage(
  List<String> values, {
  void Function(String)? onOverflow,
}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/DejaVuSans.ttf'));
  final doc = pw.Document();
  final widgets = <pw.Widget>[];
  final data = [...values];
  data[1] = exportDate(values[1]);
  final rows = <List<int>>[
    [1],
    [2],
    [4, 5],
    [6],
    [7],
    [8],
    [9],
    [10],
    [11],
  ];
  double needed(String value, double width) {
    final text = pw.Text(value, style: pw.TextStyle(font: font, fontSize: 8.5));
    text.layout(
      pw.Context(
        document: doc.document,
      ).inheritFrom(pw.ThemeData.withFont(base: font)),
      pw.BoxConstraints(maxWidth: width - 10),
    );
    return text.box!.height + 5;
  }

  final doctorHeight = [
    26.0,
    needed(data[4], 144),
    needed(data[5], 192),
  ].reduce((a, b) => a > b ? a : b);
  if (doctorHeight > 70) {
    onOverflow?.call(
      'Specialty is too long for its PDF cell. Shorten the doctor catalog specialty.',
    );
    return Uint8List(0);
  }
  final heights = <double>[
    15,
    20,
    doctorHeight,
    20,
    18,
    63,
    154 - doctorHeight,
    18,
    18,
  ];
  double y = 111.5;
  bool cell(String text, double x, double width, double height, bool label) {
    final style = pw.TextStyle(
      font: font,
      fontSize: label ? 8 : 8.5,
      color: label ? PdfColors.white : PdfColors.black,
    );
    final measure = pw.Text(text, style: style);
    measure.layout(
      pw.Context(
        document: doc.document,
      ).inheritFrom(pw.ThemeData.withFont(base: font)),
      pw.BoxConstraints(maxWidth: width - 10),
    );
    if (measure.box!.height > height - 5) return false;
    widgets.add(
      pw.Positioned(
        left: x,
        top: y,
        child: pw.Container(
          width: width,
          height: height,
          padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
          decoration: pw.BoxDecoration(
            color: label ? PdfColor.fromHex('#43536b') : PdfColors.white,
            border: pw.Border.all(color: PdfColors.grey, width: .45),
          ),
          child: pw.Text(text, style: style),
        ),
      ),
    );
    return true;
  }

  for (var r = 0; r < rows.length; r++) {
    final h = heights[r];
    double x = 36.5;
    if (r == 0) {
      cell('', x, 236, h, true);
      x += 236;
      cell('Date', x, 92, h, true);
      x += 92;
      if (!cell(data[1], x, 192, h, false)) {
        onOverflow?.call('Date cannot fit in its PDF cell.');
        return Uint8List(0);
      }
    } else {
      for (final i in rows[r]) {
        final lw = i == 5 ? 88.0 : 96.0;
        final vw = rows[r].length == 1
            ? 424.0
            : i == 4
            ? 144.0
            : 192.0;
        cell(labels[i], x, lw, h, true);
        x += lw;
        if (!cell(data[i], x, vw, h, false)) {
          onOverflow?.call(
            '${labels[i]} is too long for its PDF cell. Shorten this field.',
          );
          return Uint8List(0);
        }
        x += vw;
      }
    }
    y += h;
  }
  doc.addPage(
    pw.Page(
      pageFormat: const PdfPageFormat(595.32, 841.92),
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Stack(children: widgets),
    ),
  );
  return doc.save();
}

Future<Uint8List> bankDatePage(String value) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/DejaVuSans.ttf'));
  final d = pw.Document();
  d.addPage(
    pw.Page(
      pageFormat: const PdfPageFormat(595.32, 841.92),
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Stack(
        children: [
          pw.Positioned(
            left: 75,
            top: 183,
            child: pw.Text(
              exportDate(value),
              style: pw.TextStyle(font: font, fontSize: 10),
            ),
          ),
        ],
      ),
    ),
  );
  return d.save();
}

Future<Uint8List> generate(List<String> values, Doctor doctor) async {
  String? overflow;
  final overlay = await estimatePage(values, onOverflow: (e) => overflow = e);
  if (overflow != null) throw FormatException(overflow!);
  try {
    Future<Uint8List> asset(String path) async =>
        (await rootBundle.load(path)).buffer.asUint8List();
    return (await channel.invokeMethod<Uint8List>('compose', {
      'brochure': await asset('assets/marengo_brochure.pdf'),
      'template': await asset('assets/marengo_estimate_clean.pdf'),
      'overlay': overlay,
      'bank': await asset('assets/marengo_bank_clean.pdf'),
      'bankOverlay': await bankDatePage(values[1]),
      'profile': await asset(doctor.profile),
    }))!;
  } catch (e) {
    throw Exception(
      'Cannot export for ${doctor.name}. Check the supplied single-page profile at ${doctor.profile}. $e',
    );
  }
}
