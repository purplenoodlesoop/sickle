import "dart:typed_data";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/overlay/model/preview.dart";
import "package:shell/overlay/store/preview.dart";
import "package:shell/overlay/widget/preview_card.dart";

final _pixel = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, //
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0, //
  0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x2B, 0x9E, 0x7C, 0x00, 0x00, //
  0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82, //
]);

Future<Rect> _cardRect(WidgetTester tester, PreviewRequest at) async {
  final scope = Scope(
    overrides: {
      preview.overrideWith(
        Store<TabPreview>.accum((_) => TabPreview.shown(at, _pixel, "Rainbow")),
      ),
    },
  );
  await tester.pumpWidget(
    Caffeine(
      scopeFactory: (_) => scope,
      child: const MaterialApp(
        home: SizedBox(width: 1000, height: 600, child: PreviewLayer()),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  return tester.getRect(find.byType(PreviewCard));
}

void main() {
  testWidgets("the card sits at the point the window asked for", (
    tester,
  ) async {
    final rect = await _cardRect(tester, const PreviewRequest("t1", 266, 300));
    expect(rect.left, 266);
    expect(rect.top, 300);
    expect(rect.width, PreviewLayer.width);
    expect(find.text("Rainbow"), findsOneWidget);
  });

  testWidgets("the card stays inside the overlay near the bottom", (
    tester,
  ) async {
    final rect = await _cardRect(tester, const PreviewRequest("t1", 266, 590));
    expect(rect.bottom, 600 - PreviewLayer.margin);
  });
}
