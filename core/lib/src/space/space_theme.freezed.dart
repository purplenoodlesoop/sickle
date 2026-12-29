// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'space_theme.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SpaceTheme {

 String get base; bool get gradient; double get intensity; double get tint; double get vibrance; bool get contrast; double get grain; ThemeAppearance get appearance;
/// Create a copy of SpaceTheme
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceThemeCopyWith<SpaceTheme> get copyWith => _$SpaceThemeCopyWithImpl<SpaceTheme>(this as SpaceTheme, _$identity);

  /// Serializes this SpaceTheme to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpaceTheme;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceTheme&&(identical(other.base, _this.base) || other.base == _this.base)&&(identical(other.gradient, _this.gradient) || other.gradient == _this.gradient)&&(identical(other.intensity, _this.intensity) || other.intensity == _this.intensity)&&(identical(other.tint, _this.tint) || other.tint == _this.tint)&&(identical(other.vibrance, _this.vibrance) || other.vibrance == _this.vibrance)&&(identical(other.contrast, _this.contrast) || other.contrast == _this.contrast)&&(identical(other.grain, _this.grain) || other.grain == _this.grain)&&(identical(other.appearance, _this.appearance) || other.appearance == _this.appearance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpaceTheme;
  return Object.hash(runtimeType,_this.base,_this.gradient,_this.intensity,_this.tint,_this.vibrance,_this.contrast,_this.grain,_this.appearance);
}

@override
String toString() {
  final _this = this as SpaceTheme;
  return 'SpaceTheme(base: ${_this.base}, gradient: ${_this.gradient}, intensity: ${_this.intensity}, tint: ${_this.tint}, vibrance: ${_this.vibrance}, contrast: ${_this.contrast}, grain: ${_this.grain}, appearance: ${_this.appearance})';
}


}

