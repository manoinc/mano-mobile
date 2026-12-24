import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_domain/mano_domain.dart';

import '../session_notifier.dart';
import '../session_providers.dart';
import 'address_book_providers.dart';

/// Deletes the account, then forgets it on this device; resolves to the failure, or `null` when done.
final deleteAccountProvider = Provider<Future<AuthFailure?> Function()>(
  (ref) => () async {
    final result = await ref.read(accountDeletionProvider).deleteAccount();
    if (result case Err(:final failure)) return failure;
    await ref.read(addressBookProvider).clear();
    await ref.read(sessionProvider.notifier).signOut();
    return null;
  },
);
