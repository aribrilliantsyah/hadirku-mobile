import 'package:file_picker/file_picker.dart';

import 'camera_photo_picker.dart';

Future<PickedPhoto?> pickProfilePhotoImpl({required bool fromCamera}) async {
  final picked = await FilePicker.pickFile(
    dialogTitle: fromCamera ? 'Ambil foto profil' : 'Pilih foto profil',
    type: FileType.image,
  );
  if (picked == null) return null;
  final bytes = await picked.readAsBytes();
  return PickedPhoto(name: picked.name, bytes: bytes);
}
