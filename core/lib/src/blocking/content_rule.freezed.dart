// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentTrigger {

@JsonKey(name: "url-filter") String get urlFilter;@JsonKey(name: "url-filter-is-case-sensitive") bool? get caseSensitive;@JsonKey(name: "resource-type") IList<String>? get resourceType;@JsonKey(name: "load-type") IList<String>? get loadType;@JsonKey(name: "if-domain") IList<String>? get ifDomain;@JsonKey(name: "unless-domain") IList<String>? get unlessDomain;
/// Create a copy of ContentTrigger
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentTriggerCopyWith<ContentTrigger> get copyWith => _$ContentTriggerCopyWithImpl<ContentTrigger>(this as ContentTrigger, _$identity);

  /// Serializes this ContentTrigger to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentTrigger;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentTrigger&&(identical(other.urlFilter, _this.urlFilter) || other.urlFilter == _this.urlFilter)&&(identical(other.caseSensitive, _this.caseSensitive) || other.caseSensitive == _this.caseSensitive)&&const DeepCollectionEquality().equals(other.resourceType, _this.resourceType)&&const DeepCollectionEquality().equals(other.loadType, _this.loadType)&&const DeepCollectionEquality().equals(other.ifDomain, _this.ifDomain)&&const DeepCollectionEquality().equals(other.unlessDomain, _this.unlessDomain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentTrigger;
  return Object.hash(runtimeType,_this.urlFilter,_this.caseSensitive,const DeepCollectionEquality().hash(_this.resourceType),const DeepCollectionEquality().hash(_this.loadType),const DeepCollectionEquality().hash(_this.ifDomain),const DeepCollectionEquality().hash(_this.unlessDomain));
}

@override
String toString() {
  final _this = this as ContentTrigger;
  return 'ContentTrigger(urlFilter: ${_this.urlFilter}, caseSensitive: ${_this.caseSensitive}, resourceType: ${_this.resourceType}, loadType: ${_this.loadType}, ifDomain: ${_this.ifDomain}, unlessDomain: ${_this.unlessDomain})';
}


}

