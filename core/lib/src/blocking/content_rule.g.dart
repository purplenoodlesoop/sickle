// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContentTrigger _$ContentTriggerFromJson(
  Map<String, dynamic> json,
) => _ContentTrigger(
  urlFilter: json['url-filter'] as String,
  caseSensitive: json['url-filter-is-case-sensitive'] as bool?,
  resourceType: json['resource-type'] == null
      ? null
      : IList<String>.fromJson(
          json['resource-type'],
          (value) => value as String,
        ),
  loadType: json['load-type'] == null
      ? null
      : IList<String>.fromJson(json['load-type'], (value) => value as String),
  ifDomain: json['if-domain'] == null
      ? null
      : IList<String>.fromJson(json['if-domain'], (value) => value as String),
  unlessDomain: json['unless-domain'] == null
      ? null
      : IList<String>.fromJson(
          json['unless-domain'],
          (value) => value as String,
        ),
);

Map<String, dynamic> _$ContentTriggerToJson(_ContentTrigger instance) =>
    <String, dynamic>{
      'url-filter': instance.urlFilter,
      'url-filter-is-case-sensitive': ?instance.caseSensitive,
      'resource-type': ?instance.resourceType?.toJson((value) => value),
      'load-type': ?instance.loadType?.toJson((value) => value),
      'if-domain': ?instance.ifDomain?.toJson((value) => value),
      'unless-domain': ?instance.unlessDomain?.toJson((value) => value),
    };

_ContentAction _$ContentActionFromJson(Map<String, dynamic> json) =>
    _ContentAction(
      type: json['type'] as String,
      selector: json['selector'] as String?,
    );

Map<String, dynamic> _$ContentActionToJson(_ContentAction instance) =>
    <String, dynamic>{'type': instance.type, 'selector': ?instance.selector};

_ContentRule _$ContentRuleFromJson(Map<String, dynamic> json) => _ContentRule(
  trigger: ContentTrigger.fromJson(json['trigger'] as Map<String, dynamic>),
  action: ContentAction.fromJson(json['action'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ContentRuleToJson(_ContentRule instance) =>
    <String, dynamic>{
      'trigger': instance.trigger.toJson(),
      'action': instance.action.toJson(),
    };
