// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Folder _$FolderFromJson(Map<String, dynamic> json) => _Folder(
  id: json['id'] as String,
  name: json['name'] as String,
  collapsed: json['collapsed'] as bool? ?? false,
  items: json['items'] == null
      ? const IListConst([])
      : IList<Item>.fromJson(
          json['items'],
          (value) => Item.fromJson(value as Map<String, dynamic>),
        ),
);

Map<String, dynamic> _$FolderToJson(_Folder instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'collapsed': instance.collapsed,
  'items': instance.items.toJson((value) => value.toJson()),
};

_ItemWire _$ItemWireFromJson(Map<String, dynamic> json) => _ItemWire(
  tab: json['tab'] == null
      ? null
      : Payload<Tab>.fromJson(
          json['tab'] as Map<String, dynamic>,
          (value) => Tab.fromJson(value as Map<String, dynamic>),
        ),
  folder: json['folder'] == null
      ? null
      : Payload<Folder>.fromJson(
          json['folder'] as Map<String, dynamic>,
          (value) => Folder.fromJson(value as Map<String, dynamic>),
        ),
  split: json['split'] == null
      ? null
      : Payload<Split>.fromJson(
          json['split'] as Map<String, dynamic>,
          (value) => Split.fromJson(value as Map<String, dynamic>),
        ),
);

Map<String, dynamic> _$ItemWireToJson(_ItemWire instance) => <String, dynamic>{
  'tab': ?instance.tab?.toJson((value) => value.toJson()),
  'folder': ?instance.folder?.toJson((value) => value.toJson()),
  'split': ?instance.split?.toJson((value) => value.toJson()),
};
