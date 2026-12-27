import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Persists the user's custom background photo inside the app documents
/// directory (so it survives restarts — no fragile content-URI references).
///
/// [pick] copies the picture; the caller keeps the path, or gives the file up
/// with [discard]. The system photo picker is used — no storage
/// permission is required (Android Photo Picker / iOS PHPicker).
class CustomBackgroundService {
  static const String _prefix = 'kira_custom_bg_';

  /// Every picture gets its own name, otherwise the image cache would go on
  /// showing the previous one.
  Future<String?> pick() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 92,
      maxWidth: 2800,
      maxHeight: 2800,
    );
    if (xfile == null) return null; // user cancelled the picker

    final bytes = await xfile.readAsBytes();
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$_prefix${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  /// Deletes a picture: a cancelled one or a replaced background.
  Future<void> discard(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
