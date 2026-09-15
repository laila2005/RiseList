import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../firebase_options.dart';
import 'firestore_service.dart';

/// The URI host the widget uses to ask for a task to be ticked off.
///
/// `voca://toggle/<taskId>?done=1`. The widget sends the state it wants
/// rather than "flip it", so a double tap on a slow write cannot land on the
/// opposite of what the user saw.
const String kWidgetToggleHost = 'toggle';

/// Handles a tap on the home-screen widget **without opening the app**.
///
/// Runs in a background isolate started by `home_widget`, so it shares nothing
/// with the running app: no Riverpod container, no initialised Firebase, no
/// authenticated user until this function does it itself.
///
/// The store listing promises tasks can be ticked off "without opening the
/// app" — this is the code that has to make that true.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  if (uri == null || uri.host != kWidgetToggleHost) return;
  if (uri.pathSegments.isEmpty) return;

  final taskId = uri.pathSegments.first;
  if (taskId.isEmpty) return;
  final done = uri.queryParameters['done'] != '0';

  // Repaint first. The write below can take seconds on a bad connection, and
  // a checkbox that does not move the instant it is tapped reads as broken —
  // the user taps again, and now there are two writes racing.
  await _applyOptimistically(taskId, done);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirestoreService(FirebaseFirestore.instance)
        .setCompletedById(user.uid, taskId, done)
        // Offline, the write is durable in Firestore's local cache long
        // before this future completes — it waits on a *server* ack that may
        // never come. Waiting past that point only risks the isolate being
        // killed mid-call, so let it go and let Firestore sync on its own.
        .timeout(const Duration(seconds: 8), onTimeout: () {});
  } catch (e, s) {
    // A background isolate has nowhere to surface an error, and the widget
    // has already repainted. Swallow it rather than crash the isolate — the
    // next full sync from the app reconciles whatever did not land.
    if (kDebugMode) debugPrint('widget toggle failed: $e\n$s');
  }
}

/// Flips the done flag in the widget's own cached payload and redraws.
///
/// Cheaper and far faster than re-reading Firestore from a cold isolate: the
/// rows the widget is showing are already serialised in shared preferences as
/// `id|title|category|priority|done`. The app's next sync overwrites this
/// wholesale, so a wrong guess here corrects itself.
Future<void> _applyOptimistically(String taskId, bool done) async {
  try {
    final raw = await HomeWidget.getWidgetData<String>('widget_tasks');
    if (raw == null || raw.isEmpty) return;

    var changed = false;
    final out = StringBuffer();
    for (final line in raw.split('\n')) {
      if (line.trim().isEmpty) continue;
      final parts = line.split('|');
      if (parts.length >= 4 && parts[0] == taskId) {
        changed = true;
        out.writeln(
          '${parts[0]}|${parts[1]}|${parts[2]}|${parts[3]}|${done ? 1 : 0}',
        );
      } else {
        out.writeln(line);
      }
    }
    if (!changed) return;

    await HomeWidget.saveWidgetData<String>('widget_tasks', out.toString());
    await HomeWidget.updateWidget(name: 'VocaListWidgetProvider');
  } catch (e) {
    if (kDebugMode) debugPrint('widget optimistic update failed: $e');
  }
}
