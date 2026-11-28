import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands a link to the operating system (the mail client or the browser).
/// The app itself never makes a network call.
abstract class LinkOpener {
  /// Returns false when nothing could open [uri].
  Future<bool> open(Uri uri);
}

class SystemLinkOpener implements LinkOpener {
  const SystemLinkOpener();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}

final linkOpenerProvider =
    Provider<LinkOpener>((ref) => const SystemLinkOpener());
