import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/overlay/store/switcher.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

class SwitcherPanel extends StatelessWidget {
  const SwitcherPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.state(switcher);
    final tabs = state.tabs.take(switcherShown).toList();
    return Center(
      child: GestureDetector(
        onTap: () {},
        child: Material(
          color: context.palette.background,
          elevation: 24,
          shadowColor: Colors.black54,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, tab) in tabs.indexed)
                  _SwitcherTile(tab: tab, selected: index == state.index),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitcherTile extends StatelessWidget {
  const _SwitcherTile({required this.tab, required this.selected});

  final TabView tab;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final png = context.state(previews)[tab.id];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: 150,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: selected ? context.palette.selected : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.palette.raised,
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: png == null
                    ? Center(child: TabIcon(tab: tab))
                    : Image.memory(
                        png,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        gaplessPlayback: true,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              TabIcon(tab: tab),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tab.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: context.palette.text),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
