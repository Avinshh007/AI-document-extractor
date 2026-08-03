import 'dart:convert';
import 'package:file_picker/file_picker.dart';

class PickedDocument {
  final String base64Data;
  final String mimeType;
  final String fileName;

  PickedDocument({
    required this.base64Data,
    required this.mimeType,
    required this.fileName,
  });
}

class FilePickerService {
  Future<PickedDocument?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          final ext = file.extension?.toLowerCase() ?? 'png';
          String mimeType = 'image/png';
          if (ext == 'jpg' || ext == 'jpeg') {
            mimeType = 'image/jpeg';
          } else if (ext == 'webp') {
            mimeType = 'image/webp';
          } else if (ext == 'pdf') {
            mimeType = 'application/pdf';
          }

          final rawBase64 = base64Encode(file.bytes!);
          final formattedBase64 = 'data:$mimeType;base64,$rawBase64';

          return PickedDocument(
            base64Data: formattedBase64,
            mimeType: mimeType,
            fileName: file.name,
          );
        }
      }
    } catch (e) {
      // Handle file picker failure
    }
    return null;
  }
}
