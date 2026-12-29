// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'palette_seed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaletteSeed {

 String get base; String get background; String get backgroundEnd; bool get dark; bool get contrast;
/// Create a copy of PaletteSeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaletteSeedCopyWith<PaletteSeed> get copyWith => _$PaletteSeedCopyWithImpl<PaletteSeed>(this as PaletteSeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaletteSeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaletteSeed&&(identical(other.base, _this.base) || other.base == _this.base)&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.backgroundEnd, _this.backgroundEnd) || other.backgroundEnd == _this.backgroundEnd)&&(identical(other.dark, _this.dark) || other.dark == _this.dark)&&(identical(other.contrast, _this.contrast) || other.contrast == _this.contrast));
}


@override
int get hashCode {
  final _this = this as PaletteSeed;
  return Object.hash(runtimeType,_this.base,_this.background,_this.backgroundEnd,_this.dark,_this.contrast);
}

@override
String toString() {
  final _this = this as PaletteSeed;
  return 'PaletteSeed(base: ${_this.base}, background: ${_this.background}, backgroundEnd: ${_this.backgroundEnd}, dark: ${_this.dark}, contrast: ${_this.contrast})';
}


}

/// @nodoc
abstract mixin class $PaletteSeedCopyWith<$Res>  {
  factory $PaletteSeedCopyWith(PaletteSeed value, $Res Function(PaletteSeed) _then) = _$PaletteSeedCopyWithImpl;
@useResult
$Res call({
 String base, String background, String backgroundEnd, bool dark, bool contrast
});




}
/// @nodoc
class _$PaletteSeedCopyWithImpl<$Res>
    implements $PaletteSeedCopyWith<$Res> {
  _$PaletteSeedCopyWithImpl(this._self, this._then);

  final PaletteSeed _self;
  final $Res Function(PaletteSeed) _then;

/// Create a copy of PaletteSeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? base = null,Object? background = null,Object? backgroundEnd = null,Object? dark = null,Object? contrast = null,}) {
  return _then(PaletteSeed(
base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as String,backgroundEnd: null == backgroundEnd ? _self.backgroundEnd : backgroundEnd // ignore: cast_nullable_to_non_nullable
as String,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as bool,contrast: null == contrast ? _self.contrast : contrast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaletteSeed].
extension PaletteSeedPatterns on PaletteSeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaletteSeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaletteSeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaletteSeed value)  $default,){
final _that = this;
switch (_that) {
case _PaletteSeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaletteSeed value)?  $default,){
final _that = this;
switch (_that) {
case _PaletteSeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String base,  String background,  String backgroundEnd,  bool dark,  bool contrast)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaletteSeed() when $default != null:
return $default(_that.base,_that.background,_that.backgroundEnd,_that.dark,_that.contrast);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String base,  String background,  String backgroundEnd,  bool dark,  bool contrast)  $default,) {final _that = this;
switch (_that) {
case _PaletteSeed():
return $default(_that.base,_that.background,_that.backgroundEnd,_that.dark,_that.contrast);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String base,  String background,  String backgroundEnd,  bool dark,  bool contrast)?  $default,) {final _that = this;
switch (_that) {
case _PaletteSeed() when $default != null:
return $default(_that.base,_that.background,_that.backgroundEnd,_that.dark,_that.contrast);case _:
  return null;

}
}

}

/// @nodoc


class _PaletteSeed implements PaletteSeed {
  const _PaletteSeed({required this.base, required this.background, required this.backgroundEnd, required this.dark, this.contrast = false});
  

@override final  String base;
@override final  String background;
@override final  String backgroundEnd;
@override final  bool dark;
@override@JsonKey() final  bool contrast;

/// Create a copy of PaletteSeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaletteSeedCopyWith<_PaletteSeed> get copyWith => __$PaletteSeedCopyWithImpl<_PaletteSeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaletteSeed&&(identical(other.base, base) || other.base == base)&&(identical(other.background, background) || other.background == background)&&(identical(other.backgroundEnd, backgroundEnd) || other.backgroundEnd == backgroundEnd)&&(identical(other.dark, dark) || other.dark == dark)&&(identical(other.contrast, contrast) || other.contrast == contrast));
}


@override
int get hashCode {
    return Object.hash(runtimeType,base,background,backgroundEnd,dark,contrast);
}

@override
String toString() {
    return 'PaletteSeed(base: $base, background: $background, backgroundEnd: $backgroundEnd, dark: $dark, contrast: $contrast)';
}


}

/// @nodoc
abstract mixin class _$PaletteSeedCopyWith<$Res> implements $PaletteSeedCopyWith<$Res> {
  factory _$PaletteSeedCopyWith(_PaletteSeed value, $Res Function(_PaletteSeed) _then) = __$PaletteSeedCopyWithImpl;
@override @useResult
$Res call({
 String base, String background, String backgroundEnd, bool dark, bool contrast
});




}
/// @nodoc
class __$PaletteSeedCopyWithImpl<$Res>
    implements _$PaletteSeedCopyWith<$Res> {
  __$PaletteSeedCopyWithImpl(this._self, this._then);

  final _PaletteSeed _self;
  final $Res Function(_PaletteSeed) _then;

/// Create a copy of PaletteSeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? base = null,Object? background = null,Object? backgroundEnd = null,Object? dark = null,Object? contrast = null,}) {
  return _then(_PaletteSeed(
base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as String,backgroundEnd: null == backgroundEnd ? _self.backgroundEnd : backgroundEnd // ignore: cast_nullable_to_non_nullable
as String,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as bool,contrast: null == contrast ? _self.contrast : contrast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
