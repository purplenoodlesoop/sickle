// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'switcher.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Switcher {

 bool get open; IList<TabView> get tabs; int get index;
/// Create a copy of Switcher
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SwitcherCopyWith<Switcher> get copyWith => _$SwitcherCopyWithImpl<Switcher>(this as Switcher, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Switcher;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Switcher&&(identical(other.open, _this.open) || other.open == _this.open)&&const DeepCollectionEquality().equals(other.tabs, _this.tabs)&&(identical(other.index, _this.index) || other.index == _this.index));
}


@override
int get hashCode {
  final _this = this as Switcher;
  return Object.hash(runtimeType,_this.open,const DeepCollectionEquality().hash(_this.tabs),_this.index);
}

@override
String toString() {
  final _this = this as Switcher;
  return 'Switcher(open: ${_this.open}, tabs: ${_this.tabs}, index: ${_this.index})';
}


}

/// @nodoc
abstract mixin class $SwitcherCopyWith<$Res>  {
  factory $SwitcherCopyWith(Switcher value, $Res Function(Switcher) _then) = _$SwitcherCopyWithImpl;
@useResult
$Res call({
 bool open, IList<TabView> tabs, int index
});




}
/// @nodoc
class _$SwitcherCopyWithImpl<$Res>
    implements $SwitcherCopyWith<$Res> {
  _$SwitcherCopyWithImpl(this._self, this._then);

  final Switcher _self;
  final $Res Function(Switcher) _then;

/// Create a copy of Switcher
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? open = null,Object? tabs = null,Object? index = null,}) {
  return _then(Switcher(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as bool,tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as IList<TabView>,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Switcher].
extension SwitcherPatterns on Switcher {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Switcher value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Switcher() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Switcher value)  $default,){
final _that = this;
switch (_that) {
case _Switcher():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Switcher value)?  $default,){
final _that = this;
switch (_that) {
case _Switcher() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool open,  IList<TabView> tabs,  int index)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Switcher() when $default != null:
return $default(_that.open,_that.tabs,_that.index);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool open,  IList<TabView> tabs,  int index)  $default,) {final _that = this;
switch (_that) {
case _Switcher():
return $default(_that.open,_that.tabs,_that.index);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool open,  IList<TabView> tabs,  int index)?  $default,) {final _that = this;
switch (_that) {
case _Switcher() when $default != null:
return $default(_that.open,_that.tabs,_that.index);case _:
  return null;

}
}

}

/// @nodoc


class _Switcher extends Switcher {
  const _Switcher({required this.open, this.tabs = const IListConst([]), this.index = 0}): super._();
  

@override final  bool open;
@override@JsonKey() final  IList<TabView> tabs;
@override@JsonKey() final  int index;

/// Create a copy of Switcher
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SwitcherCopyWith<_Switcher> get copyWith => __$SwitcherCopyWithImpl<_Switcher>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Switcher&&(identical(other.open, open) || other.open == open)&&const DeepCollectionEquality().equals(other.tabs, tabs)&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,open,const DeepCollectionEquality().hash(tabs),index);
}

@override
String toString() {
    return 'Switcher(open: $open, tabs: $tabs, index: $index)';
}


}

/// @nodoc
abstract mixin class _$SwitcherCopyWith<$Res> implements $SwitcherCopyWith<$Res> {
  factory _$SwitcherCopyWith(_Switcher value, $Res Function(_Switcher) _then) = __$SwitcherCopyWithImpl;
@override @useResult
$Res call({
 bool open, IList<TabView> tabs, int index
});




}
/// @nodoc
class __$SwitcherCopyWithImpl<$Res>
    implements _$SwitcherCopyWith<$Res> {
  __$SwitcherCopyWithImpl(this._self, this._then);

  final _Switcher _self;
  final $Res Function(_Switcher) _then;

/// Create a copy of Switcher
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? open = null,Object? tabs = null,Object? index = null,}) {
  return _then(_Switcher(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as bool,tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as IList<TabView>,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
