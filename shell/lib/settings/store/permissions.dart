import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";

final permissionsAsked = Event<void>();

final permissionSet = Event<(PermissionView, bool)>();

final permissionForgotten = Event<PermissionView>();

final permissions = Store<IList<PermissionView>>.accum((ctx) {
  Future<IList<PermissionView>> load() async {
    try {
      return (await ctx.read(host).sitePermissions()).toIList();
    } on Object catch (_) {
      return const IListConst([]);
    }
  }

  ctx
    ..on(permissionsAsked).restart((_) async* {
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(permissionSet).queue((change) async* {
      final (permission, granted) = change;
      await ctx
          .read(host)
          .setSitePermission(permission.host, permission.kind, granted);
      final awaited = await load();
      yield (_) => awaited;
    })
    ..on(permissionForgotten).queue((permission) async* {
      await ctx
          .read(host)
          .forgetSitePermission(permission.host, permission.kind);
      final awaited = await load();
      yield (_) => awaited;
    });
  permissionsAsked(ctx);
  return const IListConst([]);
});
