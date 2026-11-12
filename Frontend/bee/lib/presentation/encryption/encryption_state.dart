import '../../models/bridge_models.dart';

class EncryptionState {
  final String? activeKey;
  final List<KeyPair> keys;

  EncryptionState({
    this.activeKey,
    required this.keys,
  });
}
