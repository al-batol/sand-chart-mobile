import 'package:file_selector/file_selector.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';

/// Opens the system file picker for a `.wasm` file.
@LazySingleton(as: IndicatorFilePicker)
class FileSelectorIndicatorPicker implements IndicatorFilePicker {
  FileSelectorIndicatorPicker() : _open = openFile;

  /// For tests: a fake `openFile`.
  FileSelectorIndicatorPicker.withOpen(this._open);

  final Future<XFile?> Function({
    List<XTypeGroup> acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  })
  _open;

  /// Android filters by MIME type, iOS by type identifier, desktop by
  /// extension. Many file managers report `.wasm` as octet-stream, so that is
  /// accepted too and the engine checks the content.
  static const XTypeGroup wasm = XTypeGroup(
    label: 'WebAssembly',
    extensions: ['wasm'],
    mimeTypes: ['application/wasm', 'application/octet-stream'],
    uniformTypeIdentifiers: ['org.webassembly.wasm', 'public.data'],
  );

  @override
  Future<Either<Failure, PickedFile?>> pickWasm() async {
    try {
      final file = await _open(acceptedTypeGroups: const [wasm]);
      if (file == null) return const Right(null);
      return Right(
        PickedFile(name: file.name, bytes: await file.readAsBytes()),
      );
    } on Object catch (e) {
      return Left(UnexpectedFailure('cannot read the file: $e'));
    }
  }
}
