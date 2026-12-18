import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

class DocumentViewerScreen extends StatefulWidget {
  final Reference document;

  const DocumentViewerScreen({super.key, required this.document});

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  late Future<Uint8List?> documentData;

  bool busy = false;

  @override
  void initState() {
    super.initState();
    documentData = widget.document.getData(20 * 1024 * 1024);
  }

  String get documentName =>
      widget.document.name.replaceFirst(RegExp(r'^\d+_'), '');

  bool get isPdf => documentName.toLowerCase().endsWith('.pdf');

  String get mimeType {
    final name = documentName.toLowerCase();

    if (name.endsWith('.pdf')) {
      return 'application/pdf';
    }

    if (name.endsWith('.png')) {
      return 'image/png';
    }

    return 'image/jpeg';
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> shareDocument(
    Uint8List bytes,
    BuildContext buttonContext,
  ) async {
    if (busy) return;

    final box = buttonContext.findRenderObject();
    final origin = box is RenderBox
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    setState(() => busy = true);

    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, mimeType: mimeType, name: documentName),
          ],
          fileNameOverrides: [documentName],
          subject: documentName,
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      showMessage('Unable to share document: $e');
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> downloadDocument(Uint8List bytes) async {
    if (busy) return;

    setState(() => busy = true);

    try {
      final result = await FilePicker.saveFile(
        dialogTitle: 'Save Document',
        fileName: documentName,
        bytes: bytes,
        mimeType: mimeType,
      );

      if (result != null) {
        showMessage('Document saved successfully');
      }
    } catch (e) {
      showMessage('Unable to save document: $e');
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: documentData,
      builder: (context, snapshot) {
        final bytes = snapshot.data;

        final ready =
            snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError &&
            bytes != null;

        return Scaffold(
          backgroundColor: const Color(0xFF111111),
          appBar: AppBar(
            title: Text(documentName, style: const TextStyle(fontSize: 16)),
            actions: [
              Builder(
                builder: (buttonContext) {
                  return IconButton(
                    tooltip: 'Share Document',
                    icon: const Icon(Icons.share, color: Colors.amber),
                    onPressed: ready && !busy
                        ? () => shareDocument(bytes, buttonContext)
                        : null,
                  );
                },
              ),
              IconButton(
                tooltip: 'Download Document',
                icon: const Icon(Icons.download, color: Colors.amber),
                onPressed: ready && !busy
                    ? () => downloadDocument(bytes)
                    : null,
              ),
            ],
          ),
          body: !ready
              ? buildLoadingState(snapshot)
              : isPdf
              ? PdfViewer.data(bytes, sourceName: widget.document.fullPath)
              : Center(
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 5,
                    child: Image.memory(bytes),
                  ),
                ),
        );
      },
    );
  }

  Widget buildLoadingState(AsyncSnapshot<Uint8List?> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.amber, size: 60),
          const SizedBox(height: 16),
          const Text('Unable to open document'),
          TextButton(
            onPressed: () {
              setState(() {
                documentData = widget.document.getData(20 * 1024 * 1024);
              });
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
