// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'menu.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MenuRequest {

 MenuKind get kind; String get id; double get x; double get y;
/// Create a copy of MenuRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuRequestCopyWith<MenuRequest> get copyWith => _$MenuRequestCopyWithImpl<MenuRequest>(this as MenuRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MenuRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuRequest&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}


@override
int get hashCode {
  final _this = this as MenuRequest;
  return Object.hash(runtimeType,_this.kind,_this.id,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as MenuRequest;
  return 'MenuRequest(kind: ${_this.kind}, id: ${_this.id}, x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $MenuRequestCopyWith<$Res>  {
  factory $MenuRequestCopyWith(MenuRequest value, $Res Function(MenuRequest) _then) = _$MenuRequestCopyWithImpl;
@useResult
$Res call({
 MenuKind kind, String id, double x, double y
});




}
/// @nodoc
class _$MenuRequestCopyWithImpl<$Res>
    implements $MenuRequestCopyWith<$Res> {
  _$MenuRequestCopyWithImpl(this._self, this._then);

  final MenuRequest _self;
  final $Res Function(MenuRequest) _then;

/// Create a copy of MenuRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? id = null,Object? x = null,Object? y = null,}) {
  return _then(MenuRequest(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MenuKind,null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuRequest].
extension MenuRequestPatterns on MenuRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuRequest value)  $default,){
final _that = this;
switch (_that) {
case _MenuRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MenuRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MenuKind kind,  String id,  double x,  double y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuRequest() when $default != null:
return $default(_that.kind,_that.id,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MenuKind kind,  String id,  double x,  double y)  $default,) {final _that = this;
switch (_that) {
case _MenuRequest():
return $default(_that.kind,_that.id,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MenuKind kind,  String id,  double x,  double y)?  $default,) {final _that = this;
switch (_that) {
case _MenuRequest() when $default != null:
return $default(_that.kind,_that.id,_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc


class _MenuRequest implements MenuRequest {
  const _MenuRequest(this.kind, this.id, this.x, this.y);
  

@override final  MenuKind kind;
@override final  String id;
@override final  double x;
@override final  double y;

/// Create a copy of MenuRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuRequestCopyWith<_MenuRequest> get copyWith => __$MenuRequestCopyWithImpl<_MenuRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuRequest&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,id,x,y);
}

@override
String toString() {
    return 'MenuRequest(kind: $kind, id: $id, x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$MenuRequestCopyWith<$Res> implements $MenuRequestCopyWith<$Res> {
  factory _$MenuRequestCopyWith(_MenuRequest value, $Res Function(_MenuRequest) _then) = __$MenuRequestCopyWithImpl;
@override @useResult
$Res call({
 MenuKind kind, String id, double x, double y
});




}
/// @nodoc
class __$MenuRequestCopyWithImpl<$Res>
    implements _$MenuRequestCopyWith<$Res> {
  __$MenuRequestCopyWithImpl(this._self, this._then);

  final _MenuRequest _self;
  final $Res Function(_MenuRequest) _then;

/// Create a copy of MenuRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? id = null,Object? x = null,Object? y = null,}) {
  return _then(_MenuRequest(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MenuKind,null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
