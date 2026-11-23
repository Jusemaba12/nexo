import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:nexo/features/sources/domain/repositories/statement_repository.dart';

/// Elige un PDF con el selector de archivos del sistema (Archivos en iOS).
class FileStatementPicker implements StatementFilePicker {
  const FileStatementPicker();

  @override
  Future<Uint8List?> pickPdf() async {
    final PlatformFile? file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: <String>['pdf'],
    );
    return file?.readAsBytes();
  }
}
