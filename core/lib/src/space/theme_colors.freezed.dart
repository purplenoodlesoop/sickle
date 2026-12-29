// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'theme_colors.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Hsl {

 double get hue; double get saturation; double get lightness;
/// Create a copy of Hsl
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HslCopyWith<Hsl> get copyWith => _$HslCopyWithImpl<Hsl>(this as Hsl, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Hsl;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Hsl&&(identical(other.hue, _this.hue) || other.hue == _this.hue)&&(identical(other.saturation, _this.saturation) || other.saturation == _this.saturation)&&(identical(other.lightness, _this.lightness) || other.lightness == _this.lightness));
}


@override
int get hashCode {
  final _this = this as Hsl;
  return Object.hash(runtimeType,_this.hue,_this.saturation,_this.lightness);
}

@override
String toString() {
  final _this = this as Hsl;
  return 'Hsl(hue: ${_this.hue}, saturation: ${_this.saturation}, lightness: ${_this.lightness})';
}


}

/// @nodoc
abstract mixin class $HslCopyWith<$Res>  {
  factory $HslCopyWith(Hsl value, $Res Function(Hsl) _then) = _$HslCopyWithImpl;
@useResult
$Res call({
 double hue, double saturation, double lightness
});




}
/// @nodoc
class _$HslCopyWithImpl<$Res>
    implements $HslCopyWith<$Res> {
  _$HslCopyWithImpl(this._self, this._then);

  final Hsl _self;
  final $Res Function(Hsl) _then;

/// Create a copy of Hsl
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hue = null,Object? saturation = null,Object? lightness = null,}) {
  return _then(Hsl(
null == hue ? _self.hue : hue // ignore: cast_nullable_to_non_nullable
as double,null == saturation ? _self.saturation : saturation // ignore: cast_nullable_to_non_nullable
as double,null == lightness ? _self.lightness : lightness // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Hsl].
extension HslPatterns on Hsl {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Hsl value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Hsl() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Hsl value)  $default,){
final _that = this;
switch (_that) {
case _Hsl():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Hsl value)?  $default,){
final _that = this;
switch (_that) {
case _Hsl() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double hue,  double saturation,  double lightness)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Hsl() when $default != null:
return $default(_that.hue,_that.saturation,_that.lightness);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double hue,  double saturation,  double lightness)  $default,) {final _that = this;
switch (_that) {
case _Hsl():
return $default(_that.hue,_that.saturation,_that.lightness);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double hue,  double saturation,  double lightness)?  $default,) {final _that = this;
switch (_that) {
case _Hsl() when $default != null:
return $default(_that.hue,_that.saturation,_that.lightness);case _:
  return null;

}
}

}

/// @nodoc


class _Hsl implements Hsl {
  const _Hsl(this.hue, this.saturation, this.lightness);
  

@override final  double hue;
@override final  double saturation;
@override final  double lightness;

/// Create a copy of Hsl
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HslCopyWith<_Hsl> get copyWith => __$HslCopyWithImpl<_Hsl>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Hsl&&(identical(other.hue, hue) || other.hue == hue)&&(identical(other.saturation, saturation) || other.saturation == saturation)&&(identical(other.lightness, lightness) || other.lightness == lightness));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hue,saturation,lightness);
}

@override
String toString() {
    return 'Hsl(hue: $hue, saturation: $saturation, lightness: $lightness)';
}


}

