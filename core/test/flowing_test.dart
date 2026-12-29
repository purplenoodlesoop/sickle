import "dart:async";

import "package:sickle_core/src/sync/remote.dart";
import "package:test/test.dart";

void main() {
  test("a listener that is busy never holds up the source", () async {
    var pauses = 0;
    final source = StreamController<int>(onPause: () => pauses += 1);
    [1, 2, 3].forEach(source.add);
    unawaited(source.close());
    final heard = <int>[];
    await for (final event in source.stream.flowing) {
      await Future<void>.delayed(Duration.zero);
      heard.add(event);
    }
    expect(heard, [1, 2, 3]);
    expect(pauses, 0);
  });
}