/// @nodoc
abstract mixin class $SpaceThemeCopyWith<$Res>  {
  factory $SpaceThemeCopyWith(SpaceTheme value, $Res Function(SpaceTheme) _then) = _$SpaceThemeCopyWithImpl;
@useResult
$Res call({
 String base, bool gradient, double intensity, double tint, double vibrance, bool contrast, double grain, ThemeAppearance appearance
});




}
/// @nodoc
class _$SpaceThemeCopyWithImpl<$Res>
    implements $SpaceThemeCopyWith<$Res> {
  _$SpaceThemeCopyWithImpl(this._self, this._then);

  final SpaceTheme _self;
  final $Res Function(SpaceTheme) _then;

/// Create a copy of SpaceTheme
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? base = null,Object? gradient = null,Object? intensity = null,Object? tint = null,Object? vibrance = null,Object? contrast = null,Object? grain = null,Object? appearance = null,}) {
  return _then(SpaceTheme(
base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String,gradient: null == gradient ? _self.gradient : gradient // ignore: cast_nullable_to_non_nullable
as bool,intensity: null == intensity ? _self.intensity : intensity // ignore: cast_nullable_to_non_nullable
as double,tint: null == tint ? _self.tint : tint // ignore: cast_nullable_to_non_nullable
as double,vibrance: null == vibrance ? _self.vibrance : vibrance // ignore: cast_nullable_to_non_nullable
as double,contrast: null == contrast ? _self.contrast : contrast // ignore: cast_nullable_to_non_nullable
as bool,grain: null == grain ? _self.grain : grain // ignore: cast_nullable_to_non_nullable
as double,appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as ThemeAppearance,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceTheme].
extension SpaceThemePatterns on SpaceTheme {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceTheme value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceTheme() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceTheme value)  $default,){
final _that = this;
switch (_that) {
case _SpaceTheme():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceTheme value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceTheme() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String base,  bool gradient,  double intensity,  double tint,  double vibrance,  bool contrast,  double grain,  ThemeAppearance appearance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceTheme() when $default != null:
return $default(_that.base,_that.gradient,_that.intensity,_that.tint,_that.vibrance,_that.contrast,_that.grain,_that.appearance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String base,  bool gradient,  double intensity,  double tint,  double vibrance,  bool contrast,  double grain,  ThemeAppearance appearance)  $default,) {final _that = this;
switch (_that) {
case _SpaceTheme():
return $default(_that.base,_that.gradient,_that.intensity,_that.tint,_that.vibrance,_that.contrast,_that.grain,_that.appearance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String base,  bool gradient,  double intensity,  double tint,  double vibrance,  bool contrast,  double grain,  ThemeAppearance appearance)?  $default,) {final _that = this;
switch (_that) {
case _SpaceTheme() when $default != null:
return $default(_that.base,_that.gradient,_that.intensity,_that.tint,_that.vibrance,_that.contrast,_that.grain,_that.appearance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceTheme implements SpaceTheme {
  const _SpaceTheme({this.base = "#9B8CFF", this.gradient = false, this.intensity = 0.5, this.tint = 0.5, this.vibrance = 0.5, this.contrast = false, this.grain = 0, this.appearance = ThemeAppearance.dark});
  factory _SpaceTheme.fromJson(Map<String, dynamic> json) => _$SpaceThemeFromJson(json);

@override@JsonKey() final  String base;
@override@JsonKey() final  bool gradient;
@override@JsonKey() final  double intensity;
@override@JsonKey() final  double tint;
@override@JsonKey() final  double vibrance;
@override@JsonKey() final  bool contrast;
@override@JsonKey() final  double grain;
@override@JsonKey() final  ThemeAppearance appearance;

/// Create a copy of SpaceTheme
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceThemeCopyWith<_SpaceTheme> get copyWith => __$SpaceThemeCopyWithImpl<_SpaceTheme>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceThemeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceTheme&&(identical(other.base, base) || other.base == base)&&(identical(other.gradient, gradient) || other.gradient == gradient)&&(identical(other.intensity, intensity) || other.intensity == intensity)&&(identical(other.tint, tint) || other.tint == tint)&&(identical(other.vibrance, vibrance) || other.vibrance == vibrance)&&(identical(other.contrast, contrast) || other.contrast == contrast)&&(identical(other.grain, grain) || other.grain == grain)&&(identical(other.appearance, appearance) || other.appearance == appearance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,base,gradient,intensity,tint,vibrance,contrast,grain,appearance);
}

@override
String toString() {
    return 'SpaceTheme(base: $base, gradient: $gradient, intensity: $intensity, tint: $tint, vibrance: $vibrance, contrast: $contrast, grain: $grain, appearance: $appearance)';
}


}

/// @nodoc
abstract mixin class _$SpaceThemeCopyWith<$Res> implements $SpaceThemeCopyWith<$Res> {
  factory _$SpaceThemeCopyWith(_SpaceTheme value, $Res Function(_SpaceTheme) _then) = __$SpaceThemeCopyWithImpl;
@override @useResult
$Res call({
 String base, bool gradient, double intensity, double tint, double vibrance, bool contrast, double grain, ThemeAppearance appearance
});




}
/// @nodoc
class __$SpaceThemeCopyWithImpl<$Res>
    implements _$SpaceThemeCopyWith<$Res> {
  __$SpaceThemeCopyWithImpl(this._self, this._then);

  final _SpaceTheme _self;
  final $Res Function(_SpaceTheme) _then;

/// Create a copy of SpaceTheme
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? base = null,Object? gradient = null,Object? intensity = null,Object? tint = null,Object? vibrance = null,Object? contrast = null,Object? grain = null,Object? appearance = null,}) {
  return _then(_SpaceTheme(
base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String,gradient: null == gradient ? _self.gradient : gradient // ignore: cast_nullable_to_non_nullable
as bool,intensity: null == intensity ? _self.intensity : intensity // ignore: cast_nullable_to_non_nullable
as double,tint: null == tint ? _self.tint : tint // ignore: cast_nullable_to_non_nullable
as double,vibrance: null == vibrance ? _self.vibrance : vibrance // ignore: cast_nullable_to_non_nullable
as double,contrast: null == contrast ? _self.contrast : contrast // ignore: cast_nullable_to_non_nullable
as bool,grain: null == grain ? _self.grain : grain // ignore: cast_nullable_to_non_nullable
as double,appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as ThemeAppearance,
  ));
}


}

// dart format on
