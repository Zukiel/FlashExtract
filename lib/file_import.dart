import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class ImportedFile {
  final String name;
  final Future<Uint8List> Function() readBytes;

  const ImportedFile({required this.name, required this.readBytes});
}

const List<String> _allowedExtensions = ['pdf', 'txt', 'md', 'docx'];

Future<ImportedFile?> pickImportFile() async {
  final PlatformFile? file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: _allowedExtensions,
  );
  if (file == null) return null;
  return ImportedFile(name: file.name, readBytes: file.readAsBytes);
}
