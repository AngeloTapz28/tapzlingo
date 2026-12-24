import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/audio/data/recorded_speech_player.dart';
import 'features/writing/data/stroke_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Nunito', 'MPLUSRounded1c']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    }
  });
  LicenseRegistry.addLicense(() => recordingLicenses(rootBundle));
  LicenseRegistry.addLicense(() => strokeLicense(rootBundle));
  _handleUnexpectedErrors();
  // Failures are shown with a "Try again" button, so Riverpod's silent
  // automatic retries are off.
  runApp(ProviderScope(retry: (_, _) => null, child: const TapzlingoApp()));
}

/// Anything not handled where it happened. The app carries on, and a part of a
/// screen that cannot be drawn says so instead of turning grey.
void _handleUnexpectedErrors() {
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unexpected error: $error\n$stack');
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Center(
      child: Text(
        'This part could not be shown.',
        textDirection: TextDirection.ltr,
        style: TextStyle(color: Color(0xFF7A7F7A), fontSize: 16),
      ),
    );
  }
}
