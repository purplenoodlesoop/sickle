import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

void main() {
  test("what reads as an address opens, everything else is searched", () {
    expect(
      const Address("https://a.example/x").resolved,
      "https://a.example/x",
    );
    expect(const Address("a.example/x").resolved, "https://a.example/x");
    expect(const Address("localhost:8080").resolved, "http://localhost:8080");
    expect(
      const Address(" rust book ").resolved,
      "https://www.google.com/search?q=rust+book",
    );
    expect(
      const Address("example.").resolved,
      "https://www.google.com/search?q=example.",
    );
  });
}
