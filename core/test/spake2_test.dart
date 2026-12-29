import "dart:convert";

import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

BigInt number(String hex) => BigInt.parse(hex, radix: 16);

String hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, "0")).join();

void main() {
  test("SPAKE2 matches RFC 9382's P-256 test vector", () {
    final w = number(
      "2ee57912099d31560b3a44b1184b9b4866e904c49d12ac5042c97dca461b1a5f",
    );
    final idA = utf8.encode("server");
    final idB = utf8.encode("client");
    final a = Spake2.first(
      w: w,
      idA: idA,
      idB: idB,
      secret: number(
        "43dd0fd7215bdcb482879fca3220c6a968e66d70b1356cac18bb26c84a78d729",
      ),
    );
    final b = Spake2.second(
      w: w,
      idA: idA,
      idB: idB,
      secret: number(
        "dcb60106f276b02606d8ef0a328c02e4b629f84f89786af5befb0bc75b6e66be",
      ),
    );
    expect(
      hex(a.message),
      "04a56fa807caaa53a4d28dbb9853b9815c61a411118a6fe516a8798434751470"
      "f9010153ac33d0d5f2047ffdb1a3e42c9b4e6be662766e1eeb4116988ede5f912c",
    );
    expect(
      hex(b.message),
      "0406557e482bd03097ad0cbaa5df82115460d951e3451962f1eaf4367a420676"
      "d09857ccbc522686c83d1852abfa8ed6e4a1155cf8f1543ceca528afb591a1e0b7",
    );
    final ofA = a.finish(b.message);
    final ofB = b.finish(a.message);
    expect(hex(ofA.shared), "0e0672dc86f8e45565d338b0540abe69");
    expect(hex(ofB.shared), "0e0672dc86f8e45565d338b0540abe69");
    expect(
      hex(ofA.mine),
      "58ad4aa88e0b60d5061eb6b5dd93e80d9c4f00d127c65b3b35b1b5281fee38f0",
    );
    expect(
      hex(ofB.mine),
      "d3e2e547f1ae04f2dbdbf0fc4b79f8ecff2dff314b5d32fe9fcef2fb26dc459b",
    );
    expect(ofA.confirms(ofB.mine), isTrue);
    expect(ofB.confirms(ofA.mine), isTrue);
  });

  test("a wrong PIN fails confirmation on both sides", () {
    final context = utf8.encode("slot");
    final a = Spake2.first(
      w: Spake2.passwordScalar("1234", context),
      idA: const [],
      idB: const [],
    );
    final b = Spake2.second(
      w: Spake2.passwordScalar("1235", context),
      idA: const [],
      idB: const [],
    );
    final ofA = a.finish(b.message);
    final ofB = b.finish(a.message);
    expect(ofA.confirms(ofB.mine), isFalse);
    expect(ofB.confirms(ofA.mine), isFalse);
  });
}
