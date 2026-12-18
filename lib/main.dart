import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'catalog.dart';
import 'brand.dart';
import 'export.dart';
import 'history.dart';

void main() => runApp(const PatientApp());

class PatientApp extends StatelessWidget {
  const PatientApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'INT PATEINT',
    theme: appTheme(),
    home: const PatientForm(),
  );
}

class PatientForm extends StatefulWidget {
  final List<String>? initialValues;
  final List<Doctor> catalog;
  const PatientForm({super.key, this.initialValues, this.catalog = doctors});
  @override
  State<PatientForm> createState() => _PatientFormState();
}

class _PatientFormState extends State<PatientForm> {
  final form = GlobalKey<FormState>();
  final fields = List.generate(12, (_) => TextEditingController());
  final keys = List.generate(12, (_) => GlobalKey<FormFieldState>());
  Doctor? doctor;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    fields[1].text = date(DateTime.now());
    fields[0].text = 'INT-${DateTime.now().millisecondsSinceEpoch}';
    if (widget.initialValues != null) {
      for (var i = 0; i < 12; i++) {
        fields[i].text = widget.initialValues![i];
      }
      doctor = widget.catalog.first;
    }
  }

  String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  @override
  void dispose() {
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> export() async {
    if (busy) return;
    if (!form.currentState!.validate()) {
      for (final i in [1, 2, 4]) {
        if (keys[i].currentState?.hasError ?? false) {
          await Scrollable.ensureVisible(
            keys[i].currentContext!,
            duration: const Duration(milliseconds: 250),
          );
          break;
        }
      }
      return;
    }
    setState(() => busy = true);
    try {
      final bytes = await generate(fields.map((f) => f.text).toList(), doctor!);
      final name = filename(fields[2].text, fields[0].text);
      await PdfLibrary.add(bytes, name);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Preview(bytes: bytes, name: name),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is FormatException ? e.message : e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(int i) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: i == 4
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<Doctor>(
                key: keys[i],
                initialValue: doctor,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Treating Doctor *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                items: widget.catalog
                    .map((d) => DropdownMenuItem(value: d, child: Text(d.name)))
                    .toList(),
                validator: (d) => d == null ? 'Select a doctor' : null,
                onChanged: (d) {
                  setState(() {
                    doctor = d;
                    fields[4].text = d!.name;
                    fields[5].text = d.specialty;
                  });
                },
              ),
              if (doctor != null)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xffeef7f6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(
                          doctor!.thumbnail,
                          width: 70,
                          height: 98,
                          fit: BoxFit.cover,
                          errorBuilder: (_, e, s) =>
                              const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PROFILE INCLUDED',
                              style: TextStyle(
                                fontSize: 9,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
                                color: teal,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              doctor!.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              doctor!.specialty,
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1.5,
                                color: Color(0xff547079),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          )
        : TextFormField(
            key: keys[i],
            controller: fields[i],
            readOnly: i == 1 || i == 5,
            minLines: i >= 7 && i <= 9 ? 3 : 1,
            maxLines: i >= 7 && i <= 9 ? null : (i == 5 ? 3 : 1),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: '${labels[i]}${i == 1 || i == 2 ? ' *' : ''}',
              hintText: const {
                0: 'e.g. INT-2026-001',
                2: 'Full name as on passport',
                3: 'Country of residence',
                6: 'Enter investigations or required tests',
                8: 'Enter the consultant opinion',
                9: 'Enter costs and currency',
                10: 'e.g. 1â€“2 days',
                11: 'e.g. 10 days',
              }[i],
              suffixIcon: i == 1
                  ? const Icon(Icons.calendar_today_outlined, size: 19)
                  : i == 5
                  ? const Icon(Icons.lock_outline_rounded, size: 17)
                  : null,
            ),
            validator: i == 1 || i == 2 ? requiredValue : null,
            onTap: i == 1
                ? () async {
                    final parts = fields[1].text.split('/');
                    final initial = parts.length == 3
                        ? DateTime(
                            int.parse(parts[2]),
                            int.parse(parts[1]),
                            int.parse(parts[0]),
                          )
                        : DateTime.now();
                    final d = await showDatePicker(
                      context: context,
                      initialDate: initial,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) fields[1].text = date(d);
                  }
                : null,
          ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 76,
      title: const Brand(),
      actions: [
        IconButton(
          tooltip: 'Generated PDFs',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PdfLibraryScreen()),
          ),
          icon: const Icon(Icons.folder_open_outlined),
        ),
        const SizedBox(width: 8),
      ],
    ),
    bottomNavigationBar: Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xffe1e9ed))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: FilledButton(
            onPressed: busy ? null : export,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else
                  const Icon(Icons.description_outlined, size: 21),
                const SizedBox(width: 10),
                Text(busy ? 'Preparing your PDF...' : 'Generate PDF'),
                const SizedBox(width: 12),
                if (!busy) const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    ),
    body: Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [ink, Color(0xff205764)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.public_rounded,
                            color: Color(0xff7cd5c8),
                            size: 15,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'CARE WITHOUT BORDERS',
                            style: TextStyle(
                              color: Color(0xffa9dcd5),
                              fontSize: 10,
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'A clear path to care.',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -.7,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Create a treatment estimate with everything your patient needs, in one document.',
                        style: TextStyle(
                          color: Color(0xffbfd2d9),
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          for (final item in [
                            '01  Details',
                            '02  Review',
                            '03  Export',
                          ])
                            Expanded(
                              child: Text(
                                item,
                                style: const TextStyle(
                                  color: Color(0xffdaecee),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const PdfLibraryScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.folder_open_outlined, size: 19),
                    label: const Text('Generated PDFs'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'New treatment estimate',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const Text(
                      '* Required',
                      style: TextStyle(fontSize: 11, color: Color(0xff81929a)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FormSection(
                  number: '01',
                  title: 'Patient details',
                  subtitle: 'Date and patient information',
                  icon: Icons.badge_outlined,
                  children: [
                    for (final i in [1, 2]) field(i),
                  ],
                ),
                FormSection(
                  number: '02',
                  title: 'Treating specialist',
                  subtitle: 'Doctor and included profile',
                  icon: Icons.medical_services_outlined,
                  children: [field(4), field(5)],
                ),
                FormSection(
                  number: '03',
                  title: 'Treatment & estimate',
                  subtitle: 'Clinical opinion and expected costs',
                  icon: Icons.assignment_outlined,
                  children: [
                    for (final i in [6, 7, 8, 9]) field(i),
                  ],
                ),
                FormSection(
                  number: '04',
                  title: 'Stay information',
                  subtitle: 'Expected time in hospital and India',
                  icon: Icons.hotel_outlined,
                  children: [field(10), field(11)],
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 14,
                      color: Color(0xff869aa4),
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Generated PDFs are kept in your device library.',
                      style: TextStyle(fontSize: 10, color: Color(0xff869aa4)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class Preview extends StatelessWidget {
  final Uint8List bytes;
  final String name;
  const Preview({super.key, required this.bytes, required this.name});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Review document',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FilledButton.icon(
              label: const Text('Save PDF'),
              icon: const Icon(Icons.save_alt),
              onPressed: () async {
                try {
                  final saved = await channel.invokeMethod<bool>('save', {
                    'bytes': bytes,
                    'name': name,
                  });
                  if (context.mounted && saved == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('PDF saved successfully')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Save failed. Choose another destination and try again.',
                        ),
                      ),
                    );
                  }
                }
              },
            ),
            TextButton.icon(
              label: const Text('Share PDF'),
              icon: const Icon(Icons.share),
              onPressed: () => Printing.sharePdf(bytes: bytes, filename: name),
            ),
          ],
        ),
      ),
    ),
    body: PdfPreview(
      build: (_) => bytes,
      allowPrinting: false,
      allowSharing: false,
      canChangeOrientation: false,
      canChangePageFormat: false,
      canDebug: false,
      pdfFileName: name,
    ),
  );
}
