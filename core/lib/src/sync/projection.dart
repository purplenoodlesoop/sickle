import "dart:convert";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

typedef Values = IMap<String, Object?>;

/// Plain JSON already made from a record, kept on the record itself: the
/// state's unchanged tabs, visits and rules are the same objects from one
/// change to the next, so only what changed is converted again.
final _plainOf = Expando<(String, Object?)>("plain");

/// The visit made from a synced entry, kept on the entry, so adopting another
/// device's change does not parse every visit in a long history again. Visits
/// come out oldest first, the order the history keeps them in when it grows.
final _visitOf = Expando<HistoryEntry>("visit");

extension Sharing on State {
  Values get shared {
    final values = <String, Object?>{};
    void put(String key, Object? value) => values[key] = value.plain;
    void keep(
      String key,
      Object source,
      Object? Function() value, [
      String where = "",
    ]) {
      final known = _plainOf[source];
      if (known != null && known.$1 == where) {
        values[key] = known.$2;
        return;
      }
      final made = value().plain;
      _plainOf[source] = (where, made);
      values[key] = made;
    }

    void order(String container, Iterable<String> ids) =>
        values["order:$container"] = ids.toList();

    void walk(IList<Item> items, Place place) {
      order(place.container, items.map((item) => item.id));
      for (final item in items) {
        switch (item) {
          case TabItem(:final tab):
            keep(
              "tab:${tab.id}",
              tab,
              () => {"tab": tab.wire, ...place.json},
              place.key,
            );
          case FolderItem(:final folder):
            put("folder:${folder.id}", {
              "folder": {"id": folder.id, "name": folder.name},
              ...place.json,
            });
            walk(folder.items, place.inside("folder/${folder.id}"));
          case SplitItem(:final split):
            put("split:${split.id}", {
              "split": {
                "id": split.id,
                "layout": split.layout.name,
                "fractions": split.fractions.toList(),
              },
              ...place.json,
            });
            final panes = place.inside("split/${split.id}");
            order(panes.container, split.panes.map((tab) => tab.id));
            for (final pane in split.panes) {
              keep(
                "tab:${pane.id}",
                pane,
                () => {"tab": pane.wire, ...panes.json},
                panes.key,
              );
            }
        }
      }
    }

    final synced = spaces.where((space) => !space.isPrivate).toIList();
    order("spaces", synced.map((space) => space.id));
    for (final space in synced) {
      put("space:${space.id}", space.wire);
      walk(space.pinned, Place.root(space.id, Tier.pinned));
      walk(space.today, Place.root(space.id, Tier.today));
    }
    order("favorites", favorites.map((tab) => tab.id));
    for (final tab in favorites) {
      keep(
        "tab:${tab.id}",
        tab,
        () => {"tab": tab.wire, ...const Place.favorites().json},
        const Place.favorites().key,
      );
    }
    for (final archived in archive) {
      keep("archived:${archived.tab.id}", archived, archived.toJson);
    }
    order("rules", rules.map((rule) => rule.id));
    for (final rule in rules) {
      keep("rule:${rule.id}", rule, rule.toJson);
    }
    for (final entry in history) {
      keep("visit:${entry.url}", entry, entry.toJson);
    }
    return values.lock;
  }
}

final class Place {
  const Place(this.container, this.space, this.tier);

  const Place.favorites() : this("favorites", null, Tier.favorites);

  factory Place.root(String space, Tier tier) =>
      Place("space/$space/${tier.name}", space, tier);

  factory Place.fromJson(Map<String, Object?> json) => Place(
    json["in"]! as String,
    json["space"] as String?,
    Tier.values.byName(json["tier"]! as String),
  );

  final String container;
  final String? space;
  final Tier tier;

  Place inside(String container) => Place(container, space, tier);

  String get key => "$container|${space ?? ""}|${tier.name}";

  Map<String, Object?> get json => {
    "in": container,
    "space": ?space,
    "tier": tier.name,
  };
}

extension Plain on Object? {
  Object? get plain => jsonDecode(jsonEncode(this));
}

extension TabWire on Tab {
  static const _local = {"scrollY"};

  Map<String, Object?> get wire =>
      toJson()..removeWhere((key, _) => _local.contains(key));

  static Tab from(Map<String, Object?> json) =>
      Tab.fromJson((json["tab"]! as Map).cast<String, Object?>());
}

extension SpaceWire on Space {
  static const _local = {
    "pinned",
    "today",
    "selected",
    "sidebarWidth",
    "private",
  };

  Map<String, Object?> get wire =>
      toJson()..removeWhere((key, _) => _local.contains(key));
}

extension FolderWire on Folder {
  static Folder from(Map<String, Object?> json, IList<Item> items) =>
      Folder.fromJson({
        ...(json["folder"]! as Map).cast<String, Object?>(),
        "items": const <Object?>[],
      }).withItems(items);
}