/// @nodoc
abstract mixin class _$HslCopyWith<$Res> implements $HslCopyWith<$Res> {
  factory _$HslCopyWith(_Hsl value, $Res Function(_Hsl) _then) = __$HslCopyWithImpl;
@override @useResult
$Res call({
 double hue, double saturation, double lightness
});




}
/// @nodoc
class __$HslCopyWithImpl<$Res>
    implements _$HslCopyWith<$Res> {
  __$HslCopyWithImpl(this._self, this._then);

  final _Hsl _self;
  final $Res Function(_Hsl) _then;

/// Create a copy of Hsl
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hue = null,Object? saturation = null,Object? lightness = null,}) {
  return _then(_Hsl(
null == hue ? _self.hue : hue // ignore: cast_nullable_to_non_nullable
as double,null == saturation ? _self.saturation : saturation // ignore: cast_nullable_to_non_nullable
as double,null == lightness ? _self.lightness : lightness // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$Rgb {

 double get red; double get green; double get blue;
/// Create a copy of Rgb
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RgbCopyWith<Rgb> get copyWith => _$RgbCopyWithImpl<Rgb>(this as Rgb, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Rgb;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Rgb&&(identical(other.red, _this.red) || other.red == _this.red)&&(identical(other.green, _this.green) || other.green == _this.green)&&(identical(other.blue, _this.blue) || other.blue == _this.blue));
}


@override
int get hashCode {
  final _this = this as Rgb;
  return Object.hash(runtimeType,_this.red,_this.green,_this.blue);
}

@override
String toString() {
  final _this = this as Rgb;
  return 'Rgb(red: ${_this.red}, green: ${_this.green}, blue: ${_this.blue})';
}


}

/// @nodoc
abstract mixin class $RgbCopyWith<$Res>  {
  factory $RgbCopyWith(Rgb value, $Res Function(Rgb) _then) = _$RgbCopyWithImpl;
@useResult
$Res call({
 double red, double green, double blue
});




}
/// @nodoc
class _$RgbCopyWithImpl<$Res>
    implements $RgbCopyWith<$Res> {
  _$RgbCopyWithImpl(this._self, this._then);

  final Rgb _self;
  final $Res Function(Rgb) _then;

/// Create a copy of Rgb
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? red = null,Object? green = null,Object? blue = null,}) {
  return _then(Rgb(
null == red ? _self.red : red // ignore: cast_nullable_to_non_nullable
as double,null == green ? _self.green : green // ignore: cast_nullable_to_non_nullable
as double,null == blue ? _self.blue : blue // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Rgb].
extension RgbPatterns on Rgb {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Rgb value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Rgb() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Rgb value)  $default,){
final _that = this;
switch (_that) {
case _Rgb():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Rgb value)?  $default,){
final _that = this;
switch (_that) {
case _Rgb() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double red,  double green,  double blue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Rgb() when $default != null:
return $default(_that.red,_that.green,_that.blue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double red,  double green,  double blue)  $default,) {final _that = this;
switch (_that) {
case _Rgb():
return $default(_that.red,_that.green,_that.blue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double red,  double green,  double blue)?  $default,) {final _that = this;
switch (_that) {
case _Rgb() when $default != null:
return $default(_that.red,_that.green,_that.blue);case _:
  return null;

}
}

}

/// @nodoc


class _Rgb extends Rgb {
  const _Rgb(this.red, this.green, this.blue): super._();
  

@override final  double red;
@override final  double green;
@override final  double blue;

/// Create a copy of Rgb
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RgbCopyWith<_Rgb> get copyWith => __$RgbCopyWithImpl<_Rgb>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Rgb&&(identical(other.red, red) || other.red == red)&&(identical(other.green, green) || other.green == green)&&(identical(other.blue, blue) || other.blue == blue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,red,green,blue);
}

@override
String toString() {
    return 'Rgb(red: $red, green: $green, blue: $blue)';
}


}

/// @nodoc
abstract mixin class _$RgbCopyWith<$Res> implements $RgbCopyWith<$Res> {
  factory _$RgbCopyWith(_Rgb value, $Res Function(_Rgb) _then) = __$RgbCopyWithImpl;
@override @useResult
$Res call({
 double red, double green, double blue
});




}
/// @nodoc
class __$RgbCopyWithImpl<$Res>
    implements _$RgbCopyWith<$Res> {
  __$RgbCopyWithImpl(this._self, this._then);

  final _Rgb _self;
  final $Res Function(_Rgb) _then;

/// Create a copy of Rgb
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? red = null,Object? green = null,Object? blue = null,}) {
  return _then(_Rgb(
null == red ? _self.red : red // ignore: cast_nullable_to_non_nullable
as double,null == green ? _self.green : green // ignore: cast_nullable_to_non_nullable
as double,null == blue ? _self.blue : blue // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
