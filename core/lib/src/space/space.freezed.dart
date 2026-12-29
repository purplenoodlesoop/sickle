// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'space.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Space {

 String get id; String get name; String get icon; ArchiveInterval get archiveAfter; IList<Item> get pinned;@TodayItems() IList<Item> get today; String? get selected; double? get sidebarWidth; bool get archived; PeekScope get peek; SpaceTheme? get theme;@JsonKey(name: "private") bool get isPrivate;
/// Create a copy of Space
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceCopyWith<Space> get copyWith => _$SpaceCopyWithImpl<Space>(this as Space, _$identity);

  /// Serializes this Space to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Space;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Space&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.archiveAfter, _this.archiveAfter) || other.archiveAfter == _this.archiveAfter)&&const DeepCollectionEquality().equals(other.pinned, _this.pinned)&&const DeepCollectionEquality().equals(other.today, _this.today)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.sidebarWidth, _this.sidebarWidth) || other.sidebarWidth == _this.sidebarWidth)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.peek, _this.peek) || other.peek == _this.peek)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.isPrivate, _this.isPrivate) || other.isPrivate == _this.isPrivate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Space;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.archiveAfter,const DeepCollectionEquality().hash(_this.pinned),const DeepCollectionEquality().hash(_this.today),_this.selected,_this.sidebarWidth,_this.archived,_this.peek,_this.theme,_this.isPrivate);
}

@override
String toString() {
  final _this = this as Space;
  return 'Space(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, archiveAfter: ${_this.archiveAfter}, pinned: ${_this.pinned}, today: ${_this.today}, selected: ${_this.selected}, sidebarWidth: ${_this.sidebarWidth}, archived: ${_this.archived}, peek: ${_this.peek}, theme: ${_this.theme}, isPrivate: ${_this.isPrivate})';
}


}

/// @nodoc
abstract mixin class $SpaceCopyWith<$Res>  {
  factory $SpaceCopyWith(Space value, $Res Function(Space) _then) = _$SpaceCopyWithImpl;
@useResult
$Res call({
 String id, String name, String icon, ArchiveInterval archiveAfter, IList<Item> pinned,@TodayItems() IList<Item> today, String? selected, double? sidebarWidth, bool archived, PeekScope peek, SpaceTheme? theme,@JsonKey(name: "private") bool isPrivate
});


$SpaceThemeCopyWith<$Res>? get theme;

}
/// @nodoc
class _$SpaceCopyWithImpl<$Res>
    implements $SpaceCopyWith<$Res> {
  _$SpaceCopyWithImpl(this._self, this._then);

  final Space _self;
  final $Res Function(Space) _then;

/// Create a copy of Space
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? archiveAfter = null,Object? pinned = null,Object? today = null,Object? selected = freezed,Object? sidebarWidth = freezed,Object? archived = null,Object? peek = null,Object? theme = freezed,Object? isPrivate = null,}) {
  return _then(Space(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,archiveAfter: null == archiveAfter ? _self.archiveAfter : archiveAfter // ignore: cast_nullable_to_non_nullable
as ArchiveInterval,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as IList<Item>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as IList<Item>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as String?,sidebarWidth: freezed == sidebarWidth ? _self.sidebarWidth : sidebarWidth // ignore: cast_nullable_to_non_nullable
as double?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,peek: null == peek ? _self.peek : peek // ignore: cast_nullable_to_non_nullable
as PeekScope,theme: freezed == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as SpaceTheme?,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Space
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceThemeCopyWith<$Res>? get theme {
    if (_self.theme == null) {
    return null;
  }

  return $SpaceThemeCopyWith<$Res>(_self.theme!, (value) {
    return _then(_self.copyWith(theme: value));
  });
}
}


/// Adds pattern-matching-related methods to [Space].
extension SpacePatterns on Space {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Space value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Space() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Space value)  $default,){
final _that = this;
switch (_that) {
case _Space():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Space value)?  $default,){
final _that = this;
switch (_that) {
case _Space() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  ArchiveInterval archiveAfter,  IList<Item> pinned, @TodayItems()  IList<Item> today,  String? selected,  double? sidebarWidth,  bool archived,  PeekScope peek,  SpaceTheme? theme, @JsonKey(name: "private")  bool isPrivate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Space() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.archiveAfter,_that.pinned,_that.today,_that.selected,_that.sidebarWidth,_that.archived,_that.peek,_that.theme,_that.isPrivate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  ArchiveInterval archiveAfter,  IList<Item> pinned, @TodayItems()  IList<Item> today,  String? selected,  double? sidebarWidth,  bool archived,  PeekScope peek,  SpaceTheme? theme, @JsonKey(name: "private")  bool isPrivate)  $default,) {final _that = this;
switch (_that) {
case _Space():
return $default(_that.id,_that.name,_that.icon,_that.archiveAfter,_that.pinned,_that.today,_that.selected,_that.sidebarWidth,_that.archived,_that.peek,_that.theme,_that.isPrivate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String icon,  ArchiveInterval archiveAfter,  IList<Item> pinned, @TodayItems()  IList<Item> today,  String? selected,  double? sidebarWidth,  bool archived,  PeekScope peek,  SpaceTheme? theme, @JsonKey(name: "private")  bool isPrivate)?  $default,) {final _that = this;
switch (_that) {
case _Space() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.archiveAfter,_that.pinned,_that.today,_that.selected,_that.sidebarWidth,_that.archived,_that.peek,_that.theme,_that.isPrivate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Space extends Space {
  const _Space({required this.id, required this.name, this.icon = "circle", this.archiveAfter = ArchiveInterval.day, this.pinned = const IListConst([]), @TodayItems() this.today = const IListConst([]), this.selected, this.sidebarWidth, this.archived = false, this.peek = PeekScope.pinned, this.theme, @JsonKey(name: "private") this.isPrivate = false}): super._();
  factory _Space.fromJson(Map<String, dynamic> json) => _$SpaceFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String icon;
@override@JsonKey() final  ArchiveInterval archiveAfter;
@override@JsonKey() final  IList<Item> pinned;
@override@JsonKey()@TodayItems() final  IList<Item> today;
@override final  String? selected;
@override final  double? sidebarWidth;
@override@JsonKey() final  bool archived;
@override@JsonKey() final  PeekScope peek;
@override final  SpaceTheme? theme;
@override@JsonKey(name: "private") final  bool isPrivate;

/// Create a copy of Space
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceCopyWith<_Space> get copyWith => __$SpaceCopyWithImpl<_Space>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Space&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.archiveAfter, archiveAfter) || other.archiveAfter == archiveAfter)&&const DeepCollectionEquality().equals(other.pinned, pinned)&&const DeepCollectionEquality().equals(other.today, today)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.sidebarWidth, sidebarWidth) || other.sidebarWidth == sidebarWidth)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.peek, peek) || other.peek == peek)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,archiveAfter,const DeepCollectionEquality().hash(pinned),const DeepCollectionEquality().hash(today),selected,sidebarWidth,archived,peek,theme,isPrivate);
}

