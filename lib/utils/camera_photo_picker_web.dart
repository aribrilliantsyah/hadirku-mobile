import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'camera_photo_picker.dart';

Future<PickedPhoto?> pickProfilePhotoImpl({required bool fromCamera}) {
  final completer = Completer<PickedPhoto?>();
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = 'image/*';

  if (fromCamera) {
    // 'user' opens the front camera for profile photos on Android & iOS web,
    // and works over plain HTTP (unlike getUserMedia which requires HTTPS).
    input.setAttribute('capture', 'user');
  }

  input.style
    ..position = 'fixed'
    ..left = '-9999px'
    ..top = '-9999px'
    ..opacity = '0';

  web.document.body?.appendChild(input);

  void cleanup() {
    input.remove();
  }

  void completeSafely(PickedPhoto? value) {
    if (!completer.isCompleted) {
      completer.complete(value);
    }
    cleanup();
  }

  late final JSFunction onChange;
  late final JSFunction onCancel;
  late final JSFunction onWindowFocus;

  onChange = ((web.Event _) async {
    web.window.removeEventListener('focus', onWindowFocus);
    try {
      final file = input.files?.item(0);
      if (file == null) {
        completeSafely(null);
        return;
      }
      final jsBuffer = await file.arrayBuffer().toDart;
      final bytes = jsBuffer.toDart.asUint8List();
      final name = file.name.isNotEmpty
          ? file.name
          : (fromCamera ? 'foto-kamera.jpg' : 'foto-galeri.jpg');
      completeSafely(PickedPhoto(name: name, bytes: bytes));
    } catch (_) {
      completeSafely(null);
    }
  }).toJS;

  onCancel = ((web.Event _) {
    web.window.removeEventListener('focus', onWindowFocus);
    completeSafely(null);
  }).toJS;

  // Fallback for browsers (e.g. older iOS Safari) that do not fire 'cancel'
  // when the user dismisses the camera/file dialog.
  onWindowFocus = ((web.Event _) {
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      if (!completer.isCompleted && (input.files?.length ?? 0) == 0) {
        web.window.removeEventListener('focus', onWindowFocus);
        completeSafely(null);
      }
    });
  }).toJS;

  input.addEventListener('change', onChange);
  input.addEventListener('cancel', onCancel);
  web.window.addEventListener('focus', onWindowFocus);

  // Trigger synchronously inside the user tap gesture so mobile browsers allow it.
  input.click();

  return completer.future;
}
