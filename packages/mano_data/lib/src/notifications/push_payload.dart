import 'dart:convert';

import 'package:mano_domain/mano_domain.dart';

/// Builds a [PushNotification] from an FCM data map; `mano` may nest the fields as JSON.
PushNotification pushNotificationFromData(
  Map<String, Object?> raw, {
  String? title,
  String? body,
}) {
  final data = <String, String>{
    for (final entry in raw.entries)
      if (entry.key != 'mano') entry.key: '${entry.value}',
  };

  final mano = _manoObject(raw['mano']);
  if (mano != null) {
    final nestedData = mano.remove('data');
    if (nestedData is Map) {
      for (final entry in nestedData.entries) {
        data['${entry.key}'] = '${entry.value}';
      }
    }
    for (final entry in mano.entries) {
      data[entry.key] = '${entry.value}';
    }
  }

  return PushNotification(
    title: title ?? data.remove('title') ?? '',
    body: body ?? data.remove('body') ?? '',
    kind: data.remove('kind') ?? data.remove('type'),
    deepLink: data.remove('deepLink'),
    data: data,
  );
}

Map<String, dynamic>? _manoObject(Object? raw) {
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is! String || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
  } on FormatException {
    return null;
  }
  return null;
}
