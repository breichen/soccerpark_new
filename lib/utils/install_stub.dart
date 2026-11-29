/// Android/iOS-Apps sind schon installiert; das Installieren gibt es nur im Web.

/// Läuft die Web-App bereits als installierte App (vom Startbildschirm)?
bool installStandalone() => true;

/// 'ios-safari', 'ios-other', 'android' oder 'other'.
String installPlatform() => 'other';

/// Kann der Browser direkt installieren (eigener „Installieren“-Knopf)?
bool installCanPrompt() => false;

/// Öffnet den Installationsdialog. Ergebnis: 'accepted', 'dismissed', 'unavailable'.
Future<String> installPrompt() async => 'unavailable';

/// Wird aufgerufen, wenn sich [installCanPrompt] ändert.
void installOnChange(void Function() callback) {}