@override
String toString() {
    return 'Space(id: $id, name: $name, icon: $icon, archiveAfter: $archiveAfter, pinned: $pinned, today: $today, selected: $selected, sidebarWidth: $sidebarWidth, archived: $archived, peek: $peek, theme: $theme, isPrivate: $isPrivate)';
}


}

/// @nodoc
abstract mixin class _$SpaceCopyWith<$Res> implements $SpaceCopyWith<$Res> {
  factory _$SpaceCopyWith(_Space value, $Res Function(_Space) _then) = __$SpaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String icon, ArchiveInterval archiveAfter, IList<Item> pinned,@TodayItems() IList<Item> today, String? selected, double? sidebarWidth, bool archived, PeekScope peek, SpaceTheme? theme,@JsonKey(name: "private") bool isPrivate
});


@override $SpaceThemeCopyWith<$Res>? get theme;

}
/// @nodoc
class __$SpaceCopyWithImpl<$Res>
    implements _$SpaceCopyWith<$Res> {
  __$SpaceCopyWithImpl(this._self, this._then);

  final _Space _self;
  final $Res Function(_Space) _then;

/// Create a copy of Space
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? archiveAfter = null,Object? pinned = null,Object? today = null,Object? selected = freezed,Object? sidebarWidth = freezed,Object? archived = null,Object? peek = null,Object? theme = freezed,Object? isPrivate = null,}) {
  return _then(_Space(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,archiveAfter: null == archiveAfter ? _self.archiveAfter : archiveAfter // ignore: cast_nullable_to_non_nullable
as ArchiveInterval,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as IList<Item>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as IList<Item>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as String?,sidebarWidth: freezed == sidebarWidth ? _self.sidebarWidth : sidebarWidth // ignore: cast_nullable_to_non_nullable
as double?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,peek: null == peek ? _self.peek : peek // ignore: cast_nullable_to_non_nullable
as PeekScope,theme: freezed == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as SpaceTheme?,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Space
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceThemeCopyWith<$Res>? get theme {
    if (_self.theme == null) {
    return null;
  }

  return $SpaceThemeCopyWith<$Res>(_self.theme!, (value) {
    return _then(_self.copyWith(theme: value));
  });
}
}

// dart format on
