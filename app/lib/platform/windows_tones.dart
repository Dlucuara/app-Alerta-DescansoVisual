import 'dart:ffi';
import 'dart:math' as math;
import 'dart:typed_data';

import '../core/core.dart';

/// The sounds of the guided blinking on Windows, played with `PlaySoundW`
/// (winmm) from memory. Uses `dart:ffi` only, without extra packages.
final class WindowsTones {
  WindowsTones._(this._play, this._sounds);

  /// Low to close, lower to squeeze, high to open.
  static const pitches = {
    BlinkStep.close: 262.0,
    BlinkStep.squeeze: 196.0,
    BlinkStep.open: 440.0,
  };

  /// `null` if the system calls cannot be loaded.
  static WindowsTones? open() {
    try {
      final localAlloc = DynamicLibrary.open('kernel32.dll')
          .lookupFunction<
            Pointer<Uint8> Function(Uint32, IntPtr),
            Pointer<Uint8> Function(int, int)
          >('LocalAlloc');
      final play = DynamicLibrary.open('winmm.dll')
          .lookupFunction<
            Int32 Function(Pointer<Uint8>, Pointer<Void>, Uint32),
            int Function(Pointer<Uint8>, Pointer<Void>, int)
          >('PlaySoundW');
      final sounds = <BlinkStep, Pointer<Uint8>>{};
      for (final MapEntry(:key, :value) in pitches.entries) {
        final wav = toneWav(value);
        // Kept for the app's lifetime: Windows reads it while it plays.
        final memory = localAlloc(0x40, wav.length);
        if (memory == nullptr) return null;
        memory.asTypedList(wav.length).setAll(0, wav);
        sounds[key] = memory;
      }
      return WindowsTones._(play, sounds);
    } on Object {
      return null;
    }
  }

  final int Function(Pointer<Uint8>, Pointer<Void>, int) _play;
  final Map<BlinkStep, Pointer<Uint8>> _sounds;

  /// Plays the sound of [step] without waiting for it. Returns whether
  /// Windows took it.
  bool play(BlinkStep step) {
    final sound = _sounds[step];
    if (sound == null) return false;
    // SND_ASYNC | SND_NODEFAULT | SND_MEMORY.
    return _play(sound, nullptr, 0x1 | 0x2 | 0x4) != 0;
  }
}

/// A soft tone of [hertz] that fades out in 0.7 s, as a WAV file (mono,
/// 16 bits, 22,050 Hz).
Uint8List toneWav(double hertz, {double volume = 0.35}) {
  const rate = 22050;
  final samples = (rate * 0.7).round();
  final data = ByteData(44 + samples * 2);
  void ascii(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + samples * 2, Endian.little);
  ascii(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little); // PCM
  data.setUint16(22, 1, Endian.little); // channels
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, samples * 2, Endian.little);
  for (var i = 0; i < samples; i++) {
    final t = i / rate;
    // A short rise and a fade, so it does not click.
    final envelope =
        math.min(1.0, t / 0.03) * math.exp(-5 * t) * (1 - i / samples);
    final v = math.sin(2 * math.pi * hertz * t) * envelope * volume;
    data.setInt16(44 + i * 2, (v * 32767).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}
