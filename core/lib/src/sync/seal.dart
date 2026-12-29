import "dart:convert";
import "dart:math";
import "dart:typed_data";

import "package:cryptography/cryptography.dart";
import "package:pointycastle/export.dart"
    show HKDFKeyDerivator, HkdfParameters, SHA256Digest;

final class GroupKey {
  GroupKey(List<int> bytes) : bytes = Uint8List.fromList(bytes) {
    if (bytes.length != 32) {
      throw ArgumentError("a group key is 32 bytes");
    }
  }

  factory GroupKey.generate() => GroupKey(Box.random(32));

  factory GroupKey.decode(String text) =>
      GroupKey(base64Url.decode(base64Url.normalize(text)));

  final Uint8List bytes;

  String get encoded => base64Url.encode(bytes).replaceAll("=", "");

  /// Derived once: deriving in Dart is slow enough that doing it for every
  /// change sealed or opened held up the interface.
  late final String id = bytes.derive("sickle sync group").hex;

  late final _box = Box(bytes.derive("sickle sync seal"));

  late final _aad = Uint8List.fromList(utf8.encode(id));

  Future<Uint8List> seal(List<int> clear) => _box.seal(clear, _aad);

  Future<Uint8List> open(List<int> sealed) => _box.open(sealed, _aad);
}

final class DeviceKeys {
  DeviceKeys._(this._pair, this.publicKey, this.seed);

  static Future<DeviceKeys> generate() => restore(Box.random(32));

  static Future<DeviceKeys> restore(List<int> seed) async {
    final pair = await X25519().newKeyPairFromSeed(seed);
    final public = await pair.extractPublicKey();
    return DeviceKeys._(
      pair,
      Uint8List.fromList(public.bytes),
      Uint8List.fromList(seed),
    );
  }

  final SimpleKeyPair _pair;
  final Uint8List publicKey;
  final Uint8List seed;

  static Future<Uint8List> sealFor(List<int> recipient, List<int> clear) async {
    final ephemeral = await DeviceKeys.generate();
    final key = await ephemeral._agree(recipient);
    final sealed = await Box(key).seal(clear, recipient);
    return Uint8List.fromList([...ephemeral.publicKey, ...sealed]);
  }

  Future<Uint8List> openSealed(List<int> sealed) async {
    final key = await _agree(sealed.sublist(0, 32));
    return Box(key).open(sealed.sublist(32), publicKey);
  }

  Future<Uint8List> _agree(List<int> other) async {
    final shared = await X25519().sharedSecretKey(
      keyPair: _pair,
      remotePublicKey: SimplePublicKey(other, type: KeyPairType.x25519),
    );
    return (await shared.extractBytes()).derive("sickle device notice");
  }
}

final class Box {
  Box(List<int> key) : _key = SecretKey(key);

  static final _aead = Xchacha20.poly1305Aead();

  final SecretKey _key;

  static Uint8List random(int length) {
    final source = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => source.nextInt(256)),
    );
  }

  Future<Uint8List> seal(List<int> clear, List<int> aad) async {
    final box = await _aead.encrypt(
      clear,
      secretKey: _key,
      nonce: random(24),
      aad: aad,
    );
    return box.concatenation();
  }

  Future<Uint8List> open(List<int> sealed, List<int> aad) async {
    final clear = await _aead.decrypt(
      SecretBox.fromConcatenation(sealed, nonceLength: 24, macLength: 16),
      secretKey: _key,
      aad: aad,
    );
    return Uint8List.fromList(clear);
  }
}

extension Keying on List<int> {
  Uint8List derive(String purpose, [int length = 32]) {
    final out = Uint8List(length);
    (HKDFKeyDerivator(SHA256Digest())..init(
          HkdfParameters(
            Uint8List.fromList(this),
            length,
            null,
            Uint8List.fromList(utf8.encode(purpose)),
          ),
        ))
        .deriveKey(null, 0, out, 0);
    return out;
  }

  String get hex => map((b) => b.toRadixString(16).padLeft(2, "0")).join();
}
