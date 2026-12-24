import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mano_domain/mano_domain.dart';

/// Where one person's saved addresses live between runs.
abstract interface class SavedAddressStore {
  Future<List<SavedAddress>> read();

  Future<void> write(List<SavedAddress> addresses);
}

/// [SavedAddressStore] on the storage the app already ships for its token.
final class SecureSavedAddressStore implements SavedAddressStore {
  const SecureSavedAddressStore({this.owner, FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// The account's subject, so people sharing a phone keep apart; null for a guest.
  final String? owner;
  final FlutterSecureStorage _storage;

  String get _key => 'mano.addresses.${owner ?? 'guest'}';

  @override
  Future<List<SavedAddress>> read() async {
    final saved = await _storage.read(key: _key);
    if (saved == null) return const [];
    try {
      return [
        for (final json in jsonDecode(saved) as List)
          _fromJson(json as Map<String, dynamic>),
      ];
    } on Object {
      // Unreadable data is lost either way; an empty book lets the person start over.
      return const [];
    }
  }

  @override
  Future<void> write(List<SavedAddress> addresses) => addresses.isEmpty
      ? _storage.delete(key: _key)
      : _storage.write(
          key: _key,
          value: jsonEncode([for (final a in addresses) _toJson(a)]),
        );

  static Map<String, dynamic> _toJson(SavedAddress address) => {
    'id': address.id,
    'label': address.label,
    'line': address.line,
    'neighborhood': address.neighborhood,
    'city': address.city,
    'notes': address.notes,
    'isDefault': address.isDefault,
  };

  static SavedAddress _fromJson(Map<String, dynamic> json) => SavedAddress(
    id: json['id'] as String,
    label: json['label'] as String,
    line: json['line'] as String,
    neighborhood: json['neighborhood'] as String,
    city: json['city'] as String,
    notes: json['notes'] as String,
    isDefault: json['isDefault'] as bool,
  );
}

/// An in-memory [SavedAddressStore] for tests.
final class InMemorySavedAddressStore implements SavedAddressStore {
  InMemorySavedAddressStore([this._addresses = const []]);

  List<SavedAddress> _addresses;

  @override
  Future<List<SavedAddress>> read() async => _addresses;

  @override
  Future<void> write(List<SavedAddress> addresses) async =>
      _addresses = addresses;
}
