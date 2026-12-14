import 'dart:ffi';

/// Time since the last keyboard or mouse input in this Windows session,
/// read with `GetLastInputInfo`; it keeps counting while the screen is
/// locked. Uses `dart:ffi` only, without extra packages.
final class WindowsIdle {
  WindowsIdle._(this._info, this._getLastInputInfo, this._getTickCount);

  /// `null` if the system calls cannot be loaded.
  static WindowsIdle? open() {
    try {
      final user32 = DynamicLibrary.open('user32.dll');
      final kernel32 = DynamicLibrary.open('kernel32.dll');
      // LASTINPUTINFO { UINT cbSize; DWORD dwTime; }: two 32-bit values.
      // Allocated once with LocalAlloc (LPTR: zeroed) and kept for the
      // app's lifetime.
      final localAlloc = kernel32
          .lookupFunction<
            Pointer<Uint32> Function(Uint32, IntPtr),
            Pointer<Uint32> Function(int, int)
          >('LocalAlloc');
      final info = localAlloc(0x40, 8);
      if (info == nullptr) return null;
      info[0] = 8;
      return WindowsIdle._(
        info,
        user32.lookupFunction<
          Int32 Function(Pointer<Uint32>),
          int Function(Pointer<Uint32>)
        >('GetLastInputInfo'),
        kernel32.lookupFunction<Uint32 Function(), int Function()>(
          'GetTickCount',
        ),
      );
    } on Object {
      return null;
    }
  }

  final Pointer<Uint32> _info;
  final int Function(Pointer<Uint32>) _getLastInputInfo;
  final int Function() _getTickCount;

  /// The time without input, or `null` if Windows did not say.
  Duration? read() {
    if (_getLastInputInfo(_info) == 0) return null;
    // Both are milliseconds since boot that wrap every 49.7 days.
    final ms = (_getTickCount() - _info[1]) & 0xFFFFFFFF;
    return Duration(milliseconds: ms);
  }
}
