import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

// Supabase connection used by the whole app.
// The publishable key is safe to keep in the app: what each user can read
// or change is controlled by Row Level Security and the database functions
// (see DiaPredict_01_schema.sql).
const String supabaseUrl = 'https://niksjzlryawendtbhohr.supabase.co';
const String supabaseKey = 'sb_publishable__316Q352e6u2vkuOaCv-bQ_z3ZEnBbX';

SupabaseClient get sb => Supabase.instance.client;

// signed-in user's id ('' when signed out)
String get myUid => sb.auth.currentUser?.id ?? '';

// signed-in user's name (saved in the login account when registering)
// ('name' = accounts registered before the database was renamed to Malay)
String get myName => (sb.auth.currentUser?.userMetadata?['nama'] ??
        sb.auth.currentUser?.userMetadata?['name'] ??
        '')
    .toString();

// timestamps arrive from the database as text, e.g. '2026-11-14T01:00:00+00:00'
DateTime? toDateTime(dynamic value) {
  if (value is DateTime) return value.toLocal();
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value)?.toLocal();
  }
  return null;
}

// newest first / oldest first helpers for lists of rows
int newestFirst(Map<String, dynamic> a, Map<String, dynamic> b,
    [String field = 'tarikh_dicipta']) {
  final ta = toDateTime(a[field]);
  final tb = toDateTime(b[field]);
  if (ta == null || tb == null) return 0;
  return tb.compareTo(ta);
}

// one row that updates live (null if it does not exist or cannot be read)
Stream<Map<String, dynamic>?> watchRow(String table, String key, String id) {
  return sb
      .from(table)
      .stream(primaryKey: [key])
      .eq(key, id)
      .map((rows) => rows.isEmpty ? null : rows.first);
}

// Rows of a database VIEW that update live.
// Realtime only reports changes to tables, so the view is read again
// whenever one of the [tables] it is built from changes.
// Views used by the app: v_pesakit, v_penilaian, v_doktor.
Stream<List<Map<String, dynamic>>> liveView(
  String view,
  List<String> tables, {
  String? eqColumn,
  Object? eqValue,
}) {
  late final StreamController<List<Map<String, dynamic>>> controller;
  RealtimeChannel? channel;
  Timer? wait;

  Future<void> load() async {
    try {
      final query = sb.from(view).select();
      final rows = eqColumn == null
          ? await query
          : await query.eq(eqColumn, eqValue as Object);
      if (!controller.isClosed) {
        controller.add(List<Map<String, dynamic>>.from(rows));
      }
    } catch (e) {
      if (!controller.isClosed) controller.addError(e);
    }
  }

  controller = StreamController<List<Map<String, dynamic>>>(
    onListen: () {
      load();
      channel = sb.channel('live-$view-${DateTime.now().microsecondsSinceEpoch}');
      for (final table in tables) {
        channel!.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          // several changes often arrive together: read once after they settle
          callback: (_) {
            wait?.cancel();
            wait = Timer(const Duration(milliseconds: 300), load);
          },
        );
      }
      channel!.subscribe();
    },
    onCancel: () async {
      wait?.cancel();
      if (channel != null) await sb.removeChannel(channel!);
      await controller.close();
    },
  );
  return controller.stream;
}

// one row of a view that updates live (null if it does not exist)
Stream<Map<String, dynamic>?> liveViewRow(
    String view, List<String> tables, String key, String id) {
  return liveView(view, tables, eqColumn: key, eqValue: id)
      .map((rows) => rows.isEmpty ? null : rows.first);
}

// tables behind each view
const List<String> penilaianTables = ['penilaian', 'rujukan', 'semakan'];
const List<String> pesakitTables = ['pesakit'];

// readable message from a database or login error
String errorText(Object e) {
  if (e is PostgrestException) return e.message;
  if (e is AuthException) return e.message;
  return e.toString();
}
