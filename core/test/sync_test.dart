import "dart:convert";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

final class Device {
  Device(this.state, this.name);

  State state;
  final String name;
  Replica replica = Replica.empty;
  var _made = 0;

  String _id() => "$name-${_made++}";

  void edit(State Function(State) change) {
    state = change(state);
    replica = replica.recording(state.shared, _id).$1;
  }

  IList<Change> take() {
    final unsent = replica.unsent;
    replica = replica.sending(unsent.length);
    return unsent;
  }

  void receive(Iterable<(int, Change)> sequenced) {
    replica = replica.receiving(sequenced);
    state = state.adopting(replica.view.rebuilt);
  }
}

String flat(Values values) => jsonEncode({
  for (final key in values.keys.toList()..sort()) key: values[key],
});

final class Relay {
  final log = <(int, Change)>[];

  void push(Iterable<Change> changes) {
    for (final change in changes) {
      log.add((log.length + 1, change));
    }
  }

  void deliver(Device device) => device.receive(log);
}

State furnished() => State.initial(home)
    .opening(tab("a"), home, select: true)
    .opening(tab("b"), home, select: false)
    .opening(tab("c"), home, select: false)
    .creatingFolder(
      const Folder(id: "f", name: "Reading"),
      home,
      const Placement(Slot.root(), 0),
    )
    .pinning("c")
    .creatingSplit("a", "b", "s")
    .visiting(url, title: "Example", at: now);

void main() {
  test("a state survives a trip through the synced document", () {
    final local = furnished();
    expect(
      flat(local.adopting(local.shared.rebuilt).shared),
      flat(local.shared),
    );
    expect(local.adopting(local.shared.rebuilt).spaces, local.spaces);
  });

  test("the view kept while recording matches the ledger replayed", () {
    final device = Device(furnished(), "mac");
    for (var round = 0; round < 40; round++) {
      device.edit(
        (s) => s
            .visiting("$url$round", title: "Visit $round", at: now)
            .opening(tab("t$round"), home, select: false),
      );
      if (round.isEven) {
        device.edit(
          (s) => s.closing("t$round", now, live: const ISetConst({})),
        );
      }
    }
    final replayed = Replica.fromJson(
      (jsonDecode(jsonEncode(device.replica.toJson())) as Map)
          .cast<String, Object?>(),
    );
    expect(flat(device.replica.view), flat(replayed.view));
    expect(flat(device.replica.view), flat(device.state.shared));
  });

  test("synced history keeps its order, oldest first", () {
    final local = furnished()
        .visiting(
          "${url}later",
          title: "Later",
          at: now.add(const Duration(minutes: 1)),
        )
        .visiting(
          "${url}latest",
          title: "Latest",
          at: now.add(const Duration(minutes: 2)),
        );
    expect(
      local.shared.rebuilt.history.map((entry) => entry.url),
      local.history.map((entry) => entry.url),
    );
  });

  test("two devices applying the server's order end the same", () {
    final relay = Relay();
    final mac = Device(furnished(), "mac");
    final phone = Device(State.initial(home), "phone");
    mac.edit((s) => s);
    relay
      ..push(mac.take())
      ..deliver(mac)
      ..deliver(phone);
    mac.edit((s) => s.opening(tab("m"), home, select: false));
    phone.edit((s) => s.opening(tab("p"), home, select: false).pinning("a"));
    relay
      ..push(phone.take())
      ..push(mac.take())
      ..deliver(mac)
      ..deliver(phone);
    expect(flat(phone.state.shared), flat(mac.state.shared));
    expect(mac.state.tab("p"), isNotNull);
    expect(phone.state.tab("m"), isNotNull);
  });

  test("a tab closed on one device and moved on another ends closed", () {
    for (final closeFirst in [true, false]) {
      final relay = Relay();
      final mac = Device(furnished(), "mac");
      final phone = Device(State.initial(home), "phone");
      mac.edit((s) => s);
      relay
        ..push(mac.take())
        ..deliver(mac)
        ..deliver(phone);
      mac.edit((s) => s.removing("c"));
      phone.edit((s) => s.unpinning("c"));
      final closing = mac.take();
      final moving = phone.take();
      relay
        ..push(closeFirst ? closing : moving)
        ..push(closeFirst ? moving : closing)
        ..deliver(mac)
        ..deliver(phone);
      expect(mac.state.tab("c"), isNull, reason: "close first: $closeFirst");
      expect(flat(phone.state.shared), flat(mac.state.shared));
    }
  });

  test("a tab archived and then restored comes back", () {
    final relay = Relay();
    final mac = Device(furnished(), "mac")..edit((s) => s);
    relay
      ..push(mac.take())
      ..deliver(mac);
    mac.edit((s) => s.archiving("c", now));
    relay
      ..push(mac.take())
      ..deliver(mac);
    mac.edit((s) => s.restoring("c", now));
    relay
      ..push(mac.take())
      ..deliver(mac);
    final phone = Device(State.initial(home), "phone");
    relay.deliver(phone);
    expect(phone.state.tab("c"), isNotNull);
    expect(flat(phone.state.shared), flat(mac.state.shared));
  });

  test("icons travel but a folder's open state stays on its device", () {
    final relay = Relay();
    final mac = Device(furnished(), "mac")..edit((s) => s);
    relay
      ..push(mac.take())
      ..deliver(mac);
    final phone = Device(State.initial(home), "phone");
    relay.deliver(phone);
    phone.edit((s) => s.updatingFolder("f", (f) => f.toggled));
    mac.edit(
      (s) =>
          s.updatingTab("c", (t) => t.withIcon("https://example.com/icon.png")),
    );
    relay
      ..push(phone.take())
      ..push(mac.take())
      ..deliver(mac)
      ..deliver(phone);
    expect(phone.state.tab("c")?.iconUrl, "https://example.com/icon.png");
    expect(phone.state.spaces.first.pinned.folder("f")?.collapsed, isTrue);
    expect(mac.state.spaces.first.pinned.folder("f")?.collapsed, isFalse);
  });
}
