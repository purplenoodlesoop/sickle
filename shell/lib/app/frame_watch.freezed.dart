// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frame_watch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FrameSecond {

 int get second; int get frames; int get dropped; int get gap; int get build; int get raster; int get late; int get facts; int get updates; String get concerns;
/// Create a copy of FrameSecond
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrameSecondCopyWith<FrameSecond> get copyWith => _$FrameSecondCopyWithImpl<FrameSecond>(this as FrameSecond, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FrameSecond;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrameSecond&&(identical(other.second, _this.second) || other.second == _this.second)&&(identical(other.frames, _this.frames) || other.frames == _this.frames)&&(identical(other.dropped, _this.dropped) || other.dropped == _this.dropped)&&(identical(other.gap, _this.gap) || other.gap == _this.gap)&&(identical(other.build, _this.build) || other.build == _this.build)&&(identical(other.raster, _this.raster) || other.raster == _this.raster)&&(identical(other.late, _this.late) || other.late == _this.late)&&(identical(other.facts, _this.facts) || other.facts == _this.facts)&&(identical(other.updates, _this.updates) || other.updates == _this.updates)&&(identical(other.concerns, _this.concerns) || other.concerns == _this.concerns));
}


@override
int get hashCode {
  final _this = this as FrameSecond;
  return Object.hash(runtimeType,_this.second,_this.frames,_this.dropped,_this.gap,_this.build,_this.raster,_this.late,_this.facts,_this.updates,_this.concerns);
}

@override
String toString() {
  final _this = this as FrameSecond;
  return 'FrameSecond(second: ${_this.second}, frames: ${_this.frames}, dropped: ${_this.dropped}, gap: ${_this.gap}, build: ${_this.build}, raster: ${_this.raster}, late: ${_this.late}, facts: ${_this.facts}, updates: ${_this.updates}, concerns: ${_this.concerns})';
}


}

