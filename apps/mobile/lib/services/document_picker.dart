import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PickedDocument {
  const PickedDocument({required this.name, required this.bytes, this.contentType});

  final String name;
  final Uint8List bytes;
  final String? contentType;
}

/// Abstraction over the platform file picker so screens can be tested.
abstract class DocumentPicker {
  Future<PickedDocument?> pick();
}

class FilePickerDocumentPicker implements DocumentPicker {
  const FilePickerDocumentPicker();

  static const allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  static String? contentTypeFor(String fileName) {
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
    return switch (ext) {
      'pdf' => 'application/pdf',
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      _ => null,
    };
  }

  @override
  Future<PickedDocument?> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) return null;
    return PickedDocument(
      name: file.name,
      bytes: bytes,
      contentType: contentTypeFor(file.name),
    );
  }
}

final documentPickerProvider = Provider<DocumentPicker>((ref) => const FilePickerDocumentPicker());