/// @nodoc
abstract mixin class $ContentTriggerCopyWith<$Res>  {
  factory $ContentTriggerCopyWith(ContentTrigger value, $Res Function(ContentTrigger) _then) = _$ContentTriggerCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "url-filter") String urlFilter,@JsonKey(name: "url-filter-is-case-sensitive") bool? caseSensitive,@JsonKey(name: "resource-type") IList<String>? resourceType,@JsonKey(name: "load-type") IList<String>? loadType,@JsonKey(name: "if-domain") IList<String>? ifDomain,@JsonKey(name: "unless-domain") IList<String>? unlessDomain
});




}
/// @nodoc
class _$ContentTriggerCopyWithImpl<$Res>
    implements $ContentTriggerCopyWith<$Res> {
  _$ContentTriggerCopyWithImpl(this._self, this._then);

  final ContentTrigger _self;
  final $Res Function(ContentTrigger) _then;

/// Create a copy of ContentTrigger
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? urlFilter = null,Object? caseSensitive = freezed,Object? resourceType = freezed,Object? loadType = freezed,Object? ifDomain = freezed,Object? unlessDomain = freezed,}) {
  return _then(ContentTrigger(
urlFilter: null == urlFilter ? _self.urlFilter : urlFilter // ignore: cast_nullable_to_non_nullable
as String,caseSensitive: freezed == caseSensitive ? _self.caseSensitive : caseSensitive // ignore: cast_nullable_to_non_nullable
as bool?,resourceType: freezed == resourceType ? _self.resourceType : resourceType // ignore: cast_nullable_to_non_nullable
as IList<String>?,loadType: freezed == loadType ? _self.loadType : loadType // ignore: cast_nullable_to_non_nullable
as IList<String>?,ifDomain: freezed == ifDomain ? _self.ifDomain : ifDomain // ignore: cast_nullable_to_non_nullable
as IList<String>?,unlessDomain: freezed == unlessDomain ? _self.unlessDomain : unlessDomain // ignore: cast_nullable_to_non_nullable
as IList<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentTrigger].
extension ContentTriggerPatterns on ContentTrigger {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentTrigger value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentTrigger() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentTrigger value)  $default,){
final _that = this;
switch (_that) {
case _ContentTrigger():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentTrigger value)?  $default,){
final _that = this;
switch (_that) {
case _ContentTrigger() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "url-filter")  String urlFilter, @JsonKey(name: "url-filter-is-case-sensitive")  bool? caseSensitive, @JsonKey(name: "resource-type")  IList<String>? resourceType, @JsonKey(name: "load-type")  IList<String>? loadType, @JsonKey(name: "if-domain")  IList<String>? ifDomain, @JsonKey(name: "unless-domain")  IList<String>? unlessDomain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentTrigger() when $default != null:
return $default(_that.urlFilter,_that.caseSensitive,_that.resourceType,_that.loadType,_that.ifDomain,_that.unlessDomain);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "url-filter")  String urlFilter, @JsonKey(name: "url-filter-is-case-sensitive")  bool? caseSensitive, @JsonKey(name: "resource-type")  IList<String>? resourceType, @JsonKey(name: "load-type")  IList<String>? loadType, @JsonKey(name: "if-domain")  IList<String>? ifDomain, @JsonKey(name: "unless-domain")  IList<String>? unlessDomain)  $default,) {final _that = this;
switch (_that) {
case _ContentTrigger():
return $default(_that.urlFilter,_that.caseSensitive,_that.resourceType,_that.loadType,_that.ifDomain,_that.unlessDomain);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "url-filter")  String urlFilter, @JsonKey(name: "url-filter-is-case-sensitive")  bool? caseSensitive, @JsonKey(name: "resource-type")  IList<String>? resourceType, @JsonKey(name: "load-type")  IList<String>? loadType, @JsonKey(name: "if-domain")  IList<String>? ifDomain, @JsonKey(name: "unless-domain")  IList<String>? unlessDomain)?  $default,) {final _that = this;
switch (_that) {
case _ContentTrigger() when $default != null:
return $default(_that.urlFilter,_that.caseSensitive,_that.resourceType,_that.loadType,_that.ifDomain,_that.unlessDomain);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentTrigger implements ContentTrigger {
  const _ContentTrigger({@JsonKey(name: "url-filter") required this.urlFilter, @JsonKey(name: "url-filter-is-case-sensitive") this.caseSensitive, @JsonKey(name: "resource-type") this.resourceType, @JsonKey(name: "load-type") this.loadType, @JsonKey(name: "if-domain") this.ifDomain, @JsonKey(name: "unless-domain") this.unlessDomain});
  factory _ContentTrigger.fromJson(Map<String, dynamic> json) => _$ContentTriggerFromJson(json);

@override@JsonKey(name: "url-filter") final  String urlFilter;
@override@JsonKey(name: "url-filter-is-case-sensitive") final  bool? caseSensitive;
@override@JsonKey(name: "resource-type") final  IList<String>? resourceType;
@override@JsonKey(name: "load-type") final  IList<String>? loadType;
@override@JsonKey(name: "if-domain") final  IList<String>? ifDomain;
@override@JsonKey(name: "unless-domain") final  IList<String>? unlessDomain;

/// Create a copy of ContentTrigger
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentTriggerCopyWith<_ContentTrigger> get copyWith => __$ContentTriggerCopyWithImpl<_ContentTrigger>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentTriggerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentTrigger&&(identical(other.urlFilter, urlFilter) || other.urlFilter == urlFilter)&&(identical(other.caseSensitive, caseSensitive) || other.caseSensitive == caseSensitive)&&const DeepCollectionEquality().equals(other.resourceType, resourceType)&&const DeepCollectionEquality().equals(other.loadType, loadType)&&const DeepCollectionEquality().equals(other.ifDomain, ifDomain)&&const DeepCollectionEquality().equals(other.unlessDomain, unlessDomain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,urlFilter,caseSensitive,const DeepCollectionEquality().hash(resourceType),const DeepCollectionEquality().hash(loadType),const DeepCollectionEquality().hash(ifDomain),const DeepCollectionEquality().hash(unlessDomain));
}

@override
String toString() {
    return 'ContentTrigger(urlFilter: $urlFilter, caseSensitive: $caseSensitive, resourceType: $resourceType, loadType: $loadType, ifDomain: $ifDomain, unlessDomain: $unlessDomain)';
}


}

/// @nodoc
abstract mixin class _$ContentTriggerCopyWith<$Res> implements $ContentTriggerCopyWith<$Res> {
  factory _$ContentTriggerCopyWith(_ContentTrigger value, $Res Function(_ContentTrigger) _then) = __$ContentTriggerCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "url-filter") String urlFilter,@JsonKey(name: "url-filter-is-case-sensitive") bool? caseSensitive,@JsonKey(name: "resource-type") IList<String>? resourceType,@JsonKey(name: "load-type") IList<String>? loadType,@JsonKey(name: "if-domain") IList<String>? ifDomain,@JsonKey(name: "unless-domain") IList<String>? unlessDomain
});




}
/// @nodoc
class __$ContentTriggerCopyWithImpl<$Res>
    implements _$ContentTriggerCopyWith<$Res> {
  __$ContentTriggerCopyWithImpl(this._self, this._then);

  final _ContentTrigger _self;
  final $Res Function(_ContentTrigger) _then;

/// Create a copy of ContentTrigger
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? urlFilter = null,Object? caseSensitive = freezed,Object? resourceType = freezed,Object? loadType = freezed,Object? ifDomain = freezed,Object? unlessDomain = freezed,}) {
  return _then(_ContentTrigger(
urlFilter: null == urlFilter ? _self.urlFilter : urlFilter // ignore: cast_nullable_to_non_nullable
as String,caseSensitive: freezed == caseSensitive ? _self.caseSensitive : caseSensitive // ignore: cast_nullable_to_non_nullable
as bool?,resourceType: freezed == resourceType ? _self.resourceType : resourceType // ignore: cast_nullable_to_non_nullable
as IList<String>?,loadType: freezed == loadType ? _self.loadType : loadType // ignore: cast_nullable_to_non_nullable
as IList<String>?,ifDomain: freezed == ifDomain ? _self.ifDomain : ifDomain // ignore: cast_nullable_to_non_nullable
as IList<String>?,unlessDomain: freezed == unlessDomain ? _self.unlessDomain : unlessDomain // ignore: cast_nullable_to_non_nullable
as IList<String>?,
  ));
}


}


