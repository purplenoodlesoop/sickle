import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/store/drag.dart";
import "package:shell/sidebar/widget/drop_line.dart";

void main() {
  testWidgets("a drag over a drop line lights it up", (tester) async {
    final scope = Scope();
    await tester.pumpWidget(
      Caffeine(
        scopeFactory: (_) => scope,
        child: MaterialApp(
          home: Column(
            children: [
              Draggable<Dragged>(
                data: const Dragged.tab("a"),
                onDragStarted: () => scope.fire(dragStarted, null),
                onDragEnd: (_) => scope.fire(dragEnded, null),
                feedback: const SizedBox(width: 10, height: 10),
                child: const ColoredBox(
                  color: Colors.red,
                  child: SizedBox(width: 100, height: 40),
                ),
              ),
              const SizedBox(height: 40),
              const DropLine(spot: DropSpot(tier: TierKind.pinned, index: 0)),
            ],
          ),
        ),
      ),
    );
    final mark = find.byType(DropMark);
    expect(tester.widget<DropMark>(mark).active, isFalse);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Draggable<Dragged>)),
    );
    await tester.pump();
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(tester.widget<DropMark>(mark).armed, isTrue);
    await gesture.moveTo(tester.getCenter(mark));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(tester.widget<DropMark>(mark).active, isTrue);
    await gesture.up();
    await tester.pump();
  });
}
