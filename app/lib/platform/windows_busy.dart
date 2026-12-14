import 'dart:ffi';

typedef _QueryState = int Function(Pointer<Int32>);
typedef _OpenKey = int Function(
  int,
  Pointer<Uint16>,
  int,
  int,
  Pointer<IntPtr>,
);
typedef _EnumKey = int Function(
  int,
  int,
  Pointer<Uint16>,
  Pointer<Uint32>,
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Void>,
);
typedef _GetValue = int Function(
  int,
  Pointer<Uint16>,
  Pointer<Uint16>,
  int,
  Pointer<Void>,
  Pointer<Uint64>,
  Pointer<Uint32>,
);

/// Whether the user should not be interrupted on Windows:
/// - an app in full screen or presentation mode
///   (`SHQueryUserNotificationState`);
/// - an app using the microphone or the camera, as in a meeting. Windows
///   has no official call for this; it is read from where the system keeps
///   its "in use" privacy icon's data (`CapabilityAccessManager` in the
///   registry): an app in use has a start time and no stop time.
///
/// Uses `dart:ffi` only, without extra packages. Buffers are allocated once
/// and kept for the app's lifetime.
final class WindowsBusy {
  WindowsBusy._({
    required this._queryState,
    required this._openKey,
    required this._enumKey,
    required this._getValue,
    required this._closeKey,
    required this._uptimeMs,
    required Pointer<Uint8> Function(int bytes) alloc,
  }) : _state = alloc(4).cast(),
       _key = alloc(8).cast(),
       _name = alloc(_nameLength * 2).cast(),
       _length = alloc(4).cast(),
       _value = alloc(8).cast(),
       _start = _text(alloc, 'LastUsedTimeStart'),
       _stop = _text(alloc, 'LastUsedTimeStop'),
       _stores = [
         for (final device in ['microphone', 'webcam'])
           for (final apps in ['', r'\NonPackaged'])
             _text(alloc, '$_consentStore\\$device$apps'),
       ];

  /// `null` if the system calls cannot be loaded.
  static WindowsBusy? open() {
    try {
      final shell32 = DynamicLibrary.open('shell32.dll');
      final advapi32 = DynamicLibrary.open('advapi32.dll');
      final kernel32 = DynamicLibrary.open('kernel32.dll');
      final localAlloc = kernel32
          .lookupFunction<
            Pointer<Uint8> Function(Uint32, IntPtr),
            Pointer<Uint8> Function(int, int)
          >('LocalAlloc');
      return WindowsBusy._(
        queryState: shell32
            .lookupFunction<Int32 Function(Pointer<Int32>), _QueryState>(
              'SHQueryUserNotificationState',
            ),
        openKey: advapi32
            .lookupFunction<
              Int32 Function(
                IntPtr,
                Pointer<Uint16>,
                Uint32,
                Uint32,
                Pointer<IntPtr>,
              ),
              _OpenKey
            >('RegOpenKeyExW'),
        enumKey: advapi32
            .lookupFunction<
              Int32 Function(
                IntPtr,
                Uint32,
                Pointer<Uint16>,
                Pointer<Uint32>,
                Pointer<Void>,
                Pointer<Void>,
                Pointer<Void>,
                Pointer<Void>,
              ),
              _EnumKey
            >('RegEnumKeyExW'),
        getValue: advapi32
            .lookupFunction<
              Int32 Function(
                IntPtr,
                Pointer<Uint16>,
                Pointer<Uint16>,
                Uint32,
                Pointer<Void>,
                Pointer<Uint64>,
                Pointer<Uint32>,
              ),
              _GetValue
            >('RegGetValueW'),
        closeKey: advapi32
            .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
              'RegCloseKey',
            ),
        uptimeMs: kernel32.lookupFunction<Uint64 Function(), int Function()>(
          'GetTickCount64',
        ),
        alloc: (bytes) {
          final p = localAlloc(0x40, bytes); // LPTR: zeroed
          if (p == nullptr) throw StateError('LocalAlloc failed');
          return p;
        },
      );
    } on Object {
      return null;
    }
  }

  static const _consentStore =
      r'Software\Microsoft\Windows\CurrentVersion'
      r'\CapabilityAccessManager\ConsentStore';

  // HKEY_CURRENT_USER, sign-extended from 0x80000001 like the C macro.
  static const _currentUser = -0x7FFFFFFF;
  static const _keyRead = 0x20019;
  static const _onlyQword = 0x40; // RRF_RT_REG_QWORD

  /// Registry key names have at most 255 characters.
  static const _nameLength = 256;

  final _QueryState _queryState;
  final _OpenKey _openKey;
  final _EnumKey _enumKey;
  final _GetValue _getValue;
  final int Function(int) _closeKey;
  final int Function() _uptimeMs;

  final Pointer<Int32> _state;
  final Pointer<IntPtr> _key;
  final Pointer<Uint16> _name;
  final Pointer<Uint32> _length;
  final Pointer<Uint64> _value;
  final Pointer<Uint16> _start;
  final Pointer<Uint16> _stop;
  final List<Pointer<Uint16>> _stores;

  bool read() => isFullScreen() || isRecording();

  /// A full-screen app (2), a full-screen game (3) or presentation mode (4).
  /// With the screen locked Windows answers 1 (not present): not busy.
  bool isFullScreen() =>
      _queryState(_state) == 0 && _state.value >= 2 && _state.value <= 4;

  /// An app is using the microphone or the camera.
  bool isRecording() => _stores.any(_anyInUse);

  bool _anyInUse(Pointer<Uint16> store) {
    if (_openKey(_currentUser, store, 0, _keyRead, _key) != 0) return false;
    final key = _key.value;
    try {
      for (var i = 0; ; i++) {
        _length.value = _nameLength;
        final result = _enumKey(
          key,
          i,
          _name,
          _length,
          nullptr,
          nullptr,
          nullptr,
          nullptr,
        );
        if (result != 0) return false;
        final start = _time(key, _start);
        // An app that crashed or lost power may never get its stop time:
        // ignore uses from before Windows started.
        if (start != null && start > _bootTime() && _time(key, _stop) == 0) {
          return true;
        }
      }
    } finally {
      _closeKey(key);
    }
  }

  /// The FILETIME [value] of the subkey in [_name], or `null` if missing.
  int? _time(int key, Pointer<Uint16> value) {
    _length.value = 8;
    final result = _getValue(
      key,
      _name,
      value,
      _onlyQword,
      nullptr,
      _value,
      _length,
    );
    return result == 0 ? _value.value : null;
  }

  /// When Windows started, as a FILETIME (100 ns since 1601).
  int _bootTime() {
    final ms = DateTime.now().millisecondsSinceEpoch - _uptimeMs();
    return ms * 10000 + 116444736000000000;
  }

  /// [s] as a zero-terminated UTF-16 string.
  static Pointer<Uint16> _text(
    Pointer<Uint8> Function(int bytes) alloc,
    String s,
  ) {
    final p = alloc((s.length + 1) * 2).cast<Uint16>();
    for (var i = 0; i < s.length; i++) {
      p[i] = s.codeUnitAt(i);
    }
    return p;
  }
}
