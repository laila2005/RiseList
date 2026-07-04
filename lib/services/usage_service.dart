import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks how many AI voice-plans the user has run today, for the free-tier
/// daily cap. Resets automatically at midnight (local date change).
class UsageService {
  static const _countKey = 'ai_usage_count';
  static const _dateKey = 'ai_usage_date';

  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  Future<int> todayCount() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_dateKey) != _today()) return 0;
    return prefs.getInt(_countKey) ?? 0;
  }

  Future<void> increment() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _today();
    if (prefs.getString(_dateKey) != today) {
      await prefs.setString(_dateKey, today);
      await prefs.setInt(_countKey, 1);
    } else {
      await prefs.setInt(_countKey, (prefs.getInt(_countKey) ?? 0) + 1);
    }
  }
}

final usageServiceProvider = Provider<UsageService>((ref) => UsageService());