/// @nodoc
mixin _$ContentAction {

 String get type; String? get selector;
/// Create a copy of ContentAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentActionCopyWith<ContentAction> get copyWith => _$ContentActionCopyWithImpl<ContentAction>(this as ContentAction, _$identity);

  /// Serializes this ContentAction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentAction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentAction&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.selector, _this.selector) || other.selector == _this.selector));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentAction;
  return Object.hash(runtimeType,_this.type,_this.selector);
}

@override
String toString() {
  final _this = this as ContentAction;
  return 'ContentAction(type: ${_this.type}, selector: ${_this.selector})';
}


}

/// @nodoc
abstract mixin class $ContentActionCopyWith<$Res>  {
  factory $ContentActionCopyWith(ContentAction value, $Res Function(ContentAction) _then) = _$ContentActionCopyWithImpl;
@useResult
$Res call({
 String type, String? selector
});




}
/// @nodoc
class _$ContentActionCopyWithImpl<$Res>
    implements $ContentActionCopyWith<$Res> {
  _$ContentActionCopyWithImpl(this._self, this._then);

  final ContentAction _self;
  final $Res Function(ContentAction) _then;

/// Create a copy of ContentAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? selector = freezed,}) {
  return _then(ContentAction(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,selector: freezed == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentAction].
extension ContentActionPatterns on ContentAction {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentAction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentAction() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentAction value)  $default,){
final _that = this;
switch (_that) {
case _ContentAction():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentAction value)?  $default,){
final _that = this;
switch (_that) {
case _ContentAction() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  String? selector)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentAction() when $default != null:
return $default(_that.type,_that.selector);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  String? selector)  $default,) {final _that = this;
switch (_that) {
case _ContentAction():
return $default(_that.type,_that.selector);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  String? selector)?  $default,) {final _that = this;
switch (_that) {
case _ContentAction() when $default != null:
return $default(_that.type,_that.selector);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentAction implements ContentAction {
  const _ContentAction({required this.type, this.selector});
  factory _ContentAction.fromJson(Map<String, dynamic> json) => _$ContentActionFromJson(json);

@override final  String type;
@override final  String? selector;

/// Create a copy of ContentAction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentActionCopyWith<_ContentAction> get copyWith => __$ContentActionCopyWithImpl<_ContentAction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentActionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentAction&&(identical(other.type, type) || other.type == type)&&(identical(other.selector, selector) || other.selector == selector));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,selector);
}

@override
String toString() {
    return 'ContentAction(type: $type, selector: $selector)';
}


}

/// @nodoc
abstract mixin class _$ContentActionCopyWith<$Res> implements $ContentActionCopyWith<$Res> {
  factory _$ContentActionCopyWith(_ContentAction value, $Res Function(_ContentAction) _then) = __$ContentActionCopyWithImpl;
@override @useResult
$Res call({
 String type, String? selector
});




}
/// @nodoc
class __$ContentActionCopyWithImpl<$Res>
    implements _$ContentActionCopyWith<$Res> {
  __$ContentActionCopyWithImpl(this._self, this._then);

  final _ContentAction _self;
  final $Res Function(_ContentAction) _then;

/// Create a copy of ContentAction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? selector = freezed,}) {
  return _then(_ContentAction(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,selector: freezed == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ContentRule {

 ContentTrigger get trigger; ContentAction get action;
/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentRuleCopyWith<ContentRule> get copyWith => _$ContentRuleCopyWithImpl<ContentRule>(this as ContentRule, _$identity);

  /// Serializes this ContentRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentRule&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.action, _this.action) || other.action == _this.action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentRule;
  return Object.hash(runtimeType,_this.trigger,_this.action);
}

@override
String toString() {
  final _this = this as ContentRule;
  return 'ContentRule(trigger: ${_this.trigger}, action: ${_this.action})';
}


}

/// @nodoc
abstract mixin class $ContentRuleCopyWith<$Res>  {
  factory $ContentRuleCopyWith(ContentRule value, $Res Function(ContentRule) _then) = _$ContentRuleCopyWithImpl;
@useResult
$Res call({
 ContentTrigger trigger, ContentAction action
});


$ContentTriggerCopyWith<$Res> get trigger;$ContentActionCopyWith<$Res> get action;

}
/// @nodoc
class _$ContentRuleCopyWithImpl<$Res>
    implements $ContentRuleCopyWith<$Res> {
  _$ContentRuleCopyWithImpl(this._self, this._then);

  final ContentRule _self;
  final $Res Function(ContentRule) _then;

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trigger = null,Object? action = null,}) {
  return _then(ContentRule(
trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as ContentTrigger,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ContentAction,
  ));
}
/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentTriggerCopyWith<$Res> get trigger {
  
  return $ContentTriggerCopyWith<$Res>(_self.trigger, (value) {
    return _then(_self.copyWith(trigger: value));
  });
}/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentActionCopyWith<$Res> get action {
  
  return $ContentActionCopyWith<$Res>(_self.action, (value) {
    return _then(_self.copyWith(action: value));
  });
}
}


/// Adds pattern-matching-related methods to [ContentRule].
extension ContentRulePatterns on ContentRule {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentRule value)  $default,){
final _that = this;
switch (_that) {
case _ContentRule():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentRule value)?  $default,){
final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ContentTrigger trigger,  ContentAction action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
return $default(_that.trigger,_that.action);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ContentTrigger trigger,  ContentAction action)  $default,) {final _that = this;
switch (_that) {
case _ContentRule():
return $default(_that.trigger,_that.action);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ContentTrigger trigger,  ContentAction action)?  $default,) {final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
return $default(_that.trigger,_that.action);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentRule implements ContentRule {
  const _ContentRule({required this.trigger, required this.action});
  factory _ContentRule.fromJson(Map<String, dynamic> json) => _$ContentRuleFromJson(json);

@override final  ContentTrigger trigger;
@override final  ContentAction action;

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentRuleCopyWith<_ContentRule> get copyWith => __$ContentRuleCopyWithImpl<_ContentRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentRule&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.action, action) || other.action == action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,trigger,action);
}

