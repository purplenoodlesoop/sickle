import "dart:async";
import "dart:ui";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:shell/app/sidebar_app.dart";
import "package:shell/core/core_port.dart";
import "package:shell/overlay/overlay_app.dart";

class SickleViews extends StatefulWidget {
  const SickleViews({required this.core, super.key});

  final CorePort core;

  @override
  State<SickleViews> createState() => _SickleViewsState();
}

class _SickleViewsState extends State<SickleViews> with WidgetsBindingObserver {
  static const _roles = MethodChannel("sickle/views");
  IMap<int, String> _known = const IMapConst({});
  Future<void> _syncing = Future.value();

  Iterable<FlutterView> get _views =>
      WidgetsBinding.instance.platformDispatcher.views;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _sync();

  void _sync() => _syncing = _syncing.then((_) => _assign());

  Future<void> _assign() async {
    final present = _views.map((v) => v.viewId).toSet();
    var next = _known.removeWhere((id, _) => !present.contains(id));
    for (final id in present.where((id) => !next.containsKey(id))) {
      final role = await _roles.invokeMethod<String>("role", id);
      if (role != null) {
        next = next.add(id, role);
      }
    }
    if (mounted && next != _known) {
      setState(() => _known = next);
    }
  }

  @override
  Widget build(BuildContext context) => ViewCollection(
    views: [
      for (final view in _views)
        if (_known[view.viewId] case final role?)
          View(
            key: ValueKey(view.viewId),
            view: view,
            child: role == "overlay"
                ? OverlayApp(view: view.viewId, core: widget.core)
                : SidebarApp(view: view.viewId, core: widget.core),
          ),
    ],
  );
}
