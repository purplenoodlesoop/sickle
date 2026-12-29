// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'standing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Standing {

 bool get watched; bool get busy; int get downloads; int get privateWindows; int get privateTabs; int get littleWindows; int get typedPages; int get capturingPages;
/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StandingCopyWith<Standing> get copyWith => _$StandingCopyWithImpl<Standing>(this as Standing, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Standing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Standing&&(identical(other.watched, _this.watched) || other.watched == _this.watched)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.downloads, _this.downloads) || other.downloads == _this.downloads)&&(identical(other.privateWindows, _this.privateWindows) || other.privateWindows == _this.privateWindows)&&(identical(other.privateTabs, _this.privateTabs) || other.privateTabs == _this.privateTabs)&&(identical(other.littleWindows, _this.littleWindows) || other.littleWindows == _this.littleWindows)&&(identical(other.typedPages, _this.typedPages) || other.typedPages == _this.typedPages)&&(identical(other.capturingPages, _this.capturingPages) || other.capturingPages == _this.capturingPages));
}


@override
int get hashCode {
  final _this = this as Standing;
  return Object.hash(runtimeType,_this.watched,_this.busy,_this.downloads,_this.privateWindows,_this.privateTabs,_this.littleWindows,_this.typedPages,_this.capturingPages);
}

@override
String toString() {
  final _this = this as Standing;
  return 'Standing(watched: ${_this.watched}, busy: ${_this.busy}, downloads: ${_this.downloads}, privateWindows: ${_this.privateWindows}, privateTabs: ${_this.privateTabs}, littleWindows: ${_this.littleWindows}, typedPages: ${_this.typedPages}, capturingPages: ${_this.capturingPages})';
}


}

/// @nodoc
abstract mixin class $StandingCopyWith<$Res>  {
  factory $StandingCopyWith(Standing value, $Res Function(Standing) _then) = _$StandingCopyWithImpl;
@useResult
$Res call({
 bool watched, bool busy, int downloads, int privateWindows, int privateTabs, int littleWindows, int typedPages, int capturingPages
});




}
/// @nodoc
class _$StandingCopyWithImpl<$Res>
    implements $StandingCopyWith<$Res> {
  _$StandingCopyWithImpl(this._self, this._then);

  final Standing _self;
  final $Res Function(Standing) _then;

/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? watched = null,Object? busy = null,Object? downloads = null,Object? privateWindows = null,Object? privateTabs = null,Object? littleWindows = null,Object? typedPages = null,Object? capturingPages = null,}) {
  return _then(Standing(
watched: null == watched ? _self.watched : watched // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,downloads: null == downloads ? _self.downloads : downloads // ignore: cast_nullable_to_non_nullable
as int,privateWindows: null == privateWindows ? _self.privateWindows : privateWindows // ignore: cast_nullable_to_non_nullable
as int,privateTabs: null == privateTabs ? _self.privateTabs : privateTabs // ignore: cast_nullable_to_non_nullable
as int,littleWindows: null == littleWindows ? _self.littleWindows : littleWindows // ignore: cast_nullable_to_non_nullable
as int,typedPages: null == typedPages ? _self.typedPages : typedPages // ignore: cast_nullable_to_non_nullable
as int,capturingPages: null == capturingPages ? _self.capturingPages : capturingPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Standing].
extension StandingPatterns on Standing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Standing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Standing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Standing value)  $default,){
final _that = this;
switch (_that) {
case _Standing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Standing value)?  $default,){
final _that = this;
switch (_that) {
case _Standing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool watched,  bool busy,  int downloads,  int privateWindows,  int privateTabs,  int littleWindows,  int typedPages,  int capturingPages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Standing() when $default != null:
return $default(_that.watched,_that.busy,_that.downloads,_that.privateWindows,_that.privateTabs,_that.littleWindows,_that.typedPages,_that.capturingPages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool watched,  bool busy,  int downloads,  int privateWindows,  int privateTabs,  int littleWindows,  int typedPages,  int capturingPages)  $default,) {final _that = this;
switch (_that) {
case _Standing():
return $default(_that.watched,_that.busy,_that.downloads,_that.privateWindows,_that.privateTabs,_that.littleWindows,_that.typedPages,_that.capturingPages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool watched,  bool busy,  int downloads,  int privateWindows,  int privateTabs,  int littleWindows,  int typedPages,  int capturingPages)?  $default,) {final _that = this;
switch (_that) {
case _Standing() when $default != null:
return $default(_that.watched,_that.busy,_that.downloads,_that.privateWindows,_that.privateTabs,_that.littleWindows,_that.typedPages,_that.capturingPages);case _:
  return null;

}
}

}

/// @nodoc


class _Standing extends Standing {
  const _Standing({this.watched = false, this.busy = false, this.downloads = 0, this.privateWindows = 0, this.privateTabs = 0, this.littleWindows = 0, this.typedPages = 0, this.capturingPages = 0}): super._();
  

@override@JsonKey() final  bool watched;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  int downloads;
@override@JsonKey() final  int privateWindows;
@override@JsonKey() final  int privateTabs;
@override@JsonKey() final  int littleWindows;
@override@JsonKey() final  int typedPages;
@override@JsonKey() final  int capturingPages;

/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StandingCopyWith<_Standing> get copyWith => __$StandingCopyWithImpl<_Standing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Standing&&(identical(other.watched, watched) || other.watched == watched)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.downloads, downloads) || other.downloads == downloads)&&(identical(other.privateWindows, privateWindows) || other.privateWindows == privateWindows)&&(identical(other.privateTabs, privateTabs) || other.privateTabs == privateTabs)&&(identical(other.littleWindows, littleWindows) || other.littleWindows == littleWindows)&&(identical(other.typedPages, typedPages) || other.typedPages == typedPages)&&(identical(other.capturingPages, capturingPages) || other.capturingPages == capturingPages));
}


