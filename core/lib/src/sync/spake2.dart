import "dart:convert";
import "dart:math";
import "dart:typed_data";

import "package:pointycastle/export.dart";

final class Spake2Keys {
  const Spake2Keys({
    required this.shared,
    required this.mine,
    required this.theirs,
  });

  final Uint8List shared;
  final Uint8List mine;
  final Uint8List theirs;

  bool confirms(List<int> confirmation) =>
      confirmation.length == theirs.length &&
      Iterable<int>.generate(theirs.length).fold(
            0,
            (difference, i) => difference | (confirmation[i] ^ theirs[i]),
          ) ==
          0;
}

final class Spake2 {
  Spake2._(this._first, this._idA, this._idB, this._w, this._secret)
    : message = _encode((_params.G * _secret)! + (_first ? _m : _n) * _w);

  factory Spake2.first({
    required BigInt w,
    required List<int> idA,
    required List<int> idB,
    BigInt? secret,
  }) => Spake2._(true, idA, idB, w, secret ?? randomScalar());

  factory Spake2.second({
    required BigInt w,
    required List<int> idA,
    required List<int> idB,
    BigInt? secret,
  }) => Spake2._(false, idA, idB, w, secret ?? randomScalar());

  static final _params = ECDomainParameters("secp256r1");

  static final ECPoint _m = _params.curve.decodePoint(
    _hex("02886e2f97ace46e55ba9dd7242579f2993b64e16ef3dcab95afd497333d8fa12f"),
  )!;

  static final ECPoint _n = _params.curve.decodePoint(
    _hex("03d8bbd6c639c62937b04d997f38c3770719c629d7014d49a24b4f98baa1292b49"),
  )!;

  final bool _first;
  final List<int> _idA;
  final List<int> _idB;
  final BigInt _w;
  final BigInt _secret;
  final Uint8List message;

  static BigInt randomScalar() {
    final random = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(40, (_) => random.nextInt(256)),
    );
    return _number(bytes) % _params.n;
  }

  static BigInt passwordScalar(String password, List<int> context) {
    final derive = HKDFKeyDerivator(SHA256Digest())
      ..init(
        HkdfParameters(
          Uint8List.fromList(utf8.encode(password)),
          40,
          Uint8List.fromList(context),
          Uint8List.fromList(utf8.encode("sickle link pin")),
        ),
      );
    final out = Uint8List(40);
    derive.deriveKey(null, 0, out, 0);
    return _number(out) % _params.n;
  }

  Spake2Keys finish(List<int> other, {List<int> aad = const []}) {
    final received = _params.curve.decodePoint(other);
    if (received == null || received.isInfinity) {
      throw const FormatException("not a point on the curve");
    }
    final unblinded = received - ((_first ? _n : _m) * _w)!;
    final k = unblinded! * _secret;
    final pA = _first ? message : Uint8List.fromList(other);
    final pB = _first ? Uint8List.fromList(other) : message;
    final transcript = BytesBuilder()
      ..add(_framed(_idA))
      ..add(_framed(_idB))
      ..add(_framed(pA))
      ..add(_framed(pB))
      ..add(_framed(_encode(k)))
      ..add(_framed(_fixed(_w)));
    final tt = transcript.toBytes();
    final hash = SHA256Digest().process(tt);
    final ka = hash.sublist(16);
    final confirmation = HKDFKeyDerivator(SHA256Digest())
      ..init(
        HkdfParameters(
          ka,
          32,
          null,
          Uint8List.fromList([...utf8.encode("ConfirmationKeys"), ...aad]),
        ),
      );
    final keys = Uint8List(32);
    confirmation.deriveKey(null, 0, keys, 0);
    final macA = _mac(keys.sublist(0, 16), tt);
    final macB = _mac(keys.sublist(16), tt);
    return Spake2Keys(
      shared: hash.sublist(0, 16),
      mine: _first ? macA : macB,
      theirs: _first ? macB : macA,
    );
  }

  static Uint8List _mac(Uint8List key, Uint8List data) =>
      (HMac(SHA256Digest(), 64)..init(KeyParameter(key))).process(data);

  static Uint8List _encode(ECPoint? point) => point!.getEncoded(false);

  static Uint8List _framed(List<int> bytes) {
    final length = ByteData(8)..setUint64(0, bytes.length, Endian.little);
    return Uint8List.fromList([...length.buffer.asUint8List(), ...bytes]);
  }

  static Uint8List _fixed(BigInt value) {
    final hex = value.toRadixString(16).padLeft(64, "0");
    return _hex(hex);
  }

  static BigInt _number(List<int> bytes) => bytes.fold(
    BigInt.zero,
    (total, byte) => (total << 8) | BigInt.from(byte),
  );

  static Uint8List _hex(String hex) => Uint8List.fromList([
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
}
