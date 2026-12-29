// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'swipe.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SwipePhase {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SwipePhase);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SwipePhase()';
}


}

/// @nodoc
class $SwipePhaseCopyWith<$Res>  {
$SwipePhaseCopyWith(SwipePhase _, $Res Function(SwipePhase) __);
}


/// Adds pattern-matching-related methods to [SwipePhase].
extension SwipePhasePatterns on SwipePhase {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SwipeIdle value)?  idle,TResult Function( SwipeScrolling value)?  scrolling,TResult Function( SwipeDragging value)?  dragging,TResult Function( SwipeSettling value)?  settling,TResult Function( SwipeWaiting value)?  waiting,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SwipeIdle() when idle != null:
return idle(_that);case SwipeScrolling() when scrolling != null:
return scrolling(_that);case SwipeDragging() when dragging != null:
return dragging(_that);case SwipeSettling() when settling != null:
return settling(_that);case SwipeWaiting() when waiting != null:
return waiting(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SwipeIdle value)  idle,required TResult Function( SwipeScrolling value)  scrolling,required TResult Function( SwipeDragging value)  dragging,required TResult Function( SwipeSettling value)  settling,required TResult Function( SwipeWaiting value)  waiting,}){
final _that = this;
switch (_that) {
case SwipeIdle():
return idle(_that);case SwipeScrolling():
return scrolling(_that);case SwipeDragging():
return dragging(_that);case SwipeSettling():
return settling(_that);case SwipeWaiting():
return waiting(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SwipeIdle value)?  idle,TResult? Function( SwipeScrolling value)?  scrolling,TResult? Function( SwipeDragging value)?  dragging,TResult? Function( SwipeSettling value)?  settling,TResult? Function( SwipeWaiting value)?  waiting,}){
final _that = this;
switch (_that) {
case SwipeIdle() when idle != null:
return idle(_that);case SwipeScrolling() when scrolling != null:
return scrolling(_that);case SwipeDragging() when dragging != null:
return dragging(_that);case SwipeSettling() when settling != null:
return settling(_that);case SwipeWaiting() when waiting != null:
return waiting(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  scrolling,TResult Function( double offset)?  dragging,TResult Function( double from,  int towards,  String? enteringId,  TiersView? leaving)?  settling,TResult Function( String enteringId)?  waiting,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SwipeIdle() when idle != null:
return idle();case SwipeScrolling() when scrolling != null:
return scrolling();case SwipeDragging() when dragging != null:
return dragging(_that.offset);case SwipeSettling() when settling != null:
return settling(_that.from,_that.towards,_that.enteringId,_that.leaving);case SwipeWaiting() when waiting != null:
return waiting(_that.enteringId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  scrolling,required TResult Function( double offset)  dragging,required TResult Function( double from,  int towards,  String? enteringId,  TiersView? leaving)  settling,required TResult Function( String enteringId)  waiting,}) {final _that = this;
switch (_that) {
case SwipeIdle():
return idle();case SwipeScrolling():
return scrolling();case SwipeDragging():
return dragging(_that.offset);case SwipeSettling():
return settling(_that.from,_that.towards,_that.enteringId,_that.leaving);case SwipeWaiting():
return waiting(_that.enteringId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  scrolling,TResult? Function( double offset)?  dragging,TResult? Function( double from,  int towards,  String? enteringId,  TiersView? leaving)?  settling,TResult? Function( String enteringId)?  waiting,}) {final _that = this;
switch (_that) {
case SwipeIdle() when idle != null:
return idle();case SwipeScrolling() when scrolling != null:
return scrolling();case SwipeDragging() when dragging != null:
return dragging(_that.offset);case SwipeSettling() when settling != null:
return settling(_that.from,_that.towards,_that.enteringId,_that.leaving);case SwipeWaiting() when waiting != null:
return waiting(_that.enteringId);case _:
  return null;

}
}

}

/// @nodoc


class SwipeIdle implements SwipePhase {
  const SwipeIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SwipeIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SwipePhase.idle()';
}


}




/// @nodoc


class SwipeScrolling implements SwipePhase {
  const SwipeScrolling();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SwipeScrolling);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SwipePhase.scrolling()';
}


}




/// @nodoc


class SwipeDragging implements SwipePhase {
  const SwipeDragging(this.offset);
  

 final  double offset;

/// Create a copy of SwipePhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SwipeDraggingCopyWith<SwipeDragging> get copyWith => _$SwipeDraggingCopyWithImpl<SwipeDragging>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SwipeDragging&&(identical(other.offset, offset) || other.offset == offset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,offset);
}

@override
String toString() {
    return 'SwipePhase.dragging(offset: $offset)';
}


}

