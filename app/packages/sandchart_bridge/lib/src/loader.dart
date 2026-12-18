import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

import 'package:sandchart_bridge/src/rust/frb_generated.dart';

/// Loads the Rust core and initialises the bindings. Call once, before any
/// other bridge call (`EngineHandle.open` does).
///
/// On Android the default loader opens `libsandchart_ffi.so`. On iOS the
/// static library is force-loaded into this plugin's CocoaPods framework
/// (`sandchart_bridge.framework`) by the podspec, so flutter_rust_bridge's
/// default guess (`sandchart_ffi.framework`) does not exist there. If the pod is
/// linked statically instead, the symbols are in the app process itself.
Future<void> initSandchartBridge() async {
  if (Platform.isIOS || Platform.isMacOS) {
    await RustLib.init(externalLibrary: _appleLibrary());
  } else {
    await RustLib.init();
  }
}

ExternalLibrary _appleLibrary() {
  const candidates = [
    'sandchart_bridge.framework/sandchart_bridge',
    'sandchart_ffi.framework/sandchart_ffi',
  ];
  for (final path in candidates) {
    try {
      final lib = ExternalLibrary.open(path);
      // Check that this image really carries the Rust symbols.
      if (lib.ffiDynamicLibrary.providesSymbol('frb_get_rust_content_hash')) {
        return lib;
      }
    } on Object {
      // try the next candidate
    }
  }
  return ExternalLibrary.process(iKnowHowToUseIt: true);
}
