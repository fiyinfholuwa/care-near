import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/widgets.dart';
import 'geo.dart';

/// Device hand-offs: phone dialler, maps apps (GEO-5), share.
class Launch {
  Launch._();

  static Future<void> call(BuildContext context, String phone) =>
      _open(context, Uri(scheme: 'tel', path: phone), 'Calling $phone');

  /// GEO-5: turn-by-turn hand-off. Google Maps URLs open the installed app on
  /// Android and iOS (falling back to the browser).
  static Future<void> directions(BuildContext context, LatLngPoint to, {bool walking = true}) => _open(
        context,
        Uri.https('www.google.com', '/maps/dir/', {
          'api': '1',
          'destination': '${to.lat},${to.lng}',
          'travelmode': walking ? 'walking' : 'driving',
        }),
        'Opening directions',
      );

  static Future<void> whatsapp(BuildContext context, String phone, String text) => _open(
        context,
        Uri.https('wa.me', '/${phone.replaceAll(RegExp(r'\D'), '')}', {'text': text}),
        'Opening WhatsApp',
      );

  static Future<void> _open(BuildContext context, Uri uri, String fallbackMessage) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) showSnack(context, fallbackMessage);
    } catch (_) {
      if (context.mounted) showSnack(context, '$fallbackMessage (not available on this device)');
    }
  }
}
