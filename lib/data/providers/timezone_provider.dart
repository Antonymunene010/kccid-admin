import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DashboardTimezone {
  utc('UTC', 'UTC (Coordinated Universal Time)', 0),
  local('Local', 'Local System Timezone', null),
  eat('EAT', 'UTC+3 (Nairobi / EAT)', 3),
  cet('CET', 'UTC+1 (London / Paris / CET)', 1),
  gst('GST', 'UTC+4 (Dubai / GST)', 4),
  sgt('SGT', 'UTC+8 (Singapore / SGT)', 8),
  est('EST', 'UTC-5 (New York / EST)', -5),
  pst('PST', 'UTC-8 (San Francisco / PST)', -8);

  final String code;
  final String label;
  final int? offsetHours;

  const DashboardTimezone(this.code, this.label, this.offsetHours);
}

class TimezoneNotifier extends StateNotifier<DashboardTimezone> {
  static const _prefKey = 'dashboard_timezone';

  TimezoneNotifier() : super(DashboardTimezone.utc) {
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefKey);
    if (savedCode != null) {
      final found = DashboardTimezone.values.firstWhere(
        (t) => t.code == savedCode,
        orElse: () => DashboardTimezone.utc,
      );
      state = found;
    }
  }

  Future<void> setTimezone(DashboardTimezone tz) async {
    state = tz;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, tz.code);
  }

  String format(
    dynamic raw, {
    String pattern = 'MMM d, yyyy HH:mm',
    bool showCode = true,
  }) {
    if (raw == null || raw == '' || raw == 'Never') {
      return 'Never';
    }

    DateTime? dt;
    if (raw is DateTime) {
      dt = raw;
    } else if (raw is String) {
      dt = DateTime.tryParse(raw);
    }

    if (dt == null) {
      return raw.toString();
    }

    DateTime utcDate = dt.toUtc();
    DateTime targetDate;
    String displayCode;

    if (state == DashboardTimezone.local) {
      targetDate = utcDate.toLocal();
      final localOffset = targetDate.timeZoneOffset;
      final sign = localOffset.isNegative ? '-' : '+';
      final hours = localOffset.inHours.abs().toString();
      displayCode = 'UTC$sign$hours';
    } else if (state.offsetHours != null) {
      targetDate = utcDate.add(Duration(hours: state.offsetHours!));
      displayCode = state.code;
    } else {
      targetDate = utcDate;
      displayCode = 'UTC';
    }

    final formatted = DateFormat(pattern).format(targetDate);
    return showCode ? '$formatted $displayCode' : formatted;
  }
}

final timezoneProvider =
    StateNotifierProvider<TimezoneNotifier, DashboardTimezone>((ref) {
  return TimezoneNotifier();
});
