// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tab.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Tab {

 String get id; String get url;@SwiftDate() DateTime get createdAt;@SwiftDate() DateTime get activatedAt; String get title; String? get customTitle; String? get emoji; String? get home; double get scrollY; String? get iconUrl;
/// Create a copy of Tab
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TabCopyWith<Tab> get copyWith => _$TabCopyWithImpl<Tab>(this as Tab, _$identity);

  /// Serializes this Tab to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Tab;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tab&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.activatedAt, _this.activatedAt) || other.activatedAt == _this.activatedAt)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.customTitle, _this.customTitle) || other.customTitle == _this.customTitle)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.home, _this.home) || other.home == _this.home)&&(identical(other.scrollY, _this.scrollY) || other.scrollY == _this.scrollY)&&(identical(other.iconUrl, _this.iconUrl) || other.iconUrl == _this.iconUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Tab;
  return Object.hash(runtimeType,_this.id,_this.url,_this.createdAt,_this.activatedAt,_this.title,_this.customTitle,_this.emoji,_this.home,_this.scrollY,_this.iconUrl);
}

@override
String toString() {
  final _this = this as Tab;
  return 'Tab(id: ${_this.id}, url: ${_this.url}, createdAt: ${_this.createdAt}, activatedAt: ${_this.activatedAt}, title: ${_this.title}, customTitle: ${_this.customTitle}, emoji: ${_this.emoji}, home: ${_this.home}, scrollY: ${_this.scrollY}, iconUrl: ${_this.iconUrl})';
}


}

/// @nodoc
abstract mixin class $TabCopyWith<$Res>  {
  factory $TabCopyWith(Tab value, $Res Function(Tab) _then) = _$TabCopyWithImpl;
@useResult
$Res call({
 String id, String url,@SwiftDate() DateTime createdAt,@SwiftDate() DateTime activatedAt, String title, String? customTitle, String? emoji, String? home, double scrollY, String? iconUrl
});




}
/// @nodoc
class _$TabCopyWithImpl<$Res>
    implements $TabCopyWith<$Res> {
  _$TabCopyWithImpl(this._self, this._then);

  final Tab _self;
  final $Res Function(Tab) _then;

/// Create a copy of Tab
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,Object? createdAt = null,Object? activatedAt = null,Object? title = null,Object? customTitle = freezed,Object? emoji = freezed,Object? home = freezed,Object? scrollY = null,Object? iconUrl = freezed,}) {
  return _then(Tab(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,activatedAt: null == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,customTitle: freezed == customTitle ? _self.customTitle : customTitle // ignore: cast_nullable_to_non_nullable
as String?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,home: freezed == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as String?,scrollY: null == scrollY ? _self.scrollY : scrollY // ignore: cast_nullable_to_non_nullable
as double,iconUrl: freezed == iconUrl ? _self.iconUrl : iconUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Tab].
extension TabPatterns on Tab {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tab value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tab() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tab value)  $default,){
final _that = this;
switch (_that) {
case _Tab():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tab value)?  $default,){
final _that = this;
switch (_that) {
case _Tab() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String url, @SwiftDate()  DateTime createdAt, @SwiftDate()  DateTime activatedAt,  String title,  String? customTitle,  String? emoji,  String? home,  double scrollY,  String? iconUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tab() when $default != null:
return $default(_that.id,_that.url,_that.createdAt,_that.activatedAt,_that.title,_that.customTitle,_that.emoji,_that.home,_that.scrollY,_that.iconUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String url, @SwiftDate()  DateTime createdAt, @SwiftDate()  DateTime activatedAt,  String title,  String? customTitle,  String? emoji,  String? home,  double scrollY,  String? iconUrl)  $default,) {final _that = this;
switch (_that) {
case _Tab():
return $default(_that.id,_that.url,_that.createdAt,_that.activatedAt,_that.title,_that.customTitle,_that.emoji,_that.home,_that.scrollY,_that.iconUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String url, @SwiftDate()  DateTime createdAt, @SwiftDate()  DateTime activatedAt,  String title,  String? customTitle,  String? emoji,  String? home,  double scrollY,  String? iconUrl)?  $default,) {final _that = this;
switch (_that) {
case _Tab() when $default != null:
return $default(_that.id,_that.url,_that.createdAt,_that.activatedAt,_that.title,_that.customTitle,_that.emoji,_that.home,_that.scrollY,_that.iconUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Tab extends Tab {
  const _Tab({required this.id, required this.url, @SwiftDate() required this.createdAt, @SwiftDate() required this.activatedAt, this.title = "", this.customTitle, this.emoji, this.home, this.scrollY = 0, this.iconUrl}): super._();
  factory _Tab.fromJson(Map<String, dynamic> json) => _$TabFromJson(json);

@override final  String id;
@override final  String url;
@override@SwiftDate() final  DateTime createdAt;
@override@SwiftDate() final  DateTime activatedAt;
@override@JsonKey() final  String title;
@override final  String? customTitle;
@override final  String? emoji;
@override final  String? home;
@override@JsonKey() final  double scrollY;
@override final  String? iconUrl;

/// Create a copy of Tab
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TabCopyWith<_Tab> get copyWith => __$TabCopyWithImpl<_Tab>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TabToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tab&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.customTitle, customTitle) || other.customTitle == customTitle)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.home, home) || other.home == home)&&(identical(other.scrollY, scrollY) || other.scrollY == scrollY)&&(identical(other.iconUrl, iconUrl) || other.iconUrl == iconUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,url,createdAt,activatedAt,title,customTitle,emoji,home,scrollY,iconUrl);
}

@override
String toString() {
    return 'Tab(id: $id, url: $url, createdAt: $createdAt, activatedAt: $activatedAt, title: $title, customTitle: $customTitle, emoji: $emoji, home: $home, scrollY: $scrollY, iconUrl: $iconUrl)';
}


}

/// @nodoc
abstract mixin class _$TabCopyWith<$Res> implements $TabCopyWith<$Res> {
  factory _$TabCopyWith(_Tab value, $Res Function(_Tab) _then) = __$TabCopyWithImpl;
@override @useResult
$Res call({
 String id, String url,@SwiftDate() DateTime createdAt,@SwiftDate() DateTime activatedAt, String title, String? customTitle, String? emoji, String? home, double scrollY, String? iconUrl
});




}
/// @nodoc
class __$TabCopyWithImpl<$Res>
    implements _$TabCopyWith<$Res> {
  __$TabCopyWithImpl(this._self, this._then);

  final _Tab _self;
  final $Res Function(_Tab) _then;

/// Create a copy of Tab
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? createdAt = null,Object? activatedAt = null,Object? title = null,Object? customTitle = freezed,Object? emoji = freezed,Object? home = freezed,Object? scrollY = null,Object? iconUrl = freezed,}) {
  return _then(_Tab(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,activatedAt: null == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,customTitle: freezed == customTitle ? _self.customTitle : customTitle // ignore: cast_nullable_to_non_nullable
as String?,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,home: freezed == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as String?,scrollY: null == scrollY ? _self.scrollY : scrollY // ignore: cast_nullable_to_non_nullable
as double,iconUrl: freezed == iconUrl ? _self.iconUrl : iconUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
