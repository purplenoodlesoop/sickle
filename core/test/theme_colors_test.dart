import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

void main() {
  const themes = <String, SpaceTheme?>{
    "nil": null,
    "standard": SpaceTheme.standard,
    "incognito": SpaceTheme.incognito,
    "vivid": SpaceTheme(
      base: "#FF3B30",
      gradient: true,
      intensity: 0.8,
      tint: 0.9,
      vibrance: 0.9,
    ),
    "muted": SpaceTheme(
      base: "#34C759",
      gradient: true,
      intensity: 0.3,
      tint: 0.2,
      vibrance: 0.1,
      appearance: ThemeAppearance.light,
    ),
    "blue": SpaceTheme(base: "#0A84FF", tint: 0.7, vibrance: 0.6),
    "bad": SpaceTheme(
      base: "nothex",
      gradient: true,
      intensity: 1,
      tint: 1,
      vibrance: 1,
    ),
  };
  const expected = {
    "nil": ("#2C293D", "#2C293D", "#E5E2F7", "#E5E2F7"),
    "standard": ("#2C293D", "#2C293D", "#E5E2F7", "#E5E2F7"),
    "incognito": ("#000000", "#000000", "#000000", "#000000"),
    "vivid": ("#B32E27", "#DE1409", "#FC7770", "#FE7068"),
    "muted": ("#151715", "#16271A", "#F2F4F3", "#E8F3EB"),
    "blue": ("#11385E", "#11385E", "#ABD1F8", "#ABD1F8"),
    "bad": ("#877ADC", "#877ADC", "#A99CFD", "#A99CFD"),
  };

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    test("the $name theme paints as the Mac app paints it", () {
      final (darkTop, darkEnd, lightTop, lightEnd) = expected[name]!;
      expect(ThemeColors.background(theme, dark: true).hex, darkTop);
      expect(ThemeColors.backgroundEnd(theme, dark: true).hex, darkEnd);
      expect(ThemeColors.background(theme, dark: false).hex, lightTop);
      expect(ThemeColors.backgroundEnd(theme, dark: false).hex, lightEnd);
    });
  }
}