@override
String toString() {
    return 'ContentRule(trigger: $trigger, action: $action)';
}


}

/// @nodoc
abstract mixin class _$ContentRuleCopyWith<$Res> implements $ContentRuleCopyWith<$Res> {
  factory _$ContentRuleCopyWith(_ContentRule value, $Res Function(_ContentRule) _then) = __$ContentRuleCopyWithImpl;
@override @useResult
$Res call({
 ContentTrigger trigger, ContentAction action
});


@override $ContentTriggerCopyWith<$Res> get trigger;@override $ContentActionCopyWith<$Res> get action;

}
/// @nodoc
class __$ContentRuleCopyWithImpl<$Res>
    implements _$ContentRuleCopyWith<$Res> {
  __$ContentRuleCopyWithImpl(this._self, this._then);

  final _ContentRule _self;
  final $Res Function(_ContentRule) _then;

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trigger = null,Object? action = null,}) {
  return _then(_ContentRule(
trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as ContentTrigger,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ContentAction,
  ));
}

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentTriggerCopyWith<$Res> get trigger {
  
  return $ContentTriggerCopyWith<$Res>(_self.trigger, (value) {
    return _then(_self.copyWith(trigger: value));
  });
}/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentActionCopyWith<$Res> get action {
  
  return $ContentActionCopyWith<$Res>(_self.action, (value) {
    return _then(_self.copyWith(action: value));
  });
}
}

