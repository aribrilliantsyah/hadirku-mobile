import 'package:flutter/services.dart';

import 'sound_effects.dart';

void playAttendanceSoundImpl(AttendanceSoundKind kind) {
  try {
    SystemSound.play(SystemSoundType.click);
  } catch (_) {
    // No-op on platforms/tests without system sound channel.
  }
}
