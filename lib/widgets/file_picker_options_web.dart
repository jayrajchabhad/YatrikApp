// ignore_for_file: deprecated_member_use

import 'package:file_picker/file_picker.dart';
import 'package:file_picker_web/file_picker_web.dart' show FilePickerWebOptions;

// Avoid pre-reading the entire image before the picker returns.
WebOptions get filePickerWebOptions => const FilePickerWebOptions(
  withData: false,
  cancelUploadOnWindowBlur: false,
);

String? localPreviewUri(PlatformFile file) => file.xFile.path;
