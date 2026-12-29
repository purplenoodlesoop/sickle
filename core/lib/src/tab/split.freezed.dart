// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'split.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Split {

 String get id; IList<Tab> get panes; SplitLayout get layout; String? get focused; IList<double> get fractions;
/// Create a copy of Split
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SplitCopyWith<Split> get copyWith => _$SplitCopyWithImpl<Split>(this as Split, _$identity);

  /// Serializes this Split to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Split;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Split&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.panes, _this.panes)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.focused, _this.focused) || other.focused == _this.focused)&&const DeepCollectionEquality().equals(other.fractions, _this.fractions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Split;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.panes),_this.layout,_this.focused,const DeepCollectionEquality().hash(_this.fractions));
}

@override
String toString() {
  final _this = this as Split;
  return 'Split(id: ${_this.id}, panes: ${_this.panes}, layout: ${_this.layout}, focused: ${_this.focused}, fractions: ${_this.fractions})';
}


}

/// @nodoc
abstract mixin class $SplitCopyWith<$Res>  {
  factory $SplitCopyWith(Split value, $Res Function(Split) _then) = _$SplitCopyWithImpl;
@useResult
$Res call({
 String id, IList<Tab> panes, SplitLayout layout, String? focused, IList<double> fractions
});




}
/// @nodoc
class _$SplitCopyWithImpl<$Res>
    implements $SplitCopyWith<$Res> {
  _$SplitCopyWithImpl(this._self, this._then);

  final Split _self;
  final $Res Function(Split) _then;

/// Create a copy of Split
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? panes = null,Object? layout = null,Object? focused = freezed,Object? fractions = null,}) {
  return _then(Split(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,panes: null == panes ? _self.panes : panes // ignore: cast_nullable_to_non_nullable
as IList<Tab>,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as SplitLayout,focused: freezed == focused ? _self.focused : focused // ignore: cast_nullable_to_non_nullable
as String?,fractions: null == fractions ? _self.fractions : fractions // ignore: cast_nullable_to_non_nullable
as IList<double>,
  ));
}

}


/// Adds pattern-matching-related methods to [Split].
extension SplitPatterns on Split {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Split value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Split() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Split value)  $default,){
final _that = this;
switch (_that) {
case _Split():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Split value)?  $default,){
final _that = this;
switch (_that) {
case _Split() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  IList<Tab> panes,  SplitLayout layout,  String? focused,  IList<double> fractions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Split() when $default != null:
return $default(_that.id,_that.panes,_that.layout,_that.focused,_that.fractions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  IList<Tab> panes,  SplitLayout layout,  String? focused,  IList<double> fractions)  $default,) {final _that = this;
switch (_that) {
case _Split():
return $default(_that.id,_that.panes,_that.layout,_that.focused,_that.fractions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  IList<Tab> panes,  SplitLayout layout,  String? focused,  IList<double> fractions)?  $default,) {final _that = this;
switch (_that) {
case _Split() when $default != null:
return $default(_that.id,_that.panes,_that.layout,_that.focused,_that.fractions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Split extends Split {
  const _Split({required this.id, required this.panes, this.layout = SplitLayout.row, this.focused, this.fractions = const IListConst([])}): super._();
  factory _Split.fromJson(Map<String, dynamic> json) => _$SplitFromJson(json);

@override final  String id;
@override final  IList<Tab> panes;
@override@JsonKey() final  SplitLayout layout;
@override final  String? focused;
@override@JsonKey() final  IList<double> fractions;

/// Create a copy of Split
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SplitCopyWith<_Split> get copyWith => __$SplitCopyWithImpl<_Split>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SplitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Split&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.panes, panes)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.focused, focused) || other.focused == focused)&&const DeepCollectionEquality().equals(other.fractions, fractions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(panes),layout,focused,const DeepCollectionEquality().hash(fractions));
}

@override
String toString() {
    return 'Split(id: $id, panes: $panes, layout: $layout, focused: $focused, fractions: $fractions)';
}


}

/// @nodoc
abstract mixin class _$SplitCopyWith<$Res> implements $SplitCopyWith<$Res> {
  factory _$SplitCopyWith(_Split value, $Res Function(_Split) _then) = __$SplitCopyWithImpl;
@override @useResult
$Res call({
 String id, IList<Tab> panes, SplitLayout layout, String? focused, IList<double> fractions
});




}
/// @nodoc
class __$SplitCopyWithImpl<$Res>
    implements _$SplitCopyWith<$Res> {
  __$SplitCopyWithImpl(this._self, this._then);

  final _Split _self;
  final $Res Function(_Split) _then;

/// Create a copy of Split
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? panes = null,Object? layout = null,Object? focused = freezed,Object? fractions = null,}) {
  return _then(_Split(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,panes: null == panes ? _self.panes : panes // ignore: cast_nullable_to_non_nullable
as IList<Tab>,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as SplitLayout,focused: freezed == focused ? _self.focused : focused // ignore: cast_nullable_to_non_nullable
as String?,fractions: null == fractions ? _self.fractions : fractions // ignore: cast_nullable_to_non_nullable
as IList<double>,
  ));
}


}

// dart format on