/// @nodoc
abstract mixin class $FrameSecondCopyWith<$Res>  {
  factory $FrameSecondCopyWith(FrameSecond value, $Res Function(FrameSecond) _then) = _$FrameSecondCopyWithImpl;
@useResult
$Res call({
 int second, int frames, int dropped, int gap, int build, int raster, int late, int facts, int updates, String concerns
});




}
/// @nodoc
class _$FrameSecondCopyWithImpl<$Res>
    implements $FrameSecondCopyWith<$Res> {
  _$FrameSecondCopyWithImpl(this._self, this._then);

  final FrameSecond _self;
  final $Res Function(FrameSecond) _then;

/// Create a copy of FrameSecond
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? second = null,Object? frames = null,Object? dropped = null,Object? gap = null,Object? build = null,Object? raster = null,Object? late = null,Object? facts = null,Object? updates = null,Object? concerns = null,}) {
  return _then(FrameSecond(
null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as int,frames: null == frames ? _self.frames : frames // ignore: cast_nullable_to_non_nullable
as int,dropped: null == dropped ? _self.dropped : dropped // ignore: cast_nullable_to_non_nullable
as int,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as int,build: null == build ? _self.build : build // ignore: cast_nullable_to_non_nullable
as int,raster: null == raster ? _self.raster : raster // ignore: cast_nullable_to_non_nullable
as int,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as int,facts: null == facts ? _self.facts : facts // ignore: cast_nullable_to_non_nullable
as int,updates: null == updates ? _self.updates : updates // ignore: cast_nullable_to_non_nullable
as int,concerns: null == concerns ? _self.concerns : concerns // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrameSecond].
extension FrameSecondPatterns on FrameSecond {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrameSecond value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrameSecond() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrameSecond value)  $default,){
final _that = this;
switch (_that) {
case _FrameSecond():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrameSecond value)?  $default,){
final _that = this;
switch (_that) {
case _FrameSecond() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int second,  int frames,  int dropped,  int gap,  int build,  int raster,  int late,  int facts,  int updates,  String concerns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrameSecond() when $default != null:
return $default(_that.second,_that.frames,_that.dropped,_that.gap,_that.build,_that.raster,_that.late,_that.facts,_that.updates,_that.concerns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int second,  int frames,  int dropped,  int gap,  int build,  int raster,  int late,  int facts,  int updates,  String concerns)  $default,) {final _that = this;
switch (_that) {
case _FrameSecond():
return $default(_that.second,_that.frames,_that.dropped,_that.gap,_that.build,_that.raster,_that.late,_that.facts,_that.updates,_that.concerns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int second,  int frames,  int dropped,  int gap,  int build,  int raster,  int late,  int facts,  int updates,  String concerns)?  $default,) {final _that = this;
switch (_that) {
case _FrameSecond() when $default != null:
return $default(_that.second,_that.frames,_that.dropped,_that.gap,_that.build,_that.raster,_that.late,_that.facts,_that.updates,_that.concerns);case _:
  return null;

}
}

}

/// @nodoc


class _FrameSecond extends FrameSecond {
  const _FrameSecond(this.second, {this.frames = 0, this.dropped = 0, this.gap = 0, this.build = 0, this.raster = 0, this.late = 0, this.facts = 0, this.updates = 0, this.concerns = ""}): super._();
  

@override final  int second;
@override@JsonKey() final  int frames;
@override@JsonKey() final  int dropped;
@override@JsonKey() final  int gap;
@override@JsonKey() final  int build;
@override@JsonKey() final  int raster;
@override@JsonKey() final  int late;
@override@JsonKey() final  int facts;
@override@JsonKey() final  int updates;
@override@JsonKey() final  String concerns;

/// Create a copy of FrameSecond
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrameSecondCopyWith<_FrameSecond> get copyWith => __$FrameSecondCopyWithImpl<_FrameSecond>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrameSecond&&(identical(other.second, second) || other.second == second)&&(identical(other.frames, frames) || other.frames == frames)&&(identical(other.dropped, dropped) || other.dropped == dropped)&&(identical(other.gap, gap) || other.gap == gap)&&(identical(other.build, build) || other.build == build)&&(identical(other.raster, raster) || other.raster == raster)&&(identical(other.late, late) || other.late == late)&&(identical(other.facts, facts) || other.facts == facts)&&(identical(other.updates, updates) || other.updates == updates)&&(identical(other.concerns, concerns) || other.concerns == concerns));
}


@override
int get hashCode {
    return Object.hash(runtimeType,second,frames,dropped,gap,build,raster,late,facts,updates,concerns);
}

@override
String toString() {
    return 'FrameSecond(second: $second, frames: $frames, dropped: $dropped, gap: $gap, build: $build, raster: $raster, late: $late, facts: $facts, updates: $updates, concerns: $concerns)';
}


}

/// @nodoc
abstract mixin class _$FrameSecondCopyWith<$Res> implements $FrameSecondCopyWith<$Res> {
  factory _$FrameSecondCopyWith(_FrameSecond value, $Res Function(_FrameSecond) _then) = __$FrameSecondCopyWithImpl;
@override @useResult
$Res call({
 int second, int frames, int dropped, int gap, int build, int raster, int late, int facts, int updates, String concerns
});




}
/// @nodoc
class __$FrameSecondCopyWithImpl<$Res>
    implements _$FrameSecondCopyWith<$Res> {
  __$FrameSecondCopyWithImpl(this._self, this._then);

  final _FrameSecond _self;
  final $Res Function(_FrameSecond) _then;

/// Create a copy of FrameSecond
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? second = null,Object? frames = null,Object? dropped = null,Object? gap = null,Object? build = null,Object? raster = null,Object? late = null,Object? facts = null,Object? updates = null,Object? concerns = null,}) {
  return _then(_FrameSecond(
null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as int,frames: null == frames ? _self.frames : frames // ignore: cast_nullable_to_non_nullable
as int,dropped: null == dropped ? _self.dropped : dropped // ignore: cast_nullable_to_non_nullable
as int,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as int,build: null == build ? _self.build : build // ignore: cast_nullable_to_non_nullable
as int,raster: null == raster ? _self.raster : raster // ignore: cast_nullable_to_non_nullable
as int,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as int,facts: null == facts ? _self.facts : facts // ignore: cast_nullable_to_non_nullable
as int,updates: null == updates ? _self.updates : updates // ignore: cast_nullable_to_non_nullable
as int,concerns: null == concerns ? _self.concerns : concerns // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