/// @nodoc
mixin _$ConvertedRules {

 IList<ContentRule> get blocks; IList<ContentRule> get cosmetic; IList<ContentRule> get exceptions;
/// Create a copy of ConvertedRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConvertedRulesCopyWith<ConvertedRules> get copyWith => _$ConvertedRulesCopyWithImpl<ConvertedRules>(this as ConvertedRules, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConvertedRules;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConvertedRules&&const DeepCollectionEquality().equals(other.blocks, _this.blocks)&&const DeepCollectionEquality().equals(other.cosmetic, _this.cosmetic)&&const DeepCollectionEquality().equals(other.exceptions, _this.exceptions));
}


@override
int get hashCode {
  final _this = this as ConvertedRules;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.blocks),const DeepCollectionEquality().hash(_this.cosmetic),const DeepCollectionEquality().hash(_this.exceptions));
}

@override
String toString() {
  final _this = this as ConvertedRules;
  return 'ConvertedRules(blocks: ${_this.blocks}, cosmetic: ${_this.cosmetic}, exceptions: ${_this.exceptions})';
}


}

/// @nodoc
abstract mixin class $ConvertedRulesCopyWith<$Res>  {
  factory $ConvertedRulesCopyWith(ConvertedRules value, $Res Function(ConvertedRules) _then) = _$ConvertedRulesCopyWithImpl;
@useResult
$Res call({
 IList<ContentRule> blocks, IList<ContentRule> cosmetic, IList<ContentRule> exceptions
});




}
/// @nodoc
class _$ConvertedRulesCopyWithImpl<$Res>
    implements $ConvertedRulesCopyWith<$Res> {
  _$ConvertedRulesCopyWithImpl(this._self, this._then);

  final ConvertedRules _self;
  final $Res Function(ConvertedRules) _then;

/// Create a copy of ConvertedRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? blocks = null,Object? cosmetic = null,Object? exceptions = null,}) {
  return _then(ConvertedRules(
blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as IList<ContentRule>,cosmetic: null == cosmetic ? _self.cosmetic : cosmetic // ignore: cast_nullable_to_non_nullable
as IList<ContentRule>,exceptions: null == exceptions ? _self.exceptions : exceptions // ignore: cast_nullable_to_non_nullable
as IList<ContentRule>,
  ));
}

}


