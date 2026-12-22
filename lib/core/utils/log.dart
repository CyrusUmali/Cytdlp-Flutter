import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Prints errors to the debug console, tagged so you can filter on [cytdlp].
void logError(String where, Object e, [Object? details]) {
  final msg = e is PlatformException ? '${e.code}: ${e.message}' : e.toString();
  debugPrint('[cytdlp] ERROR in $where: $msg', wrapWidth: 1024);
  final d = details ?? (e is PlatformException ? e.details : null);
  if (d != null) debugPrint('[cytdlp] details: $d', wrapWidth: 1024);
}