/// @nodoc
abstract mixin class $SwipeDraggingCopyWith<$Res> implements $SwipePhaseCopyWith<$Res> {
  factory $SwipeDraggingCopyWith(SwipeDragging value, $Res Function(SwipeDragging) _then) = _$SwipeDraggingCopyWithImpl;
@useResult
$Res call({
 double offset
});




}
/// @nodoc
class _$SwipeDraggingCopyWithImpl<$Res>
    implements $SwipeDraggingCopyWith<$Res> {
  _$SwipeDraggingCopyWithImpl(this._self, this._then);

  final SwipeDragging _self;
  final $Res Function(SwipeDragging) _then;

/// Create a copy of SwipePhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? offset = null,}) {
  return _then(SwipeDragging(
null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SwipeSettling implements SwipePhase {
  const SwipeSettling({required this.from, required this.towards, required this.enteringId, required this.leaving});
  

 final  double from;
 final  int towards;
 final  String? enteringId;
 final  TiersView? leaving;

/// Create a copy of SwipePhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SwipeSettlingCopyWith<SwipeSettling> get copyWith => _$SwipeSettlingCopyWithImpl<SwipeSettling>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SwipeSettling&&(identical(other.from, from) || other.from == from)&&(identical(other.towards, towards) || other.towards == towards)&&(identical(other.enteringId, enteringId) || other.enteringId == enteringId)&&(identical(other.leaving, leaving) || other.leaving == leaving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,from,towards,enteringId,leaving);
}

@override
String toString() {
    return 'SwipePhase.settling(from: $from, towards: $towards, enteringId: $enteringId, leaving: $leaving)';
}


}

/// @nodoc
abstract mixin class $SwipeSettlingCopyWith<$Res> implements $SwipePhaseCopyWith<$Res> {
  factory $SwipeSettlingCopyWith(SwipeSettling value, $Res Function(SwipeSettling) _then) = _$SwipeSettlingCopyWithImpl;
@useResult
$Res call({
 double from, int towards, String? enteringId, TiersView? leaving
});




}
/// @nodoc
class _$SwipeSettlingCopyWithImpl<$Res>
    implements $SwipeSettlingCopyWith<$Res> {
  _$SwipeSettlingCopyWithImpl(this._self, this._then);

  final SwipeSettling _self;
  final $Res Function(SwipeSettling) _then;

/// Create a copy of SwipePhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? from = null,Object? towards = null,Object? enteringId = freezed,Object? leaving = freezed,}) {
  return _then(SwipeSettling(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as double,towards: null == towards ? _self.towards : towards // ignore: cast_nullable_to_non_nullable
as int,enteringId: freezed == enteringId ? _self.enteringId : enteringId // ignore: cast_nullable_to_non_nullable
as String?,leaving: freezed == leaving ? _self.leaving : leaving // ignore: cast_nullable_to_non_nullable
as TiersView?,
  ));
}


}

/// @nodoc


class SwipeWaiting implements SwipePhase {
  const SwipeWaiting(this.enteringId);
  

 final  String enteringId;

/// Create a copy of SwipePhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SwipeWaitingCopyWith<SwipeWaiting> get copyWith => _$SwipeWaitingCopyWithImpl<SwipeWaiting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SwipeWaiting&&(identical(other.enteringId, enteringId) || other.enteringId == enteringId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enteringId);
}

@override
String toString() {
    return 'SwipePhase.waiting(enteringId: $enteringId)';
}


}

/// @nodoc
abstract mixin class $SwipeWaitingCopyWith<$Res> implements $SwipePhaseCopyWith<$Res> {
  factory $SwipeWaitingCopyWith(SwipeWaiting value, $Res Function(SwipeWaiting) _then) = _$SwipeWaitingCopyWithImpl;
@useResult
$Res call({
 String enteringId
});




}
/// @nodoc
class _$SwipeWaitingCopyWithImpl<$Res>
    implements $SwipeWaitingCopyWith<$Res> {
  _$SwipeWaitingCopyWithImpl(this._self, this._then);

  final SwipeWaiting _self;
  final $Res Function(SwipeWaiting) _then;

/// Create a copy of SwipePhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enteringId = null,}) {
  return _then(SwipeWaiting(
null == enteringId ? _self.enteringId : enteringId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SpaceSwipe {

 String? get shownId; SwipePhase get phase; DateTime? get coolUntil;
/// Create a copy of SpaceSwipe
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceSwipeCopyWith<SpaceSwipe> get copyWith => _$SpaceSwipeCopyWithImpl<SpaceSwipe>(this as SpaceSwipe, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SpaceSwipe;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceSwipe&&(identical(other.shownId, _this.shownId) || other.shownId == _this.shownId)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.coolUntil, _this.coolUntil) || other.coolUntil == _this.coolUntil));
}


@override
int get hashCode {
  final _this = this as SpaceSwipe;
  return Object.hash(runtimeType,_this.shownId,_this.phase,_this.coolUntil);
}

@override
String toString() {
  final _this = this as SpaceSwipe;
  return 'SpaceSwipe(shownId: ${_this.shownId}, phase: ${_this.phase}, coolUntil: ${_this.coolUntil})';
}


}

