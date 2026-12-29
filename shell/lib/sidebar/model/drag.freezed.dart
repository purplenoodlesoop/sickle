// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'drag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Dragged {

 String get id;
/// Create a copy of Dragged
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraggedCopyWith<Dragged> get copyWith => _$DraggedCopyWithImpl<Dragged>(this as Dragged, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Dragged;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Dragged&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as Dragged;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as Dragged;
  return 'Dragged(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $DraggedCopyWith<$Res>  {
  factory $DraggedCopyWith(Dragged value, $Res Function(Dragged) _then) = _$DraggedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$DraggedCopyWithImpl<$Res>
    implements $DraggedCopyWith<$Res> {
  _$DraggedCopyWithImpl(this._self, this._then);

  final Dragged _self;
  final $Res Function(Dragged) _then;

/// Create a copy of Dragged
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Dragged].
extension DraggedPatterns on Dragged {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DraggedTab value)?  tab,TResult Function( DraggedFolder value)?  folder,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DraggedTab() when tab != null:
return tab(_that);case DraggedFolder() when folder != null:
return folder(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DraggedTab value)  tab,required TResult Function( DraggedFolder value)  folder,}){
final _that = this;
switch (_that) {
case DraggedTab():
return tab(_that);case DraggedFolder():
return folder(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DraggedTab value)?  tab,TResult? Function( DraggedFolder value)?  folder,}){
final _that = this;
switch (_that) {
case DraggedTab() when tab != null:
return tab(_that);case DraggedFolder() when folder != null:
return folder(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id)?  tab,TResult Function( String id)?  folder,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DraggedTab() when tab != null:
return tab(_that.id);case DraggedFolder() when folder != null:
return folder(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id)  tab,required TResult Function( String id)  folder,}) {final _that = this;
switch (_that) {
case DraggedTab():
return tab(_that.id);case DraggedFolder():
return folder(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id)?  tab,TResult? Function( String id)?  folder,}) {final _that = this;
switch (_that) {
case DraggedTab() when tab != null:
return tab(_that.id);case DraggedFolder() when folder != null:
return folder(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class DraggedTab implements Dragged {
  const DraggedTab(this.id);
  

@override final  String id;

/// Create a copy of Dragged
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraggedTabCopyWith<DraggedTab> get copyWith => _$DraggedTabCopyWithImpl<DraggedTab>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DraggedTab&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'Dragged.tab(id: $id)';
}


}

/// @nodoc
abstract mixin class $DraggedTabCopyWith<$Res> implements $DraggedCopyWith<$Res> {
  factory $DraggedTabCopyWith(DraggedTab value, $Res Function(DraggedTab) _then) = _$DraggedTabCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$DraggedTabCopyWithImpl<$Res>
    implements $DraggedTabCopyWith<$Res> {
  _$DraggedTabCopyWithImpl(this._self, this._then);

  final DraggedTab _self;
  final $Res Function(DraggedTab) _then;

/// Create a copy of Dragged
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(DraggedTab(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DraggedFolder implements Dragged {
  const DraggedFolder(this.id);
  

@override final  String id;

/// Create a copy of Dragged
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraggedFolderCopyWith<DraggedFolder> get copyWith => _$DraggedFolderCopyWithImpl<DraggedFolder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DraggedFolder&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'Dragged.folder(id: $id)';
}


}

/// @nodoc
abstract mixin class $DraggedFolderCopyWith<$Res> implements $DraggedCopyWith<$Res> {
  factory $DraggedFolderCopyWith(DraggedFolder value, $Res Function(DraggedFolder) _then) = _$DraggedFolderCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$DraggedFolderCopyWithImpl<$Res>
    implements $DraggedFolderCopyWith<$Res> {
  _$DraggedFolderCopyWithImpl(this._self, this._then);

  final DraggedFolder _self;
  final $Res Function(DraggedFolder) _then;

/// Create a copy of Dragged
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(DraggedFolder(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$DropSpot {

 TierKind get tier; int get index; String? get folderId;
/// Create a copy of DropSpot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DropSpotCopyWith<DropSpot> get copyWith => _$DropSpotCopyWithImpl<DropSpot>(this as DropSpot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DropSpot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DropSpot&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId));
}


@override
int get hashCode {
  final _this = this as DropSpot;
  return Object.hash(runtimeType,_this.tier,_this.index,_this.folderId);
}

@override
String toString() {
  final _this = this as DropSpot;
  return 'DropSpot(tier: ${_this.tier}, index: ${_this.index}, folderId: ${_this.folderId})';
}


}

/// @nodoc
abstract mixin class $DropSpotCopyWith<$Res>  {
  factory $DropSpotCopyWith(DropSpot value, $Res Function(DropSpot) _then) = _$DropSpotCopyWithImpl;
@useResult
$Res call({
 TierKind tier, int index, String? folderId
});




}
/// @nodoc
class _$DropSpotCopyWithImpl<$Res>
    implements $DropSpotCopyWith<$Res> {
  _$DropSpotCopyWithImpl(this._self, this._then);

  final DropSpot _self;
  final $Res Function(DropSpot) _then;

/// Create a copy of DropSpot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tier = null,Object? index = null,Object? folderId = freezed,}) {
  return _then(DropSpot(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TierKind,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DropSpot].
extension DropSpotPatterns on DropSpot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DropSpot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DropSpot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DropSpot value)  $default,){
final _that = this;
switch (_that) {
case _DropSpot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DropSpot value)?  $default,){
final _that = this;
switch (_that) {
case _DropSpot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TierKind tier,  int index,  String? folderId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DropSpot() when $default != null:
return $default(_that.tier,_that.index,_that.folderId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TierKind tier,  int index,  String? folderId)  $default,) {final _that = this;
switch (_that) {
case _DropSpot():
return $default(_that.tier,_that.index,_that.folderId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TierKind tier,  int index,  String? folderId)?  $default,) {final _that = this;
switch (_that) {
case _DropSpot() when $default != null:
return $default(_that.tier,_that.index,_that.folderId);case _:
  return null;

}
}

}

/// @nodoc


class _DropSpot extends DropSpot {
  const _DropSpot({required this.tier, required this.index, this.folderId}): super._();
  

@override final  TierKind tier;
@override final  int index;
@override final  String? folderId;

/// Create a copy of DropSpot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DropSpotCopyWith<_DropSpot> get copyWith => __$DropSpotCopyWithImpl<_DropSpot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DropSpot&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.index, index) || other.index == index)&&(identical(other.folderId, folderId) || other.folderId == folderId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tier,index,folderId);
}

@override
String toString() {
    return 'DropSpot(tier: $tier, index: $index, folderId: $folderId)';
}


}

/// @nodoc
abstract mixin class _$DropSpotCopyWith<$Res> implements $DropSpotCopyWith<$Res> {
  factory _$DropSpotCopyWith(_DropSpot value, $Res Function(_DropSpot) _then) = __$DropSpotCopyWithImpl;
@override @useResult
$Res call({
 TierKind tier, int index, String? folderId
});




}
/// @nodoc
class __$DropSpotCopyWithImpl<$Res>
    implements _$DropSpotCopyWith<$Res> {
  __$DropSpotCopyWithImpl(this._self, this._then);

  final _DropSpot _self;
  final $Res Function(_DropSpot) _then;

/// Create a copy of DropSpot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tier = null,Object? index = null,Object? folderId = freezed,}) {
  return _then(_DropSpot(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TierKind,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
