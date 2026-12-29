import "package:flutter_test/flutter_test.dart";
import "package:shell/command_bar/store/suggester.dart";

void main() {
  test("Google's reply with its trailing parts gives its phrases", () {
    final body = [
      '["how to p",["how to poop","how to pray","how to p",',
      '"how to paint","how to pee"],[],',
      '{"google:suggestsubtypes":[[512],[512],[512],[512],[512]]}]',
    ].join();
    expect(suggestions(body, "how to p").toList(), [
      "how to poop",
      "how to pray",
      "how to paint",
      "how to pee",
    ]);
  });

  test("a reply of query and phrases alone still works", () {
    expect(suggestions('["a",["ab","ac"]]', "a").toList(), ["ab", "ac"]);
  });

  test("anything else gives nothing", () {
    expect(suggestions("{}", "a"), isEmpty);
  });
}
