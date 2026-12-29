// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'router.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Routed {

 String get space; Tier get tier; bool get littleWindow; bool get byRule; String? get folder;
/// Create a copy of Routed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutedCopyWith<Routed> get copyWith => _$RoutedCopyWithImpl<Routed>(this as Routed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Routed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Routed&&(identical(other.space, _this.space) || other.space == _this.space)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.littleWindow, _this.littleWindow) || other.littleWindow == _this.littleWindow)&&(identical(other.byRule, _this.byRule) || other.byRule == _this.byRule)&&(identical(other.folder, _this.folder) || other.folder == _this.folder));
}


@override
int get hashCode {
  final _this = this as Routed;
  return Object.hash(runtimeType,_this.space,_this.tier,_this.littleWindow,_this.byRule,_this.folder);
}

@override
String toString() {
  final _this = this as Routed;
  return 'Routed(space: ${_this.space}, tier: ${_this.tier}, littleWindow: ${_this.littleWindow}, byRule: ${_this.byRule}, folder: ${_this.folder})';
}


}

/// @nodoc
abstract mixin class $RoutedCopyWith<$Res>  {
  factory $RoutedCopyWith(Routed value, $Res Function(Routed) _then) = _$RoutedCopyWithImpl;
@useResult
$Res call({
 String space, Tier tier, bool littleWindow, bool byRule, String? folder
});




}
/// @nodoc
class _$RoutedCopyWithImpl<$Res>
    implements $RoutedCopyWith<$Res> {
  _$RoutedCopyWithImpl(this._self, this._then);

  final Routed _self;
  final $Res Function(Routed) _then;

/// Create a copy of Routed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? space = null,Object? tier = null,Object? littleWindow = null,Object? byRule = null,Object? folder = freezed,}) {
  return _then(Routed(
space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as Tier,littleWindow: null == littleWindow ? _self.littleWindow : littleWindow // ignore: cast_nullable_to_non_nullable
as bool,byRule: null == byRule ? _self.byRule : byRule // ignore: cast_nullable_to_non_nullable
as bool,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Routed].
extension RoutedPatterns on Routed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Routed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Routed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Routed value)  $default,){
final _that = this;
switch (_that) {
case _Routed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Routed value)?  $default,){
final _that = this;
switch (_that) {
case _Routed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String space,  Tier tier,  bool littleWindow,  bool byRule,  String? folder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Routed() when $default != null:
return $default(_that.space,_that.tier,_that.littleWindow,_that.byRule,_that.folder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String space,  Tier tier,  bool littleWindow,  bool byRule,  String? folder)  $default,) {final _that = this;
switch (_that) {
case _Routed():
return $default(_that.space,_that.tier,_that.littleWindow,_that.byRule,_that.folder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String space,  Tier tier,  bool littleWindow,  bool byRule,  String? folder)?  $default,) {final _that = this;
switch (_that) {
case _Routed() when $default != null:
return $default(_that.space,_that.tier,_that.littleWindow,_that.byRule,_that.folder);case _:
  return null;

}
}

}

/// @nodoc


class _Routed implements Routed {
  const _Routed({required this.space, required this.tier, required this.littleWindow, required this.byRule, this.folder});
  

@override final  String space;
@override final  Tier tier;
@override final  bool littleWindow;
@override final  bool byRule;
@override final  String? folder;

/// Create a copy of Routed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutedCopyWith<_Routed> get copyWith => __$RoutedCopyWithImpl<_Routed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Routed&&(identical(other.space, space) || other.space == space)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.littleWindow, littleWindow) || other.littleWindow == littleWindow)&&(identical(other.byRule, byRule) || other.byRule == byRule)&&(identical(other.folder, folder) || other.folder == folder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,space,tier,littleWindow,byRule,folder);
}

@override
String toString() {
    return 'Routed(space: $space, tier: $tier, littleWindow: $littleWindow, byRule: $byRule, folder: $folder)';
}


}

/// @nodoc
abstract mixin class _$RoutedCopyWith<$Res> implements $RoutedCopyWith<$Res> {
  factory _$RoutedCopyWith(_Routed value, $Res Function(_Routed) _then) = __$RoutedCopyWithImpl;
@override @useResult
$Res call({
 String space, Tier tier, bool littleWindow, bool byRule, String? folder
});




}
/// @nodoc
class __$RoutedCopyWithImpl<$Res>
    implements _$RoutedCopyWith<$Res> {
  __$RoutedCopyWithImpl(this._self, this._then);

  final _Routed _self;
  final $Res Function(_Routed) _then;

/// Create a copy of Routed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? space = null,Object? tier = null,Object? littleWindow = null,Object? byRule = null,Object? folder = freezed,}) {
  return _then(_Routed(
space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as Tier,littleWindow: null == littleWindow ? _self.littleWindow : littleWindow // ignore: cast_nullable_to_non_nullable
as bool,byRule: null == byRule ? _self.byRule : byRule // ignore: cast_nullable_to_non_nullable
as bool,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
