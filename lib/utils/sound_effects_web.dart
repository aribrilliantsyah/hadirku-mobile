import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'sound_effects.dart';

web.AudioContext? _sharedAudioContext;

web.AudioContext? _getOrCreateAudioContext() {
  try {
    if (_sharedAudioContext != null &&
        _sharedAudioContext!.state != 'closed') {
      return _sharedAudioContext;
    }
    if (web.window.hasProperty('AudioContext'.toJS).toDart) {
      _sharedAudioContext = web.AudioContext();
      return _sharedAudioContext;
    }
    if (web.window.hasProperty('webkitAudioContext'.toJS).toDart) {
      final ctor =
          web.window.getProperty('webkitAudioContext'.toJS) as JSFunction;
      _sharedAudioContext = ctor.callAsConstructor<web.AudioContext>();
      return _sharedAudioContext;
    }
  } catch (_) {
    // Ignore if audio is unsupported or blocked.
  }
  return null;
}

void _scheduleTone({
  required web.AudioContext ctx,
  required double frequency,
  required double startOffsetSeconds,
  required double durationSeconds,
  required double peakGain,
  String waveType = 'sine',
}) {
  // Add 20ms lead-in so mobile Safari never clips the start of note 1 while
  // resuming a suspended AudioContext.
  final now = ctx.currentTime + 0.02 + startOffsetSeconds;
  final osc = ctx.createOscillator();
  final gain = ctx.createGain();

  osc.type = waveType;
  osc.frequency.setValueAtTime(frequency, now);

  // Smooth attack & exponential release to avoid any audible click.
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.linearRampToValueAtTime(peakGain, now + 0.015);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + durationSeconds);

  osc.connect(gain);
  gain.connect(ctx.destination);

  osc.start(now);
  osc.stop(now + durationSeconds + 0.02);
}

void playAttendanceSoundImpl(AttendanceSoundKind kind) {
  final ctx = _getOrCreateAudioContext();
  if (ctx == null) return;

  try {
    if (ctx.state == 'suspended') {
      ctx.resume();
    }

    switch (kind) {
      case AttendanceSoundKind.checkIn:
        // Crisp, uplifting two-step chime (D5 -> A5 + gentle D6 shimmer)
        _scheduleTone(
          ctx: ctx,
          frequency: 587.33,
          startOffsetSeconds: 0.00,
          durationSeconds: 0.18,
          peakGain: 0.14,
          waveType: 'sine',
        );
        _scheduleTone(
          ctx: ctx,
          frequency: 880.00,
          startOffsetSeconds: 0.09,
          durationSeconds: 0.30,
          peakGain: 0.16,
          waveType: 'sine',
        );
        _scheduleTone(
          ctx: ctx,
          frequency: 1174.66,
          startOffsetSeconds: 0.16,
          durationSeconds: 0.34,
          peakGain: 0.07,
          waveType: 'triangle',
        );

      case AttendanceSoundKind.checkOut:
        // Warm, relaxing completion chime (C5 -> E5 -> G5 -> C6 soft bell)
        _scheduleTone(
          ctx: ctx,
          frequency: 523.25,
          startOffsetSeconds: 0.00,
          durationSeconds: 0.18,
          peakGain: 0.12,
          waveType: 'sine',
        );
        _scheduleTone(
          ctx: ctx,
          frequency: 659.25,
          startOffsetSeconds: 0.09,
          durationSeconds: 0.20,
          peakGain: 0.13,
          waveType: 'sine',
        );
        _scheduleTone(
          ctx: ctx,
          frequency: 783.99,
          startOffsetSeconds: 0.18,
          durationSeconds: 0.24,
          peakGain: 0.14,
          waveType: 'sine',
        );
        _scheduleTone(
          ctx: ctx,
          frequency: 1046.50,
          startOffsetSeconds: 0.28,
          durationSeconds: 0.45,
          peakGain: 0.11,
          waveType: 'triangle',
        );
    }
  } catch (_) {
    // Never break attendance flow if browser audio fails.
  }
}
