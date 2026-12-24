import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';

const _casa = SavedAddress(label: 'Casa', line: 'Calle 45 # 12-30');
const _trabajo = SavedAddress(label: 'Trabajo', line: 'Carrera 7 # 71-21');

final class _FullStore implements SavedAddressStore {
  @override
  Future<List<SavedAddress>> read() async => const [];

  @override
  Future<void> write(List<SavedAddress> addresses) async =>
      throw StateError('no space');
}

void main() {
  group('StoredAddressBook', () {
    late InMemorySavedAddressStore store;
    late StoredAddressBook book;
    setUp(() {
      store = InMemorySavedAddressStore();
      book = StoredAddressBook(store);
    });

    test('starts empty', () async {
      expect(await book.list(), isEmpty);
    });

    test('the first address becomes the default; ids are assigned', () async {
      final casa = (await book.add(_casa)).valueOrNull!;
      final trabajo = (await book.add(_trabajo)).valueOrNull!;
      expect(casa.id, isNotEmpty);
      expect(trabajo.id, isNot(casa.id));
      expect(casa.isDefault, isTrue);
      expect(trabajo.isDefault, isFalse);
      expect((await book.list()).map((a) => a.label), ['Casa', 'Trabajo']);
    });

    test('adding one marked default takes the default over', () async {
      await book.add(_casa);
      await book.add(_trabajo.copyWith(isDefault: true));
      expect((await book.list()).first.label, 'Trabajo');
    });

    test('updates in place, keeping the default', () async {
      final casa = (await book.add(_casa)).valueOrNull!;
      await book.update(casa.copyWith(notes: 'Torre 2', isDefault: false));
      final list = await book.list();
      expect(list.single.notes, 'Torre 2');
      expect(list.single.isDefault, isTrue);
    });

    test('setDefault and remove keep exactly one default', () async {
      final casa = (await book.add(_casa)).valueOrNull!;
      final trabajo = (await book.add(_trabajo)).valueOrNull!;
      await book.setDefault(trabajo.id);
      expect((await book.list()).first.id, trabajo.id);

      await book.remove(trabajo.id);
      final list = await book.list();
      expect(list.single.id, casa.id);
      expect(list.single.isDefault, isTrue);
    });

    test('unknown ids and invalid addresses are refused', () async {
      expect((await book.remove('nope')).failureOrNull, isA<DataNotFound>());
      expect(
        (await book.setDefault('nope')).failureOrNull,
        isA<DataNotFound>(),
      );
      expect(
        (await book.update(_casa.copyWith(id: 'nope'))).failureOrNull,
        isA<DataNotFound>(),
      );
      expect(
        (await book.add(_casa.copyWith(line: ''))).failureOrNull,
        isA<DataRejected>(),
      );
    });

    test('a new run of the app finds the saved addresses', () async {
      await book.add(_casa);
      await book.add(_trabajo.copyWith(notes: 'Torre 2', isDefault: true));

      final reopened = StoredAddressBook(store);

      expect(await reopened.list(), await book.list());
      expect((await reopened.list()).first.notes, 'Torre 2');
    });

    test('ids stay unique across runs and removals', () async {
      await book.add(_casa);
      final trabajo = (await book.add(_trabajo)).valueOrNull!;
      final reopened = StoredAddressBook(store);
      final finca = (await reopened.add(_casa.copyWith(label: 'Finca')))
          .valueOrNull!;

      expect(finca.id, isNot(trabajo.id));
      expect({for (final a in await reopened.list()) a.id}, hasLength(3));
    });

    test('clear forgets every address', () async {
      await book.add(_casa);
      await book.clear();
      expect(await StoredAddressBook(store).list(), isEmpty);
    });

    test('a device that cannot save says so', () async {
      final book = StoredAddressBook(_FullStore());
      expect((await book.add(_casa)).failureOrNull, isA<DataUnavailable>());
    });
  });

  group('SecureSavedAddressStore', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const storage = FlutterSecureStorage();

    test('keeps every field, apart for each account', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const home = SavedAddress(
        id: 'address-1',
        label: 'Casa',
        line: 'Calle 45 # 12-30',
        neighborhood: 'Palermo',
        city: 'Medellín',
        notes: 'Torre 2',
        isDefault: true,
      );
      await const SecureSavedAddressStore(owner: 'u-1').write([home]);

      expect(await const SecureSavedAddressStore(owner: 'u-1').read(), [home]);
      expect(await const SecureSavedAddressStore(owner: 'u-2').read(), isEmpty);
      expect(await const SecureSavedAddressStore().read(), isEmpty);
    });

    test('unreadable data reads as an empty book', () async {
      FlutterSecureStorage.setMockInitialValues({
        'mano.addresses.u-1': 'not json',
      });

      expect(
        await const SecureSavedAddressStore(
          owner: 'u-1',
          storage: storage,
        ).read(),
        isEmpty,
      );
    });
  });
}
