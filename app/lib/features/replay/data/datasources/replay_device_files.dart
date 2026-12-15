import 'dart:io';
import 'dart:ui' show Rect;

import 'package:file_selector/file_selector.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// `.replay` files on the device: picked from the system file picker, and
/// handed to the share sheet (save to Files, send to a desktop, a chat).
abstract interface class ReplayDeviceFiles {
  /// The picked file's bytes, or `null` when the user cancelled. Throws
  /// [FileSystemException] for a file above [maxBytes].
  Future<List<int>?> pick({required int maxBytes});

  /// Shares [bytes] as a file named [name]; true when the user completed
  /// the share. [origin] anchors the sheet on tablets: left, top, width,
  /// height in logical pixels.
  Future<bool> share(
    String name,
    List<int> bytes, {
    (double, double, double, double)? origin,
  });
}

@LazySingleton(as: ReplayDeviceFiles)
class ReplayDeviceFilesImpl implements ReplayDeviceFiles {
  @override
  Future<List<int>?> pick({required int maxBytes}) async {
    // No type groups: any file, since `.replay` has no MIME type or UTI
    // the platform pickers know.
    final file = await openFile();
    if (file == null) return null;
    final length = await file.length();
    if (length > maxBytes) {
      throw FileSystemException(
        'the replay file is $length bytes, above the $maxBytes byte limit',
        file.name,
      );
    }
    return await file.readAsBytes();
  }

  @override
  Future<bool> share(
    String name,
    List<int> bytes, {
    (double, double, double, double)? origin,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json', name: name)],
        fileNameOverrides: [name],
        sharePositionOrigin: switch (origin) {
          (final l, final t, final w, final h) => Rect.fromLTWH(l, t, w, h),
          null => null,
        },
      ),
    );
    return result.status == ShareResultStatus.success;
  }
}
