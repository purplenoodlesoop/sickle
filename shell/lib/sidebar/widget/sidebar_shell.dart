import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/field_guard.dart";
import "package:shell/settings/widget/boosts_panel.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/sidebar/model/panel.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/widget/archive_panel.dart";
import "package:shell/sidebar/widget/sidebar_pane.dart";

class SidebarShell extends StatelessWidget {
  const SidebarShell({super.key});

  @override
  Widget build(BuildContext context) {
    final shown = context.state(panel);
    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (!FieldGuard.editing) {
              panelClosed(Caffeine.of(context));
            }
          },
        },
        child: Focus(
          autofocus: true,
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.08, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: switch (shown) {
                    Panel.none => const SidebarPane(key: ValueKey("pane")),
                    Panel.archive => const ArchivePanel(
                      key: ValueKey("archive"),
                    ),
                    Panel.settings => const SettingsPanel(
                      key: ValueKey("settings"),
                    ),
                    Panel.boosts => const BoostsPanel(key: ValueKey("boosts")),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
