import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'export.dart';
import 'main.dart';
import 'brand.dart';

class SavedPdf {
  final String id, name;
  final DateTime createdAt;
  final int size;
  SavedPdf(this.id, this.name, this.createdAt, this.size);
  factory SavedPdf.parse(String text) {
    final data = jsonDecode(text) as Map<String, dynamic>;
    return SavedPdf(
      data['id'],
      data['name'],
      DateTime.fromMillisecondsSinceEpoch(data['createdAt']),
      data['size'],
    );
  }
}

class PdfLibrary {
  static Future<SavedPdf> add(Uint8List bytes, String name) async =>
      SavedPdf.parse(
        (await channel.invokeMethod<String>('archiveAdd', {
          'bytes': bytes,
          'name': name,
        }))!,
      );
  static Future<List<SavedPdf>> list() async {
    final raw = await channel.invokeListMethod<String>('archiveList') ?? [];
    return raw.map(SavedPdf.parse).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<Uint8List> read(String id) async =>
      (await channel.invokeMethod<Uint8List>('archiveRead', {'id': id}))!;
  static Future<void> delete(String id) async {
    await channel.invokeMethod('archiveDelete', {'id': id});
  }
}

class PdfLibraryScreen extends StatefulWidget {
  const PdfLibraryScreen({super.key});
  @override
  State<PdfLibraryScreen> createState() => _PdfLibraryScreenState();
}

class _PdfLibraryScreenState extends State<PdfLibraryScreen> {
  List<SavedPdf>? entries;
  String? error;
  String query = '';
  bool busy = false;
  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    try {
      final data = await PdfLibrary.list();
      if (mounted) {
        setState(() {
          entries = data;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = 'Could not load generated PDFs. Please try again.',
        );
      }
    }
  }

  void failure(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> open(SavedPdf entry) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final bytes = await PdfLibrary.read(entry.id);
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => Preview(bytes: bytes, name: entry.name),
          ),
        );
      }
    } catch (e) {
      failure('Could not open this PDF. Please try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> remove(SavedPdf entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete generated PDF?'),
        content: Text(
          'Delete ${entry.name} from this app? This cannot be undone. Copies saved to Downloads or shared elsewhere are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await PdfLibrary.delete(entry.id);
      await reload();
      failure('PDF deleted');
    } catch (e) {
      failure('Could not delete this PDF. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = entries
        ?.where(
          (e) => e.name
              .toLowerCase()
              .replaceAll('_', ' ')
              .contains(query.toLowerCase().replaceAll('_', ' ').trim()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Generated PDFs',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stored on this device. Reopen, save or share any time. Uninstalling the app removes this library.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 14),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search patient or filename',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(error!),
                        TextButton(
                          onPressed: reload,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  )
                : filtered == null
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.folder_open_outlined,
                          size: 54,
                          color: teal,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          query.isEmpty
                              ? 'No generated PDFs yet'
                              : 'No matching PDFs',
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        if (query.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'Generate an estimate to keep a copy here.',
                            ),
                          ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: reload,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final e = filtered[index];
                        final d = e.createdAt;
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            contentPadding: const EdgeInsets.fromLTRB(
                              14,
                              8,
                              6,
                              8,
                            ),
                            leading: const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: teal,
                              size: 30,
                            ),
                            title: Text(
                              e.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${d.day}/${d.month}/${d.year}  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}  ·  ${(e.size / 1024).ceil()} KB',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onTap: busy ? null : () => open(e),
                            trailing: IconButton(
                              tooltip: 'Delete PDF',
                              onPressed: busy ? null : () => remove(e),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 22,
                                color: Color(0xffaa4250),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
