import '../result.dart';
import '../shared/data_failure.dart';
import 'push_notifications.dart';

/// Tells the backend which device reaches the signed-in person.
abstract interface class DeviceRegistry {
  /// Registers [token] again safely; returns the id [unregister] takes.
  Future<Result<String, DataFailure>> register(PushToken token);

  Future<Result<void, DataFailure>> unregister(String deviceId);
}
