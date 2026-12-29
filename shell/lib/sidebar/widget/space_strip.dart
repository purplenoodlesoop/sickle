import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/panel.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/widget/action_menu.dart";
import "package:shell/sidebar/widget/flight_layer.dart";
import "package:shell/sidebar/widget/pressable.dart";
import "package:shell/sidebar/widget/space_icon.dart";
import "package:shell/sidebar/widget/text_prompt.dart";

class SpaceStrip extends StatelessWidget {
  const SpaceStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.state(spaceView);
    final private = context.state(isPrivate);
    final all = private
        ? const <SpaceSummary>[]
        : context.state(spaces).where((s) => !s.archived);
    final api = context.state(host, listen: false);
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.palette.faint, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _SlidingStrip(
                spaces: all.toList(),
                activeId: current?.spaceId,
              ),
            ),
          ),
          if (!private) ...[
            _IconButton(
              icon: Icons.add,
              tooltip: "New Space",
              onTap: () => _create(context, api),
            ),
            RowAnchor(
              id: FlightScope.archiveAnchor,
              tier: TierKind.today,
              child: ArchivePulse(
                child: _IconButton(
                  icon: Icons.inventory_2_outlined,
                  tooltip: "Archived tabs",
                  onTap: () =>
                      panelToggled(Caffeine.of(context), Panel.archive),
                ),
              ),
            ),
          ],
          if (private && Device.phone)
            _IconButton(
              icon: Icons.logout,
              tooltip: "Leave private Space",
              onTap: () {
                final home = context
                    .state(spaces, listen: false)
                    .where((s) => !s.archived)
                    .firstOrNull;
                if (home != null) {
                  unawaited(api.switchSpace(home.id));
                }
              },
            ),
          if (!Device.phone)
            _IconButton(
              icon: Icons.auto_fix_high,
              tooltip: "Boosts for this site",
              onTap: () => panelToggled(Caffeine.of(context), Panel.boosts),
            ),
          _IconButton(
            icon: Icons.tune,
            tooltip: "Settings",
            onTap: () => panelToggled(Caffeine.of(context), Panel.settings),
          ),
        ],
      ),
    );
  }

  Future<void> _create(BuildContext context, SidebarHost api) async {
    final name = await askText(
      context,
      title: "New Space",
      confirm: "Create",
      hint: "Name",
    );
    if (name != null && name.trim().isNotEmpty) {
      await api.createSpace(name.trim());
    }
  }
}

class _SlidingStrip extends StatelessWidget {
  const _SlidingStrip({required this.spaces, required this.activeId});

  static const width = 32.0;
  static const gap = 4.0;

  final List<SpaceSummary> spaces;
  final String? activeId;

  @override
  Widget build(BuildContext context) {
    final index = spaces.indexWhere((s) => s.id == activeId);
    return Stack(
      children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          left: index < 0 ? 0 : index * (width + gap),
          top: 0,
          width: width,
          height: 28,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 70),
            opacity: index < 0 ? 0 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.palette.selected,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        Row(
          spacing: gap,
          children: [
            for (final space in spaces)
              _SpaceButton(space: space, active: space.id == activeId),
          ],
        ),
      ],
    );
  }
}

class _SpaceButton extends StatelessWidget {
  const _SpaceButton({required this.space, required this.active});

  final SpaceSummary space;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Tooltip(
      message: space.name,
      child: GestureDetector(
        onSecondaryTapUp: (details) =>
            _menu(context, api, details.globalPosition),
        onLongPressStart: (details) =>
            _menu(context, api, details.globalPosition),
        child: Pressable(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => api.switchSpace(space.id),
            child: SizedBox(
              width: _SlidingStrip.width,
              height: 28,
              child: Center(
                child: SpaceIcon(
                  space.icon,
                  color: active ? context.palette.text : context.palette.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context, SidebarHost api, Offset at) async {
    await showActionMenu(context, at, [
      PopupMenuItem(
        value: () => _rename(context, api),
        child: const Text("Rename"),
      ),
      PopupMenuItem(
        value: () => _icon(context, api),
        child: const Text("Change icon…"),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: () => api.archiveSpace(space.id),
        child: const Text("Archive Space"),
      ),
    ]);
  }

  Future<void> _rename(BuildContext context, SidebarHost api) async {
    final name = await askText(
      context,
      title: "Rename Space",
      confirm: "Rename",
      initial: space.name,
    );
    if (name != null && name.trim().isNotEmpty) {
      await api.renameSpace(space.id, name.trim());
    }
  }

  Future<void> _icon(BuildContext context, SidebarHost api) async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text("Space icon"),
        children: [
          Wrap(
            children: [
              for (final name in SpaceIcon.names)
                IconButton(
                  icon: SpaceIcon(name, size: 20),
                  onPressed: () => Navigator.of(context).pop(name),
                ),
            ],
          ),
        ],
      ),
    );
    if (chosen != null) {
      await api.setSpaceIcon(space.id, chosen);
    }
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Pressable(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: context.palette.muted),
        ),
      ),
    ),
  );
}