extension SplitWire on Split {
  static Split from(Map<String, Object?> json, IList<Tab> panes) {
    final split = (json["split"]! as Map).cast<String, Object?>();
    return Split(
      id: split["id"]! as String,
      panes: panes,
      layout: SplitLayout.values.byName(split["layout"]! as String),
      focused: panes.firstOrNull?.id,
      fractions: (split["fractions"]! as List)
          .map((f) => (f! as num).toDouble())
          .toIList(),
    );
  }
}

extension Rebuilding on Values {
  State get rebuilt {
    final byContainer = <String, List<(String, Map<String, Object?>)>>{};
    final spaceIds = _ordered("spaces", _ids("space:"));
    final folderIds = _ids("folder:");
    final splitIds = _ids("split:");

    bool valid(String container) {
      final parts = container.split("/");
      return switch (parts) {
        ["favorites"] => true,
        ["space", final space, _] => spaceIds.contains(space),
        ["folder", final folder] => folderIds.contains(folder),
        ["split", final split] => splitIds.contains(split),
        _ => false,
      };
    }

    String fallback(Place place) {
      final space = place.space;
      if (space != null && spaceIds.contains(space)) {
        return "space/$space/${place.tier == Tier.pinned ? "pinned" : "today"}";
      }
      return spaceIds.isEmpty ? "favorites" : "space/${spaceIds.first}/today";
    }

    for (final MapEntry(:key, :value) in entries) {
      final kind = key.split(":").first;
      if (!const {"tab", "folder", "split"}.contains(kind) || value is! Map) {
        continue;
      }
      final json = value.cast<String, Object?>();
      final place = Place.fromJson(json);
      final container = valid(place.container)
          ? place.container
          : fallback(place);
      byContainer.putIfAbsent(container, () => []).add((key, json));
    }

    List<(String, Map<String, Object?>)> children(String container) {
      final found = byContainer[container] ?? const [];
      final order = _list("order:$container");
      final ids = {
        for (final (key, _) in found) key.split(":").skip(1).join(":"): key,
      };
      final ranked = [
        for (final id in order)
          if (ids.containsKey(id)) id,
        ...(ids.keys.where((id) => !order.contains(id)).toList()..sort()),
      ];
      return [
        for (final id in ranked)
          found.firstWhere((entry) => entry.$1 == ids[id]),
      ];
    }

    IList<Tab> tabsIn(String container) => [
      for (final (key, json) in children(container))
        if (key.startsWith("tab:")) TabWire.from(json),
    ].lock;

    IList<Item> itemsIn(String container, Set<String> seen) => [
      for (final (key, json) in children(container))
        if (key.startsWith("tab:"))
          Item.tab(TabWire.from(json))
        else if (key.startsWith("folder:") && seen.add(key))
          Item.folder(
            FolderWire.from(json, itemsIn("folder/${key.suffix}", seen)),
          )
        else if (key.startsWith("split:"))
          Item.split(SplitWire.from(json, tabsIn("split/${key.suffix}"))),
    ].lock;

    return State(
      spaces: [
        for (final id in spaceIds)
          Space.fromJson({
            ...(this["space:$id"]! as Map).cast<String, Object?>(),
            "pinned": const <Object?>[],
            "today": const <Object?>[],
          }).copyWith(
            pinned: itemsIn("space/$id/pinned", {}),
            today: itemsIn("space/$id/today", {}),
          ),
      ].lock,
      favorites: tabsIn("favorites"),
      archive: [
        for (final MapEntry(:key, :value) in entries)
          if (key.startsWith("archived:") && value is Map)
            ArchivedTab.fromJson(value.cast<String, Object?>()),
      ].lock,
      rules: [
        for (final id in _ordered("rules", _ids("rule:")))
          Rule.fromJson((this["rule:$id"]! as Map).cast<String, Object?>()),
      ].lock,
      history: ([
        for (final MapEntry(:key, :value) in entries)
          if (key.startsWith("visit:") && value is Map)
            _visitOf[value] ??= HistoryEntry.fromJson(
              value.cast<String, Object?>(),
            ),
      ]..sort((a, b) => a.visitedAt.compareTo(b.visitedAt))).lock,
    );
  }

  Set<String> _ids(String prefix) => {
    for (final key in keys)
      if (key.startsWith(prefix)) key.substring(prefix.length),
  };

  List<String> _list(String key) => switch (this[key]) {
    final List<Object?> ids => ids.whereType<String>().toList(),
    _ => const [],
  };

  List<String> _ordered(String orderKey, Set<String> ids) {
    final order = _list("order:$orderKey");
    return [
      for (final id in order)
        if (ids.contains(id)) id,
      ...(ids.where((id) => !order.contains(id)).toList()..sort()),
    ];
  }
}

extension on String {
  String get suffix => split(":").skip(1).join(":");
}
