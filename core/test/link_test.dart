import "dart:typed_data";

import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

final class MemoryRelay implements LinkRelay {
  final _messages = <String, List<Uint8List>>{};
  final _knocks = <String, int>{};

  void open(String slot) => _knocks[slot] = 0;

  @override
  Future<List<String>> slots() async => _knocks.keys.toList();

  @override
  Future<String> knock(String slot) async {
    final count = _knocks[slot]!;
    if (count >= 3) {
      throw const LinkFailed(LinkFailure.exhausted);
    }
    _knocks[slot] = count + 1;
    return "${count + 1}";
  }

  @override
  Future<void> send(
    String slot,
    String attempt,
    LinkRole role,
    List<int> payload,
  ) async => _messages
      .putIfAbsent("$slot/$attempt/${role.name}", () => [])
      .add(Uint8List.fromList(payload));

  @override
  Future<List<Uint8List>> receive(
    String slot,
    String attempt,
    LinkRole role,
    int after,
  ) async {
    final other = role == LinkRole.opener ? LinkRole.joiner : LinkRole.opener;
    return (_messages["$slot/$attempt/${other.name}"] ?? const [])
        .skip(after)
        .toList();
  }
}

void main() {
  const fast = Duration(milliseconds: 5);

  test("a device that knows the PIN receives the group key", () async {
    final relay = MemoryRelay()..open("slot");
    final key = GroupKey.generate();
    final offering = Linking(relay, poll: fast).offer(
      slot: "slot",
      pin: "4821",
      key: key,
      until: DateTime.now().add(const Duration(seconds: 5)),
    );
    final joined = await Linking(relay, poll: fast).join("4821");
    await offering;
    expect(joined.bytes, key.bytes);
  });

  test("three wrong PINs use up the code", () async {
    final relay = MemoryRelay()..open("slot");
    final offering = Linking(relay, poll: fast).offer(
      slot: "slot",
      pin: "4821",
      key: GroupKey.generate(),
      until: DateTime.now().add(const Duration(seconds: 5)),
    );
    final joiner = Linking(
      relay,
      poll: fast,
      patience: const Duration(milliseconds: 300),
    );
    for (final guess in ["0000", "1111", "2222"]) {
      await expectLater(joiner.join(guess), throwsA(isA<LinkFailed>()));
    }
    await expectLater(
      offering,
      throwsA(
        isA<LinkFailed>().having(
          (f) => f.reason,
          "reason",
          LinkFailure.exhausted,
        ),
      ),
    );
    await expectLater(joiner.join("4821"), throwsA(isA<LinkFailed>()));
  });

  test(
    "sealed bytes open only with their group key and survive the trip",
    () async {
      final key = GroupKey.generate();
      final sealed = await key.seal([1, 2, 3]);
      expect(await key.open(sealed), [1, 2, 3]);
      await expectLater(GroupKey.generate().open(sealed), throwsA(anything));
    },
  );

  test("a notice opens only for the device it was sealed to", () async {
    final phone = await DeviceKeys.generate();
    final other = await DeviceKeys.generate();
    final notice = await DeviceKeys.sealFor(phone.publicKey, [9, 9]);
    expect(await phone.openSealed(notice), [9, 9]);
    await expectLater(other.openSealed(notice), throwsA(anything));
  });
}
