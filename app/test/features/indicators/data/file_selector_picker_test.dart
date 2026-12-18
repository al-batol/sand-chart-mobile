import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/indicators/data/datasources/file_selector_picker.dart';

void main() {
  test('a cancelled pick is null', () async {
    final picker = FileSelectorIndicatorPicker.withOpen(
      ({
        acceptedTypeGroups = const [],
        initialDirectory,
        confirmButtonText,
      }) async => null,
    );
    expect((await picker.pickWasm()).getRight().toNullable(), isNull);
  });

  test('a picked file is read, filtered to wasm', () async {
    List<XTypeGroup>? groups;
    final picker = FileSelectorIndicatorPicker.withOpen(({
      acceptedTypeGroups = const [],
      initialDirectory,
      confirmButtonText,
    }) async {
      groups = acceptedTypeGroups;
      final dir = Directory.systemTemp.createTempSync('picker');
      addTearDown(() => dir.deleteSync(recursive: true));
      final f = File('${dir.path}/mtf.wasm')
        ..writeAsBytesSync(Uint8List.fromList([0, 97, 115, 109]));
      return XFile(f.path);
    });
    final file = (await picker.pickWasm()).getRight().toNullable()!;
    expect(file.name, 'mtf.wasm');
    expect(file.bytes, [0, 97, 115, 109]);
    expect(groups!.single.extensions, ['wasm']);
  });

  test('a picker error is a failure', () async {
    final picker = FileSelectorIndicatorPicker.withOpen(
      ({acceptedTypeGroups = const [], initialDirectory, confirmButtonText}) =>
          Future.error(StateError('denied')),
    );
    expect(
      (await picker.pickWasm()).getLeft().toNullable(),
      isA<UnexpectedFailure>(),
    );
  });
}