@override
int get hashCode {
    return Object.hash(runtimeType,watched,busy,downloads,privateWindows,privateTabs,littleWindows,typedPages,capturingPages);
}

@override
String toString() {
    return 'Standing(watched: $watched, busy: $busy, downloads: $downloads, privateWindows: $privateWindows, privateTabs: $privateTabs, littleWindows: $littleWindows, typedPages: $typedPages, capturingPages: $capturingPages)';
}


}

/// @nodoc
abstract mixin class _$StandingCopyWith<$Res> implements $StandingCopyWith<$Res> {
  factory _$StandingCopyWith(_Standing value, $Res Function(_Standing) _then) = __$StandingCopyWithImpl;
@override @useResult
$Res call({
 bool watched, bool busy, int downloads, int privateWindows, int privateTabs, int littleWindows, int typedPages, int capturingPages
});




}
/// @nodoc
class __$StandingCopyWithImpl<$Res>
    implements _$StandingCopyWith<$Res> {
  __$StandingCopyWithImpl(this._self, this._then);

  final _Standing _self;
  final $Res Function(_Standing) _then;

/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? watched = null,Object? busy = null,Object? downloads = null,Object? privateWindows = null,Object? privateTabs = null,Object? littleWindows = null,Object? typedPages = null,Object? capturingPages = null,}) {
  return _then(_Standing(
watched: null == watched ? _self.watched : watched // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,downloads: null == downloads ? _self.downloads : downloads // ignore: cast_nullable_to_non_nullable
as int,privateWindows: null == privateWindows ? _self.privateWindows : privateWindows // ignore: cast_nullable_to_non_nullable
as int,privateTabs: null == privateTabs ? _self.privateTabs : privateTabs // ignore: cast_nullable_to_non_nullable
as int,littleWindows: null == littleWindows ? _self.littleWindows : littleWindows // ignore: cast_nullable_to_non_nullable
as int,typedPages: null == typedPages ? _self.typedPages : typedPages // ignore: cast_nullable_to_non_nullable
as int,capturingPages: null == capturingPages ? _self.capturingPages : capturingPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
