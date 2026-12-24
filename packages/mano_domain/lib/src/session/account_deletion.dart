import '../result.dart';
import 'auth_failure.dart';

/// Erases the signed-in account for good.
abstract interface class AccountDeletion {
  Future<Result<void, AuthFailure>> deleteAccount();
}
