import "dart:convert";
import "dart:io";

import "package:caffeine/caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/core/core_event.dart";
import "package:sickle_core/sickle_core.dart" as core;

void main() {
  test("every event Swift sends decodes and applies", () async {
    final events =
        (jsonDecode(File("test/fixtures/events.json").readAsStringSync())
                as List<Object?>)
            .cast<Json>();
    final scope = Scope()
      ..read(core.world)
      ..read(core.engineCommands);
    await scope.fire(core.stateLoaded, core.State.initial("space")).settled;
    final kinds = <String>{};
    for (final json in events) {
      final event = CoreEvent.of(json);
      kinds.add(event.kind);
      await event.fire(scope).settled;
    }
    expect(kinds, hasLength(71));
  });

  test("an unknown event is refused, not ignored", () {
    expect(
      () => const CoreEvent("nothing", {}).fire(Scope()),
      throwsFormatException,
    );
  });
}
