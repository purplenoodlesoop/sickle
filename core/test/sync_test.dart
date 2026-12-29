import "dart:convert";
import "dart:math";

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
    replica = replica.sending(unsent);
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
    final known = {for (final (_, change) in log) change.id};
    for (final change in changes.where((c) => !known.contains(c.id))) {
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

  test("a tab closed and reopened many times offline waits as one change, and "
      "is there on both devices in the end", () {
    final relay = Relay();
    final mac = Device(furnished(), "mac")..edit((s) => s);
    final phone = Device(State.initial(home), "phone");
    relay
      ..push(mac.take())
      ..deliver(mac)
      ..deliver(phone);
    final open = mac.state;
    for (var round = 0; round < 50; round++) {
      mac
        ..edit((s) => s.removing("c"))
        ..edit((_) => open)
        ..edit((s) => s);
    }
    expect(mac.state.tab("c"), isNotNull);
    expect(
      mac.replica.pending.map((change) => change.key).toSet().length,
      mac.replica.pending.length,
    );
    relay
      ..push(mac.take())
      ..deliver(mac)
      ..deliver(phone);
    expect(mac.state.tab("c"), isNotNull);
    expect(flat(phone.state.shared), flat(mac.state.shared));
  });

  test("a tab reopened while its closing is on the way waits for that, and is "
      "open on both devices in the end unless the other closed it too", () {
    for (final closedThere in [true, false]) {
      final relay = Relay();
      final mac = Device(furnished(), "mac")..edit((s) => s);
      final phone = Device(State.initial(home), "phone");
      relay
        ..push(mac.take())
        ..deliver(mac)
        ..deliver(phone);
      final open = mac.state;
      mac.edit((s) => s.removing("c"));
      final closing = mac.take();
      mac
        ..edit((_) => open)
        ..edit((s) => s);
      expect(mac.take().any((change) => change.key == "tab:c"), isFalse);
      if (closedThere) {
        phone.edit((s) => s.removing("c"));
        relay.push(phone.take());
      }
      relay
        ..push(closing)
        ..deliver(mac)
        ..push(mac.take())
        ..deliver(mac)
        ..deliver(phone);
      expect(mac.state.tab("c") == null, closedThere);
      expect(flat(phone.state.shared), flat(mac.state.shared));
    }
  });

  test("what an earlier Sickle piled up shrinks to the latest of each key", () {
    final first = Device(furnished(), "mac")..edit((s) => s);
    final piled = Replica(
      pending: [
        for (var round = 0; round < 100; round++)
          for (final change in first.replica.pending)
            Change(
              id: "$round${change.id}",
              key: change.key,
              base: 0,
              value: round.isEven || round == 99 ? change.value : null,
            ),
      ].lock,
    );
    expect(piled.tidy.pending.length, first.replica.pending.length);
    expect(flat(piled.tidy.view), flat(first.replica.view));
  });

  test(
    "a deletion that a group kept from before its new key can be undone",
    () {
      final old = Replica(
        confirmed: Ledger(
          entries: {"tab:c": const Mark.gone(5000)}.lock,
          seq: 7,
        ),
      );
      var made = 0;
      final (back, _) = old.recording({"tab:c": "c"}.lock, () => "${made++}");
      expect(back.view["tab:c"], "c");
      expect(back.confirmed.applying(back.pending.first, 8).values, back.view);
    },
  );

  for (var seed = 0; seed < 300; seed++) {
    test("devices that come and go end equal, with little left to send "
        "($seed)", () {
      final random = Random(seed);
      const keys = ["a", "b", "c", "d"];
      var log = <(int, Change)>[];
      var compacted = 0;
      var made = 0;
      final replicas = [for (var i = 0; i < 3; i++) Replica.empty];
      final wanted = [for (var i = 0; i < 3; i++) <String, Object?>{}.lock];
      final onTheWay = [for (var i = 0; i < 3; i++) <IList<Change>>[]];

      void push(Iterable<Change> changes) {
        final known = {
          for (final (_, change) in log.skip(compacted)) change.id,
        };
        log = [
          ...log,
          for (final (i, change)
              in changes.where((c) => !known.contains(c.id)).indexed)
            (log.length + i + 1, change),
        ];
      }

      void hear(int i) {
        replicas[i] = replicas[i].receiving(log);
        wanted[i] = replicas[i].view;
      }

      void come(int i) {
        onTheWay[i].clear();
        if (compacted > replicas[i].confirmed.seq) {
          replicas[i] = replicas[i].restarting(
            log
                .take(compacted)
                .fold(
                  Ledger.empty,
                  (ledger, step) => ledger.applying(step.$2, step.$1),
                ),
          );
        }
        hear(i);
        replicas[i] = replicas[i].settled;
        expect(flat(replicas[i].view), flat(wanted[i]));
      }

      for (var step = 0; step < 120; step++) {
        final i = random.nextInt(3);
        switch (random.nextInt(9)) {
          case 0 || 1 || 2:
            final key = keys[random.nextInt(keys.length)];
            wanted[i] = wanted[i].containsKey(key) && random.nextBool()
                ? wanted[i].remove(key)
                : wanted[i].add(key, random.nextInt(3));
            final (next, _) = replicas[i].recording(
              wanted[i],
              () => "${made++}",
            );
            replicas[i] = next;
            expect(flat(next.view), flat(wanted[i]));
            expect(
              flat(
                Replica.fromJson(
                  (jsonDecode(jsonEncode(next.toJson())) as Map)
                      .cast<String, Object?>(),
                ).view,
              ),
              flat(next.view),
            );
            expect(
              next.pending.length - next.sent,
              lessThanOrEqualTo(keys.length),
            );
          case 3 || 4:
            final page = replicas[i].unsent.take(1 + random.nextInt(3));
            onTheWay[i].add(page.toIList());
            replicas[i] = replicas[i].sending(page.toIList());
          case 5 when onTheWay[i].isNotEmpty:
            push(onTheWay[i].removeAt(0));
          case 6:
            hear(i);
          case 7:
            come(i);
          case 8:
            compacted = max(compacted, replicas[i].confirmed.seq);
        }
      }
      for (var round = 0; round < 3; round++) {
        for (var i = 0; i < 3; i++) {
          come(i);
          final all = replicas[i].unsent;
          replicas[i] = replicas[i].sending(all);
          push(all);
          hear(i);
        }
      }
      for (var i = 0; i < 3; i++) {
        hear(i);
        expect(replicas[i].pending, isEmpty);
        expect(flat(replicas[i].view), flat(replicas[0].view));
      }
    });
  }
}
