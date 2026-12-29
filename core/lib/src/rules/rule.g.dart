// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RuleMatch _$RuleMatchFromJson(Map<String, dynamic> json) => _RuleMatch(
  domain: json['domain'] as String?,
  pattern: json['pattern'] as String?,
  sourceApp: json['sourceApp'] as String?,
);

Map<String, dynamic> _$RuleMatchToJson(_RuleMatch instance) =>
    <String, dynamic>{
      'domain': ?instance.domain,
      'pattern': ?instance.pattern,
      'sourceApp': ?instance.sourceApp,
    };

_RuleTarget _$RuleTargetFromJson(Map<String, dynamic> json) => _RuleTarget(
  space: json['space'] as String,
  tier: $enumDecode(_$TierEnumMap, json['tier']),
  littleWindow: json['littleWindow'] as bool,
  folder: json['folder'] as String?,
);

Map<String, dynamic> _$RuleTargetToJson(_RuleTarget instance) =>
    <String, dynamic>{
      'space': instance.space,
      'tier': _$TierEnumMap[instance.tier]!,
      'littleWindow': instance.littleWindow,
      'folder': ?instance.folder,
    };

const _$TierEnumMap = {
  Tier.favorites: 'favorites',
  Tier.pinned: 'pinned',
  Tier.today: 'today',
};

_Rule _$RuleFromJson(Map<String, dynamic> json) => _Rule(
  id: json['id'] as String,
  match: RuleMatch.fromJson(json['match'] as Map<String, dynamic>),
  target: RuleTarget.fromJson(json['target'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RuleToJson(_Rule instance) => <String, dynamic>{
  'id': instance.id,
  'match': instance.match.toJson(),
  'target': instance.target.toJson(),
};
