import "package:grpc/grpc.dart";
import "package:sickle_core/src/sync/link.dart";

extension SyncProblem on Object {
  String get syncProblem => switch (this) {
    LinkFailed(reason: LinkFailure.noCode) =>
      "No device is offering a link right now. Press Link a device… on the "
          "other device first.",
    LinkFailed(reason: LinkFailure.wrongCode) =>
      "That PIN didn't match. Check it on the other device and try again.",
    LinkFailed(reason: LinkFailure.expired) =>
      "The link expired. Show a new one on the other device.",
    LinkFailed(reason: LinkFailure.exhausted) =>
      "Too many tries. Show a new link on the other device.",
    FormatException() => "That isn't a Sickle link code.",
    GrpcError(:final code) when code == StatusCode.unavailable =>
      "Can't reach the sync server. Check the address and your connection.",
    GrpcError(:final message) =>
      "The sync server refused: ${message ?? "unknown error"}.",
    _ => "Something went wrong: $this",
  };
}
