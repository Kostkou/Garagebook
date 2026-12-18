import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

class ServiceDocumentRepository {
  static const int maxFileSize = 20 * 1024 * 1024;

  static Reference _folder(String vehicleId, String serviceId) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated');
    }

    return FirebaseStorage.instance.ref(
      'users/${user.uid}/vehicles/$vehicleId/services/$serviceId/documents',
    );
  }

  static Future<String?> uploadDocument(
    String vehicleId,
    String serviceId,
  ) async {
    final folder = _folder(vehicleId, serviceId);

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result.isEmpty) return null;

    final file = result.single;

    final size = await file.length();
    if (size != null && size > maxFileSize) {
      throw Exception('Maximum file size is 20 MB');
    }

    final bytes = await file.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception('Unable to read file');
    }

    if (bytes.length > maxFileSize) {
      throw Exception("Maximum file size is 20 MB");
    }
    final extension = file.extension?.toLowerCase();

    final String contentType;

    switch (extension) {
      case 'pdf':
        contentType = 'application/pdf';
        break;
      case 'jpg':
      case 'jpeg':
        contentType = 'image/jpeg';
        break;
      case 'png':
        contentType = 'image/png';
        break;
      default:
        throw Exception('Unsupported file type');
    }

    final safeName = file.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

    final fileName = '${DateTime.now().microsecondsSinceEpoch}_$safeName';

    final reference = folder.child(fileName);

    await reference.putData(
      bytes,
      SettableMetadata(
        contentType: contentType,
        customMetadata: {'originalName': file.name},
      ),
    );

    return reference.fullPath;
  }

  static Future<List<Reference>> getDocuments(
    String vehicleId,
    String serviceId,
  ) async {
    final result = await _folder(vehicleId, serviceId).listAll();

    return result.items;
  }

  static Future<void> deleteDocument(Reference reference) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || !reference.fullPath.startsWith('users/${user.uid}/')) {
      throw StateError('Access denied');
    }

    await reference.delete();
  }
}
