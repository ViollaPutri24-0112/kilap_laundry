import 'package:url_launcher/url_launcher.dart';

/// Buka rute Google Maps ke alamat tujuan.
Future<bool> bukaMaps(String alamat) => launchUrl(
      Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(alamat)}'),
      mode: LaunchMode.externalApplication,
    );
