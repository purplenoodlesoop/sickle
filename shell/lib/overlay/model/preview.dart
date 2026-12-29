import "dart:typed_data";

import "package:freezed_annotation/freezed_annotation.dart";

part "preview.freezed.dart";

@freezed
abstract class PreviewRequest with _$PreviewRequest {
  const factory PreviewRequest(String tabId, double x, double y) =
      _PreviewRequest;
}

@freezed
sealed class TabPreview with _$TabPreview {
  const factory TabPreview.none() = TabPreviewNone;
  const factory TabPreview.shown(
    PreviewRequest at,
    Uint8List png,
    String title,
  ) = TabPreviewShown;
}
