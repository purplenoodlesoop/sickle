import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";
import "package:shell/settings/widget/theme_picker.dart";

class ThemeSection extends StatelessWidget {
  const ThemeSection({super.key});

  static const swatches = [
    "#9B8CFF",
    "#B14CFF",
    "#FF7A7A",
    "#FFB347",
    "#F2D96B",
    "#5BD39A",
    "#2E8B57",
    "#4FA3FF",
    "#2B6CB0",
    "#E07BC5",
    "#8E8E8E",
  ];

  @override
  Widget build(BuildContext context) {
    final current = context.state(spaceView);
    final api = context.state(host, listen: false);
    if (current == null) {
      return const SizedBox.shrink();
    }
    void set({
      String? base,
      bool? gradient,
      double? intensity,
      double? tint,
      double? vibrance,
      bool? contrast,
      double? grain,
      String? appearance,
    }) {
      unawaited(
        api.setTheme(
          ThemeEdit(
            base: base ?? current.themeBase,
            gradient: gradient ?? current.themeGradient,
            intensity: intensity ?? current.themeIntensity,
            tint: tint ?? current.themeTint,
            vibrance: vibrance ?? current.themeVibrance,
            contrast: contrast ?? current.themeContrast,
            grain: grain ?? current.themeGrain,
            appearance: appearance ?? current.themeAppearance,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("THEME"),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final hex in swatches)
              _Swatch(
                hex: hex,
                chosen:
                    current.themeCustom &&
                    current.themeBase.toUpperCase() == hex,
                onTap: () => set(base: hex),
              ),
            _Swatch(
              hex: null,
              chosen: !current.themeCustom,
              onTap: () => unawaited(api.resetTheme()),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: HueStrip(
                base: current.themeBase,
                onPicked: (hex) => set(base: hex),
              ),
            ),
            const SizedBox(width: 8),
            HexField(
              base: current.themeBase,
              onCommit: (hex) => set(base: hex),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SettingRow(
          label: "Gradient",
          control: SmallSwitch(
            value: current.themeGradient,
            onChanged: (value) => set(gradient: value),
          ),
        ),
        _SliderRow(
          label: "Intensity",
          value: current.themeIntensity,
          onChanged: (value) => set(intensity: value),
        ),
        _SliderRow(
          label: "Chrome tint",
          value: current.themeTint,
          onChanged: (value) => set(tint: value),
        ),
        _SliderRow(
          label: "Vibrance",
          value: current.themeVibrance,
          onChanged: (value) => set(vibrance: value),
        ),
        _SliderRow(
          label: "Grain",
          value: current.themeGrain,
          onChanged: (value) => set(grain: value),
        ),
        SettingRow(
          label: "High contrast",
          control: SmallSwitch(
            value: current.themeContrast,
            onChanged: (value) => set(contrast: value),
          ),
        ),
        SettingRow(
          label: "Appearance",
          control: Choice(
            value: current.themeAppearance,
            options: const {
              "dark": "Dark",
              "light": "Light",
              "system": "System",
            },
            onChanged: (value) => set(appearance: value),
          ),
        ),
        if (!Device.phone)
          Row(
            children: [
              TextButton(
                onPressed: current.themeCustom
                    ? () => unawaited(api.exportTheme())
                    : null,
                child: const Text("Export…"),
              ),
              TextButton(
                onPressed: () => unawaited(api.importTheme()),
                child: const Text("Import…"),
              ),
            ],
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.hex, required this.chosen, required this.onTap});

  final String? hex;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = hex;
    final color = value == null
        ? null
        : Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color ?? context.palette.raised,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: chosen ? context.palette.text : Colors.transparent,
            width: 2,
          ),
        ),
        child: color == null
            ? Icon(Icons.block, size: 14, color: context.palette.muted)
            : null,
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 90,
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
      Expanded(
        child: SliderTheme(
          data: SliderThemeData(
            activeTrackColor: context.palette.accent,
            thumbColor: context.palette.accent,
            inactiveTrackColor: context.palette.faint,
            trackHeight: 2,
          ),
          child: Slider(value: value.clamp(0, 1), onChanged: onChanged),
        ),
      ),
    ],
  );
}
