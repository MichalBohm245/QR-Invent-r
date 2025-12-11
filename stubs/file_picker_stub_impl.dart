

import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;

class PlatformFile {
  final String? name;
  final String? path;
  final Uint8List? bytes;
  final int? size;

  PlatformFile({this.name, this.path, this.bytes, this.size});
}

class FilePickerResult {
  final List<PlatformFile> files;
  FilePickerResult(this.files);
}

enum FileType {
  any,
  custom,
  image,
  video,
  media,
  audio,
}

class _FilePickerPlatformImpl {

  Future<FilePickerResult?> pickFiles({
    bool allowMultiple = false,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool withData = false,
  }) async {
    final acceptsCsv = (allowedExtensions != null &&
            allowedExtensions.any((e) => e.toLowerCase() == 'csv' || e.toLowerCase() == 'txt')) ||
        type == FileType.any ||
        type == FileType.custom;

    if (!acceptsCsv) return null;

    final keys = ['assets/sample_import.csv', 'sample_import.csv'];

    String? csvString;
    for (final k in keys) {
      try {
        csvString = await rootBundle.loadString(k);
        if (csvString.isNotEmpty) break;
      } catch (_) {
      }
    }

    if (csvString == null) return null;

    final bytes = Uint8List.fromList(csvString.codeUnits);
    final file = PlatformFile(name: 'sample_import.csv', path: null, bytes: withData ? bytes : null, size: bytes.length);

    if (allowMultiple) return FilePickerResult([file, file]);
    return FilePickerResult([file]);
  }

  Future<FilePickerResult?> pickFilesWithData({bool allowMultiple = false}) =>
      pickFiles(allowMultiple: allowMultiple, withData: true);
}

class FilePicker {
  static final _FilePickerPlatformImpl platform = _FilePickerPlatformImpl();

  static Future<FilePickerResult?> pickFiles({
    bool allowMultiple = false,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool withData = false,
  }) =>
      platform.pickFiles(allowMultiple: allowMultiple, type: type, allowedExtensions: allowedExtensions, withData: withData);
}