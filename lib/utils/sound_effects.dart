import 'sound_effects_stub.dart'
    if (dart.library.js_interop) 'sound_effects_web.dart' as impl;

enum AttendanceSoundKind {
  checkIn,
  checkOut,
}

/// Plays a subtle, pleasant notification chime for attendance confirmation.
/// Safe to call synchronously inside a button tap handler (required on iOS/Android web).
void playAttendanceSound(AttendanceSoundKind kind) {
  impl.playAttendanceSoundImpl(kind);
}
