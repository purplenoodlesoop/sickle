import "package:flutter/widgets.dart";
import "package:shell/bridge/sidebar.g.dart";

bool sameView(Object? a, Object? b) {
  if (identical(a, b)) {
    return true;
  }
  return switch ((a, b)) {
    (final TabView x, final TabView y) => sameView(x.encode(), y.encode()),
    (final ItemView x, final ItemView y) => sameView(x.encode(), y.encode()),
    (final List<Object?> x, final List<Object?> y) =>
      x.length == y.length &&
          Iterable<int>.generate(x.length).every((i) => sameView(x[i], y[i])),
    (final (Object?, Object?) x, final (Object?, Object?) y) =>
      sameView(x.$1, y.$1) && sameView(x.$2, y.$2),
    _ => a == b,
  };
}

class RowMemo {
  final _rows = <String, (Object? key, Widget widget)>{};

  Widget row(String id, Object? key, Widget Function() build) {
    final cached = _rows[id];
    if (cached != null && sameView(cached.$1, key)) {
      return cached.$2;
    }
    final built = build();
    _rows[id] = (key, built);
    return built;
  }

  void keep(Iterable<String> ids) {
    final wanted = ids.toSet();
    _rows.removeWhere((id, _) => !wanted.contains(id));
  }
}
