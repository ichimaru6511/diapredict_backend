import 'package:flutter/foundation.dart';

import 'supa.dart';

// Activity (audit) log.
// Every important action is saved as one row in the log_aktiviti table.
// Only the Administrator can read the log, and nobody can edit or delete it.
//
// Most entries are written by the database itself, inside the same
// function that performs the action (e.g. tanda_penilaian writes
// 'penilaian_ditanda'), so an action can never happen without its log.
// The app only writes 'log_masuk' and 'log_keluar' here.
//
// Each log stores:
//   id_pengguna    - who did it (filled in by the database)
//   tindakan       - what happened, e.g. 'log_masuk', 'penilaian_ditanda'
//   sasaran        - readable label of the target, e.g. 'Patient P0001'
//   butiran        - short extra information (no prediction results)
//   tarikh_dicipta - server time
class AuditLog {
  // Saves a login / logout entry. A logging problem never stops the
  // user's action, so errors are only printed in the terminal.
  static Future<void> write(String action) async {
    if (myUid.isEmpty) return;
    try {
      await sb.rpc('rekod_aktiviti', params: {'p_tindakan': action});
    } catch (e) {
      debugPrint('Audit log error ($action): $e');
    }
  }

  // log the logout, then sign out
  static Future<void> signOut() async {
    await write('log_keluar');
    await sb.auth.signOut();
  }
}
