import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/sync/engine.dart";

part "profile.freezed.dart";
part "profile.g.dart";

@freezed
abstract class SyncProfile with _$SyncProfile {
  const factory SyncProfile({
    required String server,
    required String key,
    required String device,
    required String seed,
    required String name,
    @Default(Replica.empty) Replica replica,
    @Default(0) int compacted,
  }) = _SyncProfile;

  factory SyncProfile.fromJson(Map<String, Object?> json) =>
      _$SyncProfileFromJson(json);
}

@freezed
abstract class Peer with _$Peer {
  const factory Peer({
    required String id,
    required String name,
    required DateTime lastSeen,
    required bool me,
  }) = _Peer;
}

@freezed
sealed class SyncStatus with _$SyncStatus {
  const factory SyncStatus.off({String? note}) = SyncOff;
  const factory SyncStatus.working(String server) = SyncWorking;
  const factory SyncStatus.live(String server, IList<Peer> peers) = SyncLive;
  const factory SyncStatus.failed(String server, String problem) = SyncFailed;
}

@freezed
abstract class LinkOffer with _$LinkOffer {
  const factory LinkOffer({
    required String pin,
    required String code,
    required DateTime expires,
  }) = _LinkOffer;
}

@freezed
abstract class LinkCode with _$LinkCode {
  const LinkCode._();

  const factory LinkCode({required Uri server, required String key}) =
      _LinkCode;

  static LinkCode? parse(String text) {
    final uri = Uri.tryParse(text.trim());
    final server = uri?.queryParameters["server"];
    final key = uri?.queryParameters["key"];
    if (uri == null ||
        uri.scheme != "sickle" ||
        uri.host != "link" ||
        server == null ||
        key == null) {
      return null;
    }
    return LinkCode(server: Uri.parse(server), key: key);
  }

  String get text => Uri(
    scheme: "sickle",
    host: "link",
    queryParameters: {"server": server.toString(), "key": key},
  ).toString();
}
