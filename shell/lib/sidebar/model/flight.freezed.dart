// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flight.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Flight {

 TabView get tab; Rect get from; Rect get to; TierKind get fromTier; TierKind get toTier;
/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlightCopyWith<Flight> get copyWith => _$FlightCopyWithImpl<Flight>(this as Flight, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Flight;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Flight&&(identical(other.tab, _this.tab) || other.tab == _this.tab)&&const DeepCollectionEquality().equals(other.from, _this.from)&&const DeepCollectionEquality().equals(other.to, _this.to)&&(identical(other.fromTier, _this.fromTier) || other.fromTier == _this.fromTier)&&(identical(other.toTier, _this.toTier) || other.toTier == _this.toTier));
}


@override
int get hashCode {
  final _this = this as Flight;
  return Object.hash(runtimeType,_this.tab,const DeepCollectionEquality().hash(_this.from),const DeepCollectionEquality().hash(_this.to),_this.fromTier,_this.toTier);
}

@override
String toString() {
  final _this = this as Flight;
  return 'Flight(tab: ${_this.tab}, from: ${_this.from}, to: ${_this.to}, fromTier: ${_this.fromTier}, toTier: ${_this.toTier})';
}


}

/// @nodoc
abstract mixin class $FlightCopyWith<$Res>  {
  factory $FlightCopyWith(Flight value, $Res Function(Flight) _then) = _$FlightCopyWithImpl;
@useResult
$Res call({
 TabView tab, Rect from, Rect to, TierKind fromTier, TierKind toTier
});




}
/// @nodoc
class _$FlightCopyWithImpl<$Res>
    implements $FlightCopyWith<$Res> {
  _$FlightCopyWithImpl(this._self, this._then);

  final Flight _self;
  final $Res Function(Flight) _then;

/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tab = null,Object? from = freezed,Object? to = freezed,Object? fromTier = null,Object? toTier = null,}) {
  return _then(Flight(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as TabView,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Rect,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Rect,fromTier: null == fromTier ? _self.fromTier : fromTier // ignore: cast_nullable_to_non_nullable
as TierKind,toTier: null == toTier ? _self.toTier : toTier // ignore: cast_nullable_to_non_nullable
as TierKind,
  ));
}

}


/// Adds pattern-matching-related methods to [Flight].
extension FlightPatterns on Flight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Flight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Flight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Flight value)  $default,){
final _that = this;
switch (_that) {
case _Flight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Flight value)?  $default,){
final _that = this;
switch (_that) {
case _Flight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TabView tab,  Rect from,  Rect to,  TierKind fromTier,  TierKind toTier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Flight() when $default != null:
return $default(_that.tab,_that.from,_that.to,_that.fromTier,_that.toTier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TabView tab,  Rect from,  Rect to,  TierKind fromTier,  TierKind toTier)  $default,) {final _that = this;
switch (_that) {
case _Flight():
return $default(_that.tab,_that.from,_that.to,_that.fromTier,_that.toTier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TabView tab,  Rect from,  Rect to,  TierKind fromTier,  TierKind toTier)?  $default,) {final _that = this;
switch (_that) {
case _Flight() when $default != null:
return $default(_that.tab,_that.from,_that.to,_that.fromTier,_that.toTier);case _:
  return null;

}
}

}

/// @nodoc


class _Flight implements Flight {
  const _Flight({required this.tab, required this.from, required this.to, required this.fromTier, required this.toTier});
  

@override final  TabView tab;
@override final  Rect from;
@override final  Rect to;
@override final  TierKind fromTier;
@override final  TierKind toTier;

/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlightCopyWith<_Flight> get copyWith => __$FlightCopyWithImpl<_Flight>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Flight&&(identical(other.tab, tab) || other.tab == tab)&&const DeepCollectionEquality().equals(other.from, from)&&const DeepCollectionEquality().equals(other.to, to)&&(identical(other.fromTier, fromTier) || other.fromTier == fromTier)&&(identical(other.toTier, toTier) || other.toTier == toTier));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab,const DeepCollectionEquality().hash(from),const DeepCollectionEquality().hash(to),fromTier,toTier);
}

@override
String toString() {
    return 'Flight(tab: $tab, from: $from, to: $to, fromTier: $fromTier, toTier: $toTier)';
}


}

/// @nodoc
abstract mixin class _$FlightCopyWith<$Res> implements $FlightCopyWith<$Res> {
  factory _$FlightCopyWith(_Flight value, $Res Function(_Flight) _then) = __$FlightCopyWithImpl;
@override @useResult
$Res call({
 TabView tab, Rect from, Rect to, TierKind fromTier, TierKind toTier
});




}
/// @nodoc
class __$FlightCopyWithImpl<$Res>
    implements _$FlightCopyWith<$Res> {
  __$FlightCopyWithImpl(this._self, this._then);

  final _Flight _self;
  final $Res Function(_Flight) _then;

/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,Object? from = freezed,Object? to = freezed,Object? fromTier = null,Object? toTier = null,}) {
  return _then(_Flight(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as TabView,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Rect,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Rect,fromTier: null == fromTier ? _self.fromTier : fromTier // ignore: cast_nullable_to_non_nullable
as TierKind,toTier: null == toTier ? _self.toTier : toTier // ignore: cast_nullable_to_non_nullable
as TierKind,
  ));
}


}

// dart format on
