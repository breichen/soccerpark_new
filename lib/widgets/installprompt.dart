import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soccerpark/generated/app_localizations.dart';

import '../main.dart';
import '../utils/install_stub.dart'
    if (dart.library.js_interop) '../utils/install_web.dart';
import './appdialog.dart';
import './dropdown.dart' show dropdownChipColor;
import './space.dart';
import './toast.dart';

/// Ob ein Hinweis zum Installieren überhaupt sinnvoll ist:
/// nur im Web, nicht schon installiert, und nur am Handy/Tablet oder wenn
/// der Browser direkt installieren kann.
bool installHelpRelevant() {
  if (!kIsWeb || installStandalone()) return false;
  if (installCanPrompt()) return true;
  final p = installPlatform();
  return p == 'android' || p.startsWith('ios');
}

/// Text der Anleitung passend zum Gerät.
String installHelpText(AppLocalizations l) => switch (installPlatform()) {
      'ios-safari' => l.install_ios_safari,
      'ios-other' => l.install_ios_other,
      _ => l.install_menu,
    };

/// Installieren: direkt über den Browser oder mit Anleitung (iPhone usw.).
Future<void> startInstall(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  if (installCanPrompt()) {
    final result = await installPrompt();
    if (result == 'accepted' && context.mounted) {
      CustomToast.showToastIcon(context, l.install_done, Icons.check_circle_outline);
    }
    if (result != 'unavailable') return;
  }
  if (!context.mounted) return;
  await showDialog(
    context: context,
    builder: (c) => AppDialog(
      title: l.install_title,
      actions: [
        TextButton(
            style: TextButton.styleFrom(foregroundColor: maincolor),
            onPressed: () => Navigator.pop(c),
            child: Text(l.ok, style: GoogleFonts.lato(fontWeight: FontWeight.bold))),
      ],
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Text(installHelpText(l),
            style: GoogleFonts.lato(color: Colors.grey[800], fontSize: 15, height: 1.4)),
      ),
    ),
  );
}

/// Hinweis „App installieren“ im Hauptmenü der Web-Version.
///
/// Erscheint nur, wenn die App im Browser läuft (nicht installiert) und
/// [installHelpRelevant] passt. „Später“ blendet ihn für 14 Tage aus.
class InstallPromptCard extends StatefulWidget {
  const InstallPromptCard({super.key});

  @override
  State<InstallPromptCard> createState() => _InstallPromptCardState();
}

class _InstallPromptCardState extends State<InstallPromptCard> {
  static const _laterKey = 'installPromptLater';
  static const _pause = Duration(days: 14);

  bool visible = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    // Chrome meldet die Installierbarkeit oft erst nach dem Start.
    installOnChange(() => check());
    check();
  }

  Future<void> check() async {
    final prefs = await SharedPreferences.getInstance();
    final later = prefs.getInt(_laterKey) ?? 0;
    final paused = DateTime.now().millisecondsSinceEpoch - later < _pause.inMilliseconds;
    final show = !paused && installHelpRelevant();
    // Auch bei gleicher Sichtbarkeit neu zeichnen: Text/Knopf hängen davon ab,
    // ob der Browser inzwischen direkt installieren kann.
    if (mounted) setState(() => visible = show);
  }

  Future<void> later() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_laterKey, DateTime.now().millisecondsSinceEpoch);
    if (mounted) setState(() => visible = false);
  }

  Future<void> install() async {
    await startInstall(context);
    await check();
  }

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final direct = installCanPrompt();

    return Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: maincolor.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: dropdownChipColor, borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.install_mobile, color: maincolor, size: 20)),
            SpaceH(12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.install_title,
                  style: GoogleFonts.lato(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
              Space(2),
              Text(direct ? l.install_text : installHelpText(l),
                  style: GoogleFonts.lato(color: Colors.grey[700], fontSize: 14, height: 1.35)),
            ])),
          ]),
          Space(6),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.grey[800]),
                onPressed: later,
                child: Text(l.install_later, style: GoogleFonts.lato(fontWeight: FontWeight.bold))),
            if (direct) ...[
              SpaceH(4),
              FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: maincolor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: install,
                  child: Text(l.install_button,
                      style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold))),
            ],
          ]),
        ]));
  }
}
