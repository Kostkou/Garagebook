import 'document_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../repository/service_document_repository.dart';

class ServiceDocumentsScreen extends StatefulWidget {
  final String vehicleId;
  final String serviceId;
  final String serviceTitle;

  const ServiceDocumentsScreen({
    super.key,
    required this.vehicleId,
    required this.serviceId,
    required this.serviceTitle,
  });

  @override
  State<ServiceDocumentsScreen> createState() => _ServiceDocumentsScreenState();
}

class _ServiceDocumentsScreenState extends State<ServiceDocumentsScreen> {
  List<Reference> documents = [];
  bool loading = true;
  bool uploading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadDocuments();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> loadDocuments() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ServiceDocumentRepository.getDocuments(
        widget.vehicleId,
        widget.serviceId,
      );

      if (!mounted) return;

      setState(() {
        documents = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> uploadDocument() async {
    if (uploading) return;

    setState(() => uploading = true);

    try {
      final result = await ServiceDocumentRepository.uploadDocument(
        widget.vehicleId,
        widget.serviceId,
      );

      if (!mounted) return;

      if (result != null) {
        showMessage('Document uploaded successfully');
        await loadDocuments();
      }
    } catch (e) {
      showMessage('Upload failed: $e');
    } finally {
      if (mounted) {
        setState(() => uploading = false);
      }
    }
  }

  Future<void> deleteDocument(Reference document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: const Text(
          'Are you sure you want to permanently delete this document?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ServiceDocumentRepository.deleteDocument(document);
      showMessage('Document deleted');
      await loadDocuments();
    } catch (e) {
      showMessage('Delete failed: $e');
    }
  }

  String documentName(Reference document) {
    return document.name.replaceFirst(RegExp(r'^\d+_'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        title: const Text('Invoices & Documents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loading || uploading ? null : loadDocuments,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'serviceDocumentsUpload',
        onPressed: uploading || loading ? null : uploadDocument,
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        icon: uploading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.black,
                ),
              )
            : const Icon(Icons.attach_file),
        label: Text(uploading ? 'Uploading...' : 'Attach Document'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          const Icon(Icons.folder_copy_outlined, size: 64, color: Colors.amber),
          const SizedBox(height: 16),
          Text(
            widget.serviceTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            '${documents.length} attached documents',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),
          if (loading)
            const Center(child: CircularProgressIndicator(color: Colors.amber))
          else if (error != null)
            Column(
              children: [
                Text(error!),
                TextButton(
                  onPressed: loadDocuments,
                  child: const Text('Try Again'),
                ),
              ],
            )
          else if (documents.isEmpty)
            const Center(
              child: Text(
                'No invoices or documents attached yet.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...documents.map(
              (document) => Card(
                color: const Color(0xFF202020),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(
                    document.name.toLowerCase().endsWith('.pdf')
                        ? Icons.picture_as_pdf
                        : Icons.image_outlined,
                    color: Colors.amber,
                    size: 32,
                  ),
                  title: Text(documentName(document)),
                  subtitle: const Text('Tap to open document'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DocumentViewerScreen(document: document),
                      ),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: uploading
                        ? null
                        : () => deleteDocument(document),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
