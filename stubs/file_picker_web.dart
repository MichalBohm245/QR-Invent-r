import 'dart:async';
import 'dart:typed_data';
import 'dart:html' as html;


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
    final input = html.FileUploadInputElement();
    if (allowedExtensions != null && allowedExtensions.isNotEmpty) {
      input.accept = allowedExtensions.map((e) => '.${e.trim()}').join(',');
    } else {
      input.accept = '.csv,.txt';
    }
    input.multiple = allowMultiple;

    html.document.body!.append(input);

    final completer = Completer<FilePickerResult?>();

    input.onChange.listen((event) async {
      final files = input.files;
      if (files == null || files.isEmpty) {
        completer.complete(null);
        input.remove();
        return;
      }

      final results = <PlatformFile>[];
      for (final f in files) {
        try {
          final reader = html.FileReader();
          reader.readAsArrayBuffer(f);
          await reader.onLoad.first;
          final buffer = reader.result;
          if (buffer is ByteBuffer) {
            final bytes = Uint8List.view(buffer);
            results.add(PlatformFile(
              name: f.name,
              path: null,
              bytes: withData ? bytes : null,
              size: bytes.length,
            ));
          } else if (buffer is List<int>) {
            final bytes = Uint8List.fromList(buffer);
            results.add(PlatformFile(
              name: f.name,
              path: null,
              bytes: withData ? bytes : null,
              size: bytes.length,
            ));
          } else {
            results.add(PlatformFile(name: f.name, path: null, bytes: null, size: 0));
          }
        } catch (_) {
          results.add(PlatformFile(name: f.name, path: null, bytes: null, size: 0));
        }
        if (!allowMultiple) break;
      }

      completer.complete(FilePickerResult(results));
      input.remove();
    });


    input.click();

    return completer.future;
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
      platform.pickFiles(
        allowMultiple: allowMultiple,
        type: type,
        allowedExtensions: allowedExtensions,
        withData: withData,
      );
}