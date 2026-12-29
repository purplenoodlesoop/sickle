// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleMatch {

 String? get domain; String? get pattern; String? get sourceApp;
/// Create a copy of RuleMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RuleMatchCopyWith<RuleMatch> get copyWith => _$RuleMatchCopyWithImpl<RuleMatch>(this as RuleMatch, _$identity);

  /// Serializes this RuleMatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RuleMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RuleMatch&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.sourceApp, _this.sourceApp) || other.sourceApp == _this.sourceApp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RuleMatch;
  return Object.hash(runtimeType,_this.domain,_this.pattern,_this.sourceApp);
}

@override
String toString() {
  final _this = this as RuleMatch;
  return 'RuleMatch(domain: ${_this.domain}, pattern: ${_this.pattern}, sourceApp: ${_this.sourceApp})';
}


}

/// @nodoc
abstract mixin class $RuleMatchCopyWith<$Res>  {
  factory $RuleMatchCopyWith(RuleMatch value, $Res Function(RuleMatch) _then) = _$RuleMatchCopyWithImpl;
@useResult
$Res call({
 String? domain, String? pattern, String? sourceApp
});




}
/// @nodoc
class _$RuleMatchCopyWithImpl<$Res>
    implements $RuleMatchCopyWith<$Res> {
  _$RuleMatchCopyWithImpl(this._self, this._then);

  final RuleMatch _self;
  final $Res Function(RuleMatch) _then;

/// Create a copy of RuleMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? domain = freezed,Object? pattern = freezed,Object? sourceApp = freezed,}) {
  return _then(RuleMatch(
domain: freezed == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String?,pattern: freezed == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String?,sourceApp: freezed == sourceApp ? _self.sourceApp : sourceApp // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RuleMatch].
extension RuleMatchPatterns on RuleMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RuleMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RuleMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RuleMatch value)  $default,){
final _that = this;
switch (_that) {
case _RuleMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RuleMatch value)?  $default,){
final _that = this;
switch (_that) {
case _RuleMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? domain,  String? pattern,  String? sourceApp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RuleMatch() when $default != null:
return $default(_that.domain,_that.pattern,_that.sourceApp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? domain,  String? pattern,  String? sourceApp)  $default,) {final _that = this;
switch (_that) {
case _RuleMatch():
return $default(_that.domain,_that.pattern,_that.sourceApp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? domain,  String? pattern,  String? sourceApp)?  $default,) {final _that = this;
switch (_that) {
case _RuleMatch() when $default != null:
return $default(_that.domain,_that.pattern,_that.sourceApp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RuleMatch extends RuleMatch {
  const _RuleMatch({this.domain, this.pattern, this.sourceApp}): super._();
  factory _RuleMatch.fromJson(Map<String, dynamic> json) => _$RuleMatchFromJson(json);

@override final  String? domain;
@override final  String? pattern;
@override final  String? sourceApp;

/// Create a copy of RuleMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RuleMatchCopyWith<_RuleMatch> get copyWith => __$RuleMatchCopyWithImpl<_RuleMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RuleMatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RuleMatch&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.sourceApp, sourceApp) || other.sourceApp == sourceApp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,domain,pattern,sourceApp);
}

@override
String toString() {
    return 'RuleMatch(domain: $domain, pattern: $pattern, sourceApp: $sourceApp)';
}


}

/// @nodoc
abstract mixin class _$RuleMatchCopyWith<$Res> implements $RuleMatchCopyWith<$Res> {
  factory _$RuleMatchCopyWith(_RuleMatch value, $Res Function(_RuleMatch) _then) = __$RuleMatchCopyWithImpl;
@override @useResult
$Res call({
 String? domain, String? pattern, String? sourceApp
});




}
/// @nodoc
class __$RuleMatchCopyWithImpl<$Res>
    implements _$RuleMatchCopyWith<$Res> {
  __$RuleMatchCopyWithImpl(this._self, this._then);

  final _RuleMatch _self;
  final $Res Function(_RuleMatch) _then;

/// Create a copy of RuleMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = freezed,Object? pattern = freezed,Object? sourceApp = freezed,}) {
  return _then(_RuleMatch(
domain: freezed == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String?,pattern: freezed == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String?,sourceApp: freezed == sourceApp ? _self.sourceApp : sourceApp // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RuleTarget {

 String get space; Tier get tier; bool get littleWindow; String? get folder;
/// Create a copy of RuleTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RuleTargetCopyWith<RuleTarget> get copyWith => _$RuleTargetCopyWithImpl<RuleTarget>(this as RuleTarget, _$identity);

  /// Serializes this RuleTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RuleTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RuleTarget&&(identical(other.space, _this.space) || other.space == _this.space)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.littleWindow, _this.littleWindow) || other.littleWindow == _this.littleWindow)&&(identical(other.folder, _this.folder) || other.folder == _this.folder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RuleTarget;
  return Object.hash(runtimeType,_this.space,_this.tier,_this.littleWindow,_this.folder);
}

@override
String toString() {
  final _this = this as RuleTarget;
  return 'RuleTarget(space: ${_this.space}, tier: ${_this.tier}, littleWindow: ${_this.littleWindow}, folder: ${_this.folder})';
}


}

/// @nodoc
abstract mixin class $RuleTargetCopyWith<$Res>  {
  factory $RuleTargetCopyWith(RuleTarget value, $Res Function(RuleTarget) _then) = _$RuleTargetCopyWithImpl;
@useResult
$Res call({
 String space, Tier tier, bool littleWindow, String? folder
});




}
/// @nodoc
class _$RuleTargetCopyWithImpl<$Res>
    implements $RuleTargetCopyWith<$Res> {
  _$RuleTargetCopyWithImpl(this._self, this._then);

  final RuleTarget _self;
  final $Res Function(RuleTarget) _then;

/// Create a copy of RuleTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? space = null,Object? tier = null,Object? littleWindow = null,Object? folder = freezed,}) {
  return _then(RuleTarget(
space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as Tier,littleWindow: null == littleWindow ? _self.littleWindow : littleWindow // ignore: cast_nullable_to_non_nullable
as bool,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RuleTarget].
extension RuleTargetPatterns on RuleTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RuleTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RuleTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RuleTarget value)  $default,){
final _that = this;
switch (_that) {
case _RuleTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RuleTarget value)?  $default,){
final _that = this;
switch (_that) {
case _RuleTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String space,  Tier tier,  bool littleWindow,  String? folder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RuleTarget() when $default != null:
return $default(_that.space,_that.tier,_that.littleWindow,_that.folder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String space,  Tier tier,  bool littleWindow,  String? folder)  $default,) {final _that = this;
switch (_that) {
case _RuleTarget():
return $default(_that.space,_that.tier,_that.littleWindow,_that.folder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String space,  Tier tier,  bool littleWindow,  String? folder)?  $default,) {final _that = this;
switch (_that) {
case _RuleTarget() when $default != null:
return $default(_that.space,_that.tier,_that.littleWindow,_that.folder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RuleTarget implements RuleTarget {
  const _RuleTarget({required this.space, required this.tier, required this.littleWindow, this.folder});
  factory _RuleTarget.fromJson(Map<String, dynamic> json) => _$RuleTargetFromJson(json);

@override final  String space;
@override final  Tier tier;
@override final  bool littleWindow;
@override final  String? folder;

/// Create a copy of RuleTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RuleTargetCopyWith<_RuleTarget> get copyWith => __$RuleTargetCopyWithImpl<_RuleTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RuleTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RuleTarget&&(identical(other.space, space) || other.space == space)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.littleWindow, littleWindow) || other.littleWindow == littleWindow)&&(identical(other.folder, folder) || other.folder == folder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,space,tier,littleWindow,folder);
}

@override
String toString() {
    return 'RuleTarget(space: $space, tier: $tier, littleWindow: $littleWindow, folder: $folder)';
}


}

/// @nodoc
abstract mixin class _$RuleTargetCopyWith<$Res> implements $RuleTargetCopyWith<$Res> {
  factory _$RuleTargetCopyWith(_RuleTarget value, $Res Function(_RuleTarget) _then) = __$RuleTargetCopyWithImpl;
@override @useResult
$Res call({
 String space, Tier tier, bool littleWindow, String? folder
});




}
/// @nodoc
class __$RuleTargetCopyWithImpl<$Res>
    implements _$RuleTargetCopyWith<$Res> {
  __$RuleTargetCopyWithImpl(this._self, this._then);

  final _RuleTarget _self;
  final $Res Function(_RuleTarget) _then;

/// Create a copy of RuleTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? space = null,Object? tier = null,Object? littleWindow = null,Object? folder = freezed,}) {
  return _then(_RuleTarget(
space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as Tier,littleWindow: null == littleWindow ? _self.littleWindow : littleWindow // ignore: cast_nullable_to_non_nullable
as bool,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Rule {

 String get id; RuleMatch get match; RuleTarget get target;
/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RuleCopyWith<Rule> get copyWith => _$RuleCopyWithImpl<Rule>(this as Rule, _$identity);

  /// Serializes this Rule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Rule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Rule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.match, _this.match) || other.match == _this.match)&&(identical(other.target, _this.target) || other.target == _this.target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Rule;
  return Object.hash(runtimeType,_this.id,_this.match,_this.target);
}

@override
String toString() {
  final _this = this as Rule;
  return 'Rule(id: ${_this.id}, match: ${_this.match}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $RuleCopyWith<$Res>  {
  factory $RuleCopyWith(Rule value, $Res Function(Rule) _then) = _$RuleCopyWithImpl;
@useResult
$Res call({
 String id, RuleMatch match, RuleTarget target
});


$RuleMatchCopyWith<$Res> get match;$RuleTargetCopyWith<$Res> get target;

}
/// @nodoc
class _$RuleCopyWithImpl<$Res>
    implements $RuleCopyWith<$Res> {
  _$RuleCopyWithImpl(this._self, this._then);

  final Rule _self;
  final $Res Function(Rule) _then;

/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? match = null,Object? target = null,}) {
  return _then(Rule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as RuleMatch,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as RuleTarget,
  ));
}
/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RuleMatchCopyWith<$Res> get match {
  
  return $RuleMatchCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RuleTargetCopyWith<$Res> get target {
  
  return $RuleTargetCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [Rule].
extension RulePatterns on Rule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Rule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Rule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Rule value)  $default,){
final _that = this;
switch (_that) {
case _Rule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Rule value)?  $default,){
final _that = this;
switch (_that) {
case _Rule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  RuleMatch match,  RuleTarget target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Rule() when $default != null:
return $default(_that.id,_that.match,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  RuleMatch match,  RuleTarget target)  $default,) {final _that = this;
switch (_that) {
case _Rule():
return $default(_that.id,_that.match,_that.target);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  RuleMatch match,  RuleTarget target)?  $default,) {final _that = this;
switch (_that) {
case _Rule() when $default != null:
return $default(_that.id,_that.match,_that.target);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Rule implements Rule {
  const _Rule({required this.id, required this.match, required this.target});
  factory _Rule.fromJson(Map<String, dynamic> json) => _$RuleFromJson(json);

@override final  String id;
@override final  RuleMatch match;
@override final  RuleTarget target;

/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RuleCopyWith<_Rule> get copyWith => __$RuleCopyWithImpl<_Rule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Rule&&(identical(other.id, id) || other.id == id)&&(identical(other.match, match) || other.match == match)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,match,target);
}

@override
String toString() {
    return 'Rule(id: $id, match: $match, target: $target)';
}


}

/// @nodoc
abstract mixin class _$RuleCopyWith<$Res> implements $RuleCopyWith<$Res> {
  factory _$RuleCopyWith(_Rule value, $Res Function(_Rule) _then) = __$RuleCopyWithImpl;
@override @useResult
$Res call({
 String id, RuleMatch match, RuleTarget target
});


@override $RuleMatchCopyWith<$Res> get match;@override $RuleTargetCopyWith<$Res> get target;

}
/// @nodoc
class __$RuleCopyWithImpl<$Res>
    implements _$RuleCopyWith<$Res> {
  __$RuleCopyWithImpl(this._self, this._then);

  final _Rule _self;
  final $Res Function(_Rule) _then;

/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? match = null,Object? target = null,}) {
  return _then(_Rule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as RuleMatch,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as RuleTarget,
  ));
}

/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RuleMatchCopyWith<$Res> get match {
  
  return $RuleMatchCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}/// Create a copy of Rule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RuleTargetCopyWith<$Res> get target {
  
  return $RuleTargetCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}

// dart format on
