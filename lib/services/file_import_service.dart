import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class ImportedFile {
  final String name;
  final Future<Uint8List> Function() readBytes;

  const ImportedFile({required this.name, required this.readBytes});
}

const List<String> _allowedExtensions = ['pdf'];

Future<List<ImportedFile>> pickImportFiles() async {
  final files = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: _allowedExtensions,
  );
  return files
      .map((file) => ImportedFile(name: file.name, readBytes: file.readAsBytes))
      .toList();
}