/// Adds pattern-matching-related methods to [ConvertedRules].
extension ConvertedRulesPatterns on ConvertedRules {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConvertedRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConvertedRules() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConvertedRules value)  $default,){
final _that = this;
switch (_that) {
case _ConvertedRules():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConvertedRules value)?  $default,){
final _that = this;
switch (_that) {
case _ConvertedRules() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<ContentRule> blocks,  IList<ContentRule> cosmetic,  IList<ContentRule> exceptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConvertedRules() when $default != null:
return $default(_that.blocks,_that.cosmetic,_that.exceptions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<ContentRule> blocks,  IList<ContentRule> cosmetic,  IList<ContentRule> exceptions)  $default,) {final _that = this;
switch (_that) {
case _ConvertedRules():
return $default(_that.blocks,_that.cosmetic,_that.exceptions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<ContentRule> blocks,  IList<ContentRule> cosmetic,  IList<ContentRule> exceptions)?  $default,) {final _that = this;
switch (_that) {
case _ConvertedRules() when $default != null:
return $default(_that.blocks,_that.cosmetic,_that.exceptions);case _:
  return null;

}
}

}

/// @nodoc


class _ConvertedRules extends ConvertedRules {
  const _ConvertedRules({this.blocks = const IListConst([]), this.cosmetic = const IListConst([]), this.exceptions = const IListConst([])}): super._();
  

@override@JsonKey() final  IList<ContentRule> blocks;
@override@JsonKey() final  IList<ContentRule> cosmetic;
@override@JsonKey() final  IList<ContentRule> exceptions;

/// Create a copy of ConvertedRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConvertedRulesCopyWith<_ConvertedRules> get copyWith => __$ConvertedRulesCopyWithImpl<_ConvertedRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConvertedRules&&const DeepCollectionEquality().equals(other.blocks, blocks)&&const DeepCollectionEquality().equals(other.cosmetic, cosmetic)&&const DeepCollectionEquality().equals(other.exceptions, exceptions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(blocks),const DeepCollectionEquality().hash(cosmetic),const DeepCollectionEquality().hash(exceptions));
}

@override
String toString() {
    return 'ConvertedRules(blocks: $blocks, cosmetic: $cosmetic, exceptions: $exceptions)';
}


}

/// @nodoc
abstract mixin class _$ConvertedRulesCopyWith<$Res> implements $ConvertedRulesCopyWith<$Res> {
  factory _$ConvertedRulesCopyWith(_ConvertedRules value, $Res Function(_ConvertedRules) _then) = __$ConvertedRulesCopyWithImpl;
@override @useResult
$Res call({
 IList<ContentRule> blocks, IList<ContentRule> cosmetic, IList<ContentRule> exceptions
});




}
/// @nodoc
class __$ConvertedRulesCopyWithImpl<$Res>
    implements _$ConvertedRulesCopyWith<$Res> {
  __$ConvertedRulesCopyWithImpl(this._self, this._then);

  final _ConvertedRules _self;
  final $Res Function(_ConvertedRules) _then;

/// Create a copy of ConvertedRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? blocks = null,Object? cosmetic = null,Object? exceptions = null,}) {
  return _then(_ConvertedRules(
blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as IList<ContentRule>,cosmetic: null == cosmetic ? _self.cosmetic : cosmetic // ignore: cast_nullable_to_non_nullable
as IList<ContentRule>,exceptions: null == exceptions ? _self.exceptions : exceptions // ignore: cast_nullable_to_non_nullable
as IList<ContentRule>,
  ));
}


}

// dart format on
