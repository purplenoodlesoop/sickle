import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/app/device.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:sickle_core/sickle_core.dart" as core;

extension HitResult on core.SearchHit {
  CommandResult get result => CommandResult(
    id: id,
    kind: ResultKind.values.byName(kind.name),
    title: title,
    subtitle: subtitle,
  );
}

extension HitResults on core.SearchEntries {
  IList<CommandResult> resultsFor(String query) => results(
    query,
    catalog: core.CommandCatalog(phone: Device.phone),
  ).map((hit) => hit.result).toIList();
}
