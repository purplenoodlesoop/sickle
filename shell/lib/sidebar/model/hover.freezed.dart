// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hover.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Hover {

 String get tabId; double get top;
/// Create a copy of Hover
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HoverCopyWith<Hover> get copyWith => _$HoverCopyWithImpl<Hover>(this as Hover, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Hover;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Hover&&(identical(other.tabId, _this.tabId) || other.tabId == _this.tabId)&&(identical(other.top, _this.top) || other.top == _this.top));
}


@override
int get hashCode {
  final _this = this as Hover;
  return Object.hash(runtimeType,_this.tabId,_this.top);
}

@override
String toString() {
  final _this = this as Hover;
  return 'Hover(tabId: ${_this.tabId}, top: ${_this.top})';
}


}

/// @nodoc
abstract mixin class $HoverCopyWith<$Res>  {
  factory $HoverCopyWith(Hover value, $Res Function(Hover) _then) = _$HoverCopyWithImpl;
@useResult
$Res call({
 String tabId, double top
});




}
/// @nodoc
class _$HoverCopyWithImpl<$Res>
    implements $HoverCopyWith<$Res> {
  _$HoverCopyWithImpl(this._self, this._then);

  final Hover _self;
  final $Res Function(Hover) _then;

/// Create a copy of Hover
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tabId = null,Object? top = null,}) {
  return _then(Hover(
null == tabId ? _self.tabId : tabId // ignore: cast_nullable_to_non_nullable
as String,null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Hover].
extension HoverPatterns on Hover {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Hover value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Hover() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Hover value)  $default,){
final _that = this;
switch (_that) {
case _Hover():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Hover value)?  $default,){
final _that = this;
switch (_that) {
case _Hover() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tabId,  double top)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Hover() when $default != null:
return $default(_that.tabId,_that.top);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tabId,  double top)  $default,) {final _that = this;
switch (_that) {
case _Hover():
return $default(_that.tabId,_that.top);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tabId,  double top)?  $default,) {final _that = this;
switch (_that) {
case _Hover() when $default != null:
return $default(_that.tabId,_that.top);case _:
  return null;

}
}

}

/// @nodoc


class _Hover implements Hover {
  const _Hover(this.tabId, this.top);
  

@override final  String tabId;
@override final  double top;

/// Create a copy of Hover
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HoverCopyWith<_Hover> get copyWith => __$HoverCopyWithImpl<_Hover>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Hover&&(identical(other.tabId, tabId) || other.tabId == tabId)&&(identical(other.top, top) || other.top == top));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tabId,top);
}

@override
String toString() {
    return 'Hover(tabId: $tabId, top: $top)';
}


}

/// @nodoc
abstract mixin class _$HoverCopyWith<$Res> implements $HoverCopyWith<$Res> {
  factory _$HoverCopyWith(_Hover value, $Res Function(_Hover) _then) = __$HoverCopyWithImpl;
@override @useResult
$Res call({
 String tabId, double top
});




}
/// @nodoc
class __$HoverCopyWithImpl<$Res>
    implements _$HoverCopyWith<$Res> {
  __$HoverCopyWithImpl(this._self, this._then);

  final _Hover _self;
  final $Res Function(_Hover) _then;

/// Create a copy of Hover
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tabId = null,Object? top = null,}) {
  return _then(_Hover(
null == tabId ? _self.tabId : tabId // ignore: cast_nullable_to_non_nullable
as String,null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
