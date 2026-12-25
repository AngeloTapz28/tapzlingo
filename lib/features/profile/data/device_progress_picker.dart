import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/progress_file.dart';

/// Uses the file windows of the operating system. Browsers download the file.
class DeviceProgressPicker implements ProgressPicker {
  const DeviceProgressPicker();

  /// Five years of heavy daily use make a file of about four megabytes.
  static const _maxBytes = 50 * 1024 * 1024;

  /// Phones do not always know what a .json file is, and would grey it out.
  static bool get _canFilter =>
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.android || TargetPlatform.iOS => false,
        _ => true,
      };

  static const _extensions = ['json'];

  /// Windows starts in the folder the app was started from, where saving may
  /// not be allowed. The others start in a place that makes sense.
  static Future<String?> _folder() async =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows
      ? (await getApplicationDocumentsDirectory()).path
      : null;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    final place = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: 'application/json',
      dialogTitle: 'Save your progress',
      initialDirectory: await _folder(),
      windowsOptions: const WindowsOptions(saveExtensions: _extensions),
      darwinOptions: const DarwinOptions(saveExtensions: _extensions),
      linuxOptions: const LinuxOptions(saveExtensions: _extensions),
    );
    // A browser downloads the file, and never says where to.
    return kIsWeb || place != null;
  }

  @override
  Future<Uint8List?> open() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Open your progress',
      initialDirectory: await _folder(),
      type: _canFilter ? FileType.custom : FileType.any,
      allowedExtensions: _canFilter ? _extensions : null,
    );
    if (file == null) return null;
    if ((await file.length() ?? 0) > _maxBytes) {
      throw const UnreadableProgressException();
    }
    return file.readAsBytes();
  }
}

final progressPickerProvider = Provider<ProgressPicker>(
  (ref) => const DeviceProgressPicker(),
);
