import "dart:async";

import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:qr_flutter/qr_flutter.dart";
import "package:shell/app/theme.dart";
import "package:shell/core/core_port.dart";
import "package:sickle_core/sickle_core.dart" as core;

class SyncLinking extends StatefulWidget {
  const SyncLinking({super.key});

  @override
  State<SyncLinking> createState() => _SyncLinkingState();
}

class _SyncLinkingState extends State<SyncLinking> {
  core.LinkOffer? _offer;
  Timer? _ticking;

  @override
  void dispose() {
    _ticking?.cancel();
    super.dispose();
  }

  Future<void> _open() async {
    final syncer = context.state(corePort, listen: false).syncer;
    final offer = await syncer?.offer();
    if (!mounted || offer == null) {
      return;
    }
    setState(() => _offer = offer);
    _ticking?.cancel();
    _ticking = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        if (DateTime.now().isAfter(offer.expires)) {
          _offer = null;
          _ticking?.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final offer = _offer;
    if (offer == null) {
      return TextButton(
        onPressed: () => unawaited(_open()),
        child: const Text("Link a device…"),
      );
    }
    final left = offer.expires.difference(DateTime.now());
    final palette = context.palette;
    return Column(
      children: [
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: QrImageView(data: offer.code, size: 168),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          offer.pin.split("").join(" "),
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: 4,
            color: palette.text,
          ),
        ),
        Text(
          "Scan the code or enter the PIN on the other device. "
          "Expires in ${left.inMinutes}:"
          "${(left.inSeconds % 60).toString().padLeft(2, "0")}.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: palette.muted),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () =>
                  unawaited(Clipboard.setData(ClipboardData(text: offer.code))),
              child: const Text("Copy link code"),
            ),
            TextButton(
              onPressed: () => setState(() {
                _offer = null;
                _ticking?.cancel();
              }),
              child: const Text("Done"),
            ),
          ],
        ),
      ],
    );
  }
}
