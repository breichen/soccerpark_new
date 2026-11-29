import 'dart:js_interop';

// Brücke zu window.soccerparkInstall (web/install.js).

@JS('soccerparkInstall.standalone')
external JSBoolean _standalone();

@JS('soccerparkInstall.platform')
external JSString _platform();

@JS('soccerparkInstall.canPrompt')
external JSBoolean _canPrompt();

@JS('soccerparkInstall.prompt')
external JSPromise<JSString> _prompt();

@JS('soccerparkInstall.onChange')
external set _onChange(JSFunction callback);

bool _available() {
  try {
    _platform();
    return true;
  } catch (_) {
    return false; // install.js nicht geladen
  }
}

bool installStandalone() => _available() ? _standalone().toDart : true;

String installPlatform() => _available() ? _platform().toDart : 'other';

bool installCanPrompt() => _available() && _canPrompt().toDart;

Future<String> installPrompt() async {
  if (!_available()) return 'unavailable';
  try {
    return (await _prompt().toDart).toDart;
  } catch (_) {
    return 'dismissed';
  }
}

void installOnChange(void Function() callback) {
  if (_available()) _onChange = callback.toJS;
}
