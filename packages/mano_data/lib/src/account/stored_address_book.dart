import 'package:mano_domain/mano_domain.dart';

import 'saved_address_store.dart';

/// [AddressBook] kept on this device; the gateway has no saved-address operations.
final class StoredAddressBook implements AddressBook {
  const StoredAddressBook(this._store);

  final SavedAddressStore _store;

  @override
  Future<List<SavedAddress>> list() => _store.read();

  @override
  Future<Result<SavedAddress, DataFailure>> add(SavedAddress address) async {
    if (address.problems.isNotEmpty) return _rejected(address);
    final addresses = await list();
    final stored = address.copyWith(id: _nextId(addresses));
    return _save(
      withOneDefaultAddress([
        ...addresses,
        stored.copyWith(isDefault: false),
      ], defaultId: address.isDefault ? stored.id : null),
      (saved) => _find(saved, stored.id)!,
    );
  }

  @override
  Future<Result<SavedAddress, DataFailure>> update(SavedAddress address) async {
    final addresses = await list();
    if (_find(addresses, address.id) == null) return const Err(DataNotFound());
    if (address.problems.isNotEmpty) return _rejected(address);
    return _save(
      withOneDefaultAddress([
        for (final a in addresses)
          a.id == address.id ? address.copyWith(isDefault: a.isDefault) : a,
      ]),
      (saved) => _find(saved, address.id)!,
    );
  }

  @override
  Future<Result<void, DataFailure>> remove(String id) async {
    final addresses = await list();
    if (_find(addresses, id) == null) return const Err(DataNotFound());
    return _save(
      withOneDefaultAddress([
        for (final a in addresses)
          if (a.id != id) a,
      ]),
      (_) {},
    );
  }

  @override
  Future<Result<void, DataFailure>> setDefault(String id) async {
    final addresses = await list();
    if (_find(addresses, id) == null) return const Err(DataNotFound());
    return _save(withOneDefaultAddress(addresses, defaultId: id), (_) {});
  }

  @override
  Future<Result<void, DataFailure>> clear() => _save(const [], (_) {});

  Future<Result<T, DataFailure>> _save<T>(
    List<SavedAddress> addresses,
    T Function(List<SavedAddress> saved) answer,
  ) async {
    try {
      await _store.write(addresses);
    } on Object catch (error) {
      return Err(DataUnavailable(detail: '$error'));
    }
    return Ok(answer(addresses));
  }

  static String _nextId(List<SavedAddress> addresses) {
    final used = {for (final a in addresses) a.id};
    var next = addresses.length + 1;
    while (used.contains('address-$next')) {
      next++;
    }
    return 'address-$next';
  }

  static SavedAddress? _find(List<SavedAddress> addresses, String id) =>
      addresses.where((a) => a.id == id).firstOrNull;

  static Err<SavedAddress, DataFailure> _rejected(SavedAddress address) =>
      Err(DataRejected(reason: '${address.problems}'));
}
