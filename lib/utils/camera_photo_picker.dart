import 'dart:typed_data';

import 'camera_photo_picker_stub.dart'
    if (dart.library.js_interop) 'camera_photo_picker_web.dart' as impl;

class PickedPhoto {
  const PickedPhoto({
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;
}

/// Picks an image using the device camera (on mobile web via HTML5
/// `<input type="file" accept="image/*" capture="user">`, which works even over
/// plain HTTP on LAN) or gallery.
Future<PickedPhoto?> pickProfilePhoto({required bool fromCamera}) {
  return impl.pickProfilePhotoImpl(fromCamera: fromCamera);
}
