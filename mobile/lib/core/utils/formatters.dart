import 'package:intl/intl.dart';

import '../config/app_config.dart';

class Fmt {
  Fmt._();

  static final _money = NumberFormat.decimalPattern('en_NG');

  static String money(num amount) => '${AppConfig.currency}${_money.format(amount.round())}';

  static String distance(double meters) =>
      meters < 1000 ? '${meters.round()} m' : '${(meters / 1000).toStringAsFixed(1)} km';

  static String date(DateTime d) => DateFormat('EEE, d MMM').format(d);
  static String dateLong(DateTime d) => DateFormat('d MMMM yyyy').format(d);
  static String time(DateTime d) => DateFormat('h:mm a').format(d);
  static String dateTime(DateTime d) => DateFormat('EEE d MMM · h:mm a').format(d);

  static String clock(int totalMinutes) {
    final h = (totalMinutes ~/ 60) % 24;
    final m = totalMinutes % 60;
    final dt = DateTime(2000, 1, 1, h, m);
    return m == 0 ? DateFormat('ha').format(dt).toLowerCase() : DateFormat('h:mma').format(dt).toLowerCase();
  }

  static String duration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 30) return '${diff.inDays} d ago';
    return dateLong(d);
  }

  static String initials(String name) {
    final parts = name.replaceAll('Dr. ', '').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
