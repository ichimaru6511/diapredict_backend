import 'dart:async';

import 'package:flutter/foundation.dart';

import 'supa.dart';

// Keeps the signed-in Doctor/Nurse's in-app notifications up to date.
// Every notification has one receiver (notifikasi.id_pengguna):
//   Doctor: "Nurse X flagged an assessment for review" (sent to every doctor)
//           "Nurse X referred an assessment to you"   (sent to one doctor)
//   Nurse:  "Doctor Y reviewed the assessment you flagged"
// Whether it has been read is kept in notifikasi.dibaca.
// The list is read from the view v_notifikasi (adds the patient's id).
class NotificationCenter {
  static final ValueNotifier<List<Map<String, dynamic>>> items =
      ValueNotifier([]);
  static final ValueNotifier<int> unread = ValueNotifier(0);

  static StreamSubscription<List<Map<String, dynamic>>>? _sub;
  static List<Map<String, dynamic>> _rows = [];
  static Set<String> _readNow = {}; // marked read in this session (shown at once)
  static final Set<String> _seenIds = {};

  static String idOf(Map<String, dynamic> row) =>
      (row['id_notifikasi'] ?? '').toString();

  static bool isRead(Map<String, dynamic> row) =>
      row['dibaca'] == true || _readNow.contains(idOf(row));

  // newest first, and updates the unread count
  static void _publish() {
    final rows = [..._rows]..sort(newestFirst);
    items.value = rows;
    unread.value = rows.where((r) => !isRead(r)).length;
  }

  static void start({
    required String uid,
    required String role,
    required void Function(String id, Map<String, dynamic> data) onNew,
  }) {
    stop();
    bool firstLoad = true;
    _sub = liveView('v_notifikasi', ['notifikasi']).listen(
      (rows) {
        _rows = rows;
        _publish();
        for (final row in rows) {
          final id = idOf(row);
          final isNew = _seenIds.add(id);
          // pop-up only for notifications that arrive while the app is open
          if (!firstLoad && isNew && !isRead(row)) onNew(id, row);
        }
        firstLoad = false;
      },
      onError: (e) => debugPrint('Notifications error: $e'),
    );
  }

  static void stop() {
    _sub?.cancel();
    _sub = null;
    _rows = [];
    _readNow = {};
    _seenIds.clear();
    items.value = [];
    unread.value = 0;
  }

  static Future<void> markRead(String id) async {
    // show it as read straight away, then save it
    _readNow = {..._readNow, id};
    _publish();
    await sb.rpc('tanda_notifikasi_dibaca', params: {'p_id': id});
  }

  static Future<void> markAllRead() async {
    final ids = items.value.where((r) => !isRead(r)).map(idOf).toList();
    for (final id in ids) {
      await markRead(id);
    }
  }
}