/// @nodoc
abstract mixin class $SpaceSwipeCopyWith<$Res>  {
  factory $SpaceSwipeCopyWith(SpaceSwipe value, $Res Function(SpaceSwipe) _then) = _$SpaceSwipeCopyWithImpl;
@useResult
$Res call({
 String? shownId, SwipePhase phase, DateTime? coolUntil
});


$SwipePhaseCopyWith<$Res> get phase;

}
/// @nodoc
class _$SpaceSwipeCopyWithImpl<$Res>
    implements $SpaceSwipeCopyWith<$Res> {
  _$SpaceSwipeCopyWithImpl(this._self, this._then);

  final SpaceSwipe _self;
  final $Res Function(SpaceSwipe) _then;

/// Create a copy of SpaceSwipe
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shownId = freezed,Object? phase = null,Object? coolUntil = freezed,}) {
  return _then(SpaceSwipe(
shownId: freezed == shownId ? _self.shownId : shownId // ignore: cast_nullable_to_non_nullable
as String?,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SwipePhase,coolUntil: freezed == coolUntil ? _self.coolUntil : coolUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of SpaceSwipe
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SwipePhaseCopyWith<$Res> get phase {
  
  return $SwipePhaseCopyWith<$Res>(_self.phase, (value) {
    return _then(_self.copyWith(phase: value));
  });
}
}


/// Adds pattern-matching-related methods to [SpaceSwipe].
extension SpaceSwipePatterns on SpaceSwipe {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceSwipe value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceSwipe() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceSwipe value)  $default,){
final _that = this;
switch (_that) {
case _SpaceSwipe():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceSwipe value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceSwipe() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? shownId,  SwipePhase phase,  DateTime? coolUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceSwipe() when $default != null:
return $default(_that.shownId,_that.phase,_that.coolUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? shownId,  SwipePhase phase,  DateTime? coolUntil)  $default,) {final _that = this;
switch (_that) {
case _SpaceSwipe():
return $default(_that.shownId,_that.phase,_that.coolUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? shownId,  SwipePhase phase,  DateTime? coolUntil)?  $default,) {final _that = this;
switch (_that) {
case _SpaceSwipe() when $default != null:
return $default(_that.shownId,_that.phase,_that.coolUntil);case _:
  return null;

}
}

}

/// @nodoc


class _SpaceSwipe extends SpaceSwipe {
  const _SpaceSwipe({this.shownId, this.phase = const SwipePhase.idle(), this.coolUntil}): super._();
  

@override final  String? shownId;
@override@JsonKey() final  SwipePhase phase;
@override final  DateTime? coolUntil;

/// Create a copy of SpaceSwipe
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceSwipeCopyWith<_SpaceSwipe> get copyWith => __$SpaceSwipeCopyWithImpl<_SpaceSwipe>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceSwipe&&(identical(other.shownId, shownId) || other.shownId == shownId)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.coolUntil, coolUntil) || other.coolUntil == coolUntil));
}


@override
int get hashCode {
    return Object.hash(runtimeType,shownId,phase,coolUntil);
}

@override
String toString() {
    return 'SpaceSwipe(shownId: $shownId, phase: $phase, coolUntil: $coolUntil)';
}


}

/// @nodoc
abstract mixin class _$SpaceSwipeCopyWith<$Res> implements $SpaceSwipeCopyWith<$Res> {
  factory _$SpaceSwipeCopyWith(_SpaceSwipe value, $Res Function(_SpaceSwipe) _then) = __$SpaceSwipeCopyWithImpl;
@override @useResult
$Res call({
 String? shownId, SwipePhase phase, DateTime? coolUntil
});


@override $SwipePhaseCopyWith<$Res> get phase;

}
/// @nodoc
class __$SpaceSwipeCopyWithImpl<$Res>
    implements _$SpaceSwipeCopyWith<$Res> {
  __$SpaceSwipeCopyWithImpl(this._self, this._then);

  final _SpaceSwipe _self;
  final $Res Function(_SpaceSwipe) _then;

/// Create a copy of SpaceSwipe
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shownId = freezed,Object? phase = null,Object? coolUntil = freezed,}) {
  return _then(_SpaceSwipe(
shownId: freezed == shownId ? _self.shownId : shownId // ignore: cast_nullable_to_non_nullable
as String?,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SwipePhase,coolUntil: freezed == coolUntil ? _self.coolUntil : coolUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of SpaceSwipe
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SwipePhaseCopyWith<$Res> get phase {
  
  return $SwipePhaseCopyWith<$Res>(_self.phase, (value) {
    return _then(_self.copyWith(phase: value));
  });
}
}

// dart format on
