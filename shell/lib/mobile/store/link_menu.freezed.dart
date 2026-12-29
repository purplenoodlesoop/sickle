// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_menu.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PressedLink {

 String? get link; String? get image; String? get title;
/// Create a copy of PressedLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PressedLinkCopyWith<PressedLink> get copyWith => _$PressedLinkCopyWithImpl<PressedLink>(this as PressedLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PressedLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PressedLink&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.title, _this.title) || other.title == _this.title));
}


@override
int get hashCode {
  final _this = this as PressedLink;
  return Object.hash(runtimeType,_this.link,_this.image,_this.title);
}

@override
String toString() {
  final _this = this as PressedLink;
  return 'PressedLink(link: ${_this.link}, image: ${_this.image}, title: ${_this.title})';
}


}

/// @nodoc
abstract mixin class $PressedLinkCopyWith<$Res>  {
  factory $PressedLinkCopyWith(PressedLink value, $Res Function(PressedLink) _then) = _$PressedLinkCopyWithImpl;
@useResult
$Res call({
 String? link, String? image, String? title
});




}
/// @nodoc
class _$PressedLinkCopyWithImpl<$Res>
    implements $PressedLinkCopyWith<$Res> {
  _$PressedLinkCopyWithImpl(this._self, this._then);

  final PressedLink _self;
  final $Res Function(PressedLink) _then;

/// Create a copy of PressedLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? link = freezed,Object? image = freezed,Object? title = freezed,}) {
  return _then(PressedLink(
link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PressedLink].
extension PressedLinkPatterns on PressedLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PressedLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PressedLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PressedLink value)  $default,){
final _that = this;
switch (_that) {
case _PressedLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PressedLink value)?  $default,){
final _that = this;
switch (_that) {
case _PressedLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? link,  String? image,  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PressedLink() when $default != null:
return $default(_that.link,_that.image,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? link,  String? image,  String? title)  $default,) {final _that = this;
switch (_that) {
case _PressedLink():
return $default(_that.link,_that.image,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? link,  String? image,  String? title)?  $default,) {final _that = this;
switch (_that) {
case _PressedLink() when $default != null:
return $default(_that.link,_that.image,_that.title);case _:
  return null;

}
}

}

/// @nodoc


class _PressedLink implements PressedLink {
  const _PressedLink({this.link, this.image, this.title});
  

@override final  String? link;
@override final  String? image;
@override final  String? title;

/// Create a copy of PressedLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PressedLinkCopyWith<_PressedLink> get copyWith => __$PressedLinkCopyWithImpl<_PressedLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PressedLink&&(identical(other.link, link) || other.link == link)&&(identical(other.image, image) || other.image == image)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,link,image,title);
}

@override
String toString() {
    return 'PressedLink(link: $link, image: $image, title: $title)';
}


}

/// @nodoc
abstract mixin class _$PressedLinkCopyWith<$Res> implements $PressedLinkCopyWith<$Res> {
  factory _$PressedLinkCopyWith(_PressedLink value, $Res Function(_PressedLink) _then) = __$PressedLinkCopyWithImpl;
@override @useResult
$Res call({
 String? link, String? image, String? title
});




}
/// @nodoc
class __$PressedLinkCopyWithImpl<$Res>
    implements _$PressedLinkCopyWith<$Res> {
  __$PressedLinkCopyWithImpl(this._self, this._then);

  final _PressedLink _self;
  final $Res Function(_PressedLink) _then;

/// Create a copy of PressedLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? link = freezed,Object? image = freezed,Object? title = freezed,}) {
  return _then(_PressedLink(
link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
