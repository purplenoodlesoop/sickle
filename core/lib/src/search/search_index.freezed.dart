// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_index.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchHit {

 String get id; HitKind get kind; String get title; String? get subtitle;
/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchHitCopyWith<SearchHit> get copyWith => _$SearchHitCopyWithImpl<SearchHit>(this as SearchHit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchHit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchHit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle));
}


@override
int get hashCode {
  final _this = this as SearchHit;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.title,_this.subtitle);
}

@override
String toString() {
  final _this = this as SearchHit;
  return 'SearchHit(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, subtitle: ${_this.subtitle})';
}


}

/// @nodoc
abstract mixin class $SearchHitCopyWith<$Res>  {
  factory $SearchHitCopyWith(SearchHit value, $Res Function(SearchHit) _then) = _$SearchHitCopyWithImpl;
@useResult
$Res call({
 String id, HitKind kind, String title, String? subtitle
});




}
/// @nodoc
class _$SearchHitCopyWithImpl<$Res>
    implements $SearchHitCopyWith<$Res> {
  _$SearchHitCopyWithImpl(this._self, this._then);

  final SearchHit _self;
  final $Res Function(SearchHit) _then;

/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? subtitle = freezed,}) {
  return _then(SearchHit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as HitKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchHit].
extension SearchHitPatterns on SearchHit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchHit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchHit value)  $default,){
final _that = this;
switch (_that) {
case _SearchHit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchHit value)?  $default,){
final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  HitKind kind,  String title,  String? subtitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.subtitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  HitKind kind,  String title,  String? subtitle)  $default,) {final _that = this;
switch (_that) {
case _SearchHit():
return $default(_that.id,_that.kind,_that.title,_that.subtitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  HitKind kind,  String title,  String? subtitle)?  $default,) {final _that = this;
switch (_that) {
case _SearchHit() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.subtitle);case _:
  return null;

}
}

}

/// @nodoc


class _SearchHit implements SearchHit {
  const _SearchHit({required this.id, required this.kind, required this.title, this.subtitle});
  

@override final  String id;
@override final  HitKind kind;
@override final  String title;
@override final  String? subtitle;

/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchHitCopyWith<_SearchHit> get copyWith => __$SearchHitCopyWithImpl<_SearchHit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchHit&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,title,subtitle);
}

@override
String toString() {
    return 'SearchHit(id: $id, kind: $kind, title: $title, subtitle: $subtitle)';
}


}

/// @nodoc
abstract mixin class _$SearchHitCopyWith<$Res> implements $SearchHitCopyWith<$Res> {
  factory _$SearchHitCopyWith(_SearchHit value, $Res Function(_SearchHit) _then) = __$SearchHitCopyWithImpl;
@override @useResult
$Res call({
 String id, HitKind kind, String title, String? subtitle
});




}
/// @nodoc
class __$SearchHitCopyWithImpl<$Res>
    implements _$SearchHitCopyWith<$Res> {
  __$SearchHitCopyWithImpl(this._self, this._then);

  final _SearchHit _self;
  final $Res Function(_SearchHit) _then;

/// Create a copy of SearchHit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? subtitle = freezed,}) {
  return _then(_SearchHit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as HitKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$IndexedPage {

 String get id; String get title; String get url; String? get host;
/// Create a copy of IndexedPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndexedPageCopyWith<IndexedPage> get copyWith => _$IndexedPageCopyWithImpl<IndexedPage>(this as IndexedPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IndexedPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndexedPage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.host, _this.host) || other.host == _this.host));
}


@override
int get hashCode {
  final _this = this as IndexedPage;
  return Object.hash(runtimeType,_this.id,_this.title,_this.url,_this.host);
}

@override
String toString() {
  final _this = this as IndexedPage;
  return 'IndexedPage(id: ${_this.id}, title: ${_this.title}, url: ${_this.url}, host: ${_this.host})';
}


}

/// @nodoc
abstract mixin class $IndexedPageCopyWith<$Res>  {
  factory $IndexedPageCopyWith(IndexedPage value, $Res Function(IndexedPage) _then) = _$IndexedPageCopyWithImpl;
@useResult
$Res call({
 String id, String title, String url, String? host
});




}
/// @nodoc
class _$IndexedPageCopyWithImpl<$Res>
    implements $IndexedPageCopyWith<$Res> {
  _$IndexedPageCopyWithImpl(this._self, this._then);

  final IndexedPage _self;
  final $Res Function(IndexedPage) _then;

/// Create a copy of IndexedPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? url = null,Object? host = freezed,}) {
  return _then(IndexedPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,host: freezed == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [IndexedPage].
extension IndexedPagePatterns on IndexedPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndexedPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndexedPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndexedPage value)  $default,){
final _that = this;
switch (_that) {
case _IndexedPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndexedPage value)?  $default,){
final _that = this;
switch (_that) {
case _IndexedPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String url,  String? host)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndexedPage() when $default != null:
return $default(_that.id,_that.title,_that.url,_that.host);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String url,  String? host)  $default,) {final _that = this;
switch (_that) {
case _IndexedPage():
return $default(_that.id,_that.title,_that.url,_that.host);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String url,  String? host)?  $default,) {final _that = this;
switch (_that) {
case _IndexedPage() when $default != null:
return $default(_that.id,_that.title,_that.url,_that.host);case _:
  return null;

}
}

}

/// @nodoc


class _IndexedPage implements IndexedPage {
  const _IndexedPage({required this.id, required this.title, required this.url, this.host});
  

@override final  String id;
@override final  String title;
@override final  String url;
@override final  String? host;

/// Create a copy of IndexedPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndexedPageCopyWith<_IndexedPage> get copyWith => __$IndexedPageCopyWithImpl<_IndexedPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndexedPage&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.host, host) || other.host == host));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,url,host);
}

@override
String toString() {
    return 'IndexedPage(id: $id, title: $title, url: $url, host: $host)';
}


}

/// @nodoc
abstract mixin class _$IndexedPageCopyWith<$Res> implements $IndexedPageCopyWith<$Res> {
  factory _$IndexedPageCopyWith(_IndexedPage value, $Res Function(_IndexedPage) _then) = __$IndexedPageCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String url, String? host
});




}
/// @nodoc
class __$IndexedPageCopyWithImpl<$Res>
    implements _$IndexedPageCopyWith<$Res> {
  __$IndexedPageCopyWithImpl(this._self, this._then);

  final _IndexedPage _self;
  final $Res Function(_IndexedPage) _then;

/// Create a copy of IndexedPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? url = null,Object? host = freezed,}) {
  return _then(_IndexedPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,host: freezed == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$IndexedSpace {

 String get id; String get name;
/// Create a copy of IndexedSpace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndexedSpaceCopyWith<IndexedSpace> get copyWith => _$IndexedSpaceCopyWithImpl<IndexedSpace>(this as IndexedSpace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IndexedSpace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndexedSpace&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as IndexedSpace;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as IndexedSpace;
  return 'IndexedSpace(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $IndexedSpaceCopyWith<$Res>  {
  factory $IndexedSpaceCopyWith(IndexedSpace value, $Res Function(IndexedSpace) _then) = _$IndexedSpaceCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$IndexedSpaceCopyWithImpl<$Res>
    implements $IndexedSpaceCopyWith<$Res> {
  _$IndexedSpaceCopyWithImpl(this._self, this._then);

  final IndexedSpace _self;
  final $Res Function(IndexedSpace) _then;

/// Create a copy of IndexedSpace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(IndexedSpace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [IndexedSpace].
extension IndexedSpacePatterns on IndexedSpace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndexedSpace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndexedSpace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndexedSpace value)  $default,){
final _that = this;
switch (_that) {
case _IndexedSpace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndexedSpace value)?  $default,){
final _that = this;
switch (_that) {
case _IndexedSpace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndexedSpace() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _IndexedSpace():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _IndexedSpace() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _IndexedSpace implements IndexedSpace {
  const _IndexedSpace({required this.id, required this.name});
  

@override final  String id;
@override final  String name;

/// Create a copy of IndexedSpace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndexedSpaceCopyWith<_IndexedSpace> get copyWith => __$IndexedSpaceCopyWithImpl<_IndexedSpace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndexedSpace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'IndexedSpace(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$IndexedSpaceCopyWith<$Res> implements $IndexedSpaceCopyWith<$Res> {
  factory _$IndexedSpaceCopyWith(_IndexedSpace value, $Res Function(_IndexedSpace) _then) = __$IndexedSpaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$IndexedSpaceCopyWithImpl<$Res>
    implements _$IndexedSpaceCopyWith<$Res> {
  __$IndexedSpaceCopyWithImpl(this._self, this._then);

  final _IndexedSpace _self;
  final $Res Function(_IndexedSpace) _then;

/// Create a copy of IndexedSpace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_IndexedSpace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$IndexedVisit {

 String get url; String get title;
/// Create a copy of IndexedVisit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndexedVisitCopyWith<IndexedVisit> get copyWith => _$IndexedVisitCopyWithImpl<IndexedVisit>(this as IndexedVisit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IndexedVisit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndexedVisit&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.title, _this.title) || other.title == _this.title));
}


@override
int get hashCode {
  final _this = this as IndexedVisit;
  return Object.hash(runtimeType,_this.url,_this.title);
}

@override
String toString() {
  final _this = this as IndexedVisit;
  return 'IndexedVisit(url: ${_this.url}, title: ${_this.title})';
}


}

/// @nodoc
abstract mixin class $IndexedVisitCopyWith<$Res>  {
  factory $IndexedVisitCopyWith(IndexedVisit value, $Res Function(IndexedVisit) _then) = _$IndexedVisitCopyWithImpl;
@useResult
$Res call({
 String url, String title
});




}
/// @nodoc
class _$IndexedVisitCopyWithImpl<$Res>
    implements $IndexedVisitCopyWith<$Res> {
  _$IndexedVisitCopyWithImpl(this._self, this._then);

  final IndexedVisit _self;
  final $Res Function(IndexedVisit) _then;

/// Create a copy of IndexedVisit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? title = null,}) {
  return _then(IndexedVisit(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [IndexedVisit].
extension IndexedVisitPatterns on IndexedVisit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndexedVisit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndexedVisit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndexedVisit value)  $default,){
final _that = this;
switch (_that) {
case _IndexedVisit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndexedVisit value)?  $default,){
final _that = this;
switch (_that) {
case _IndexedVisit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndexedVisit() when $default != null:
return $default(_that.url,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String title)  $default,) {final _that = this;
switch (_that) {
case _IndexedVisit():
return $default(_that.url,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String title)?  $default,) {final _that = this;
switch (_that) {
case _IndexedVisit() when $default != null:
return $default(_that.url,_that.title);case _:
  return null;

}
}

}

/// @nodoc


class _IndexedVisit implements IndexedVisit {
  const _IndexedVisit({required this.url, required this.title});
  

@override final  String url;
@override final  String title;

/// Create a copy of IndexedVisit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndexedVisitCopyWith<_IndexedVisit> get copyWith => __$IndexedVisitCopyWithImpl<_IndexedVisit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndexedVisit&&(identical(other.url, url) || other.url == url)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,title);
}

@override
String toString() {
    return 'IndexedVisit(url: $url, title: $title)';
}


}

/// @nodoc
abstract mixin class _$IndexedVisitCopyWith<$Res> implements $IndexedVisitCopyWith<$Res> {
  factory _$IndexedVisitCopyWith(_IndexedVisit value, $Res Function(_IndexedVisit) _then) = __$IndexedVisitCopyWithImpl;
@override @useResult
$Res call({
 String url, String title
});




}
/// @nodoc
class __$IndexedVisitCopyWithImpl<$Res>
    implements _$IndexedVisitCopyWith<$Res> {
  __$IndexedVisitCopyWithImpl(this._self, this._then);

  final _IndexedVisit _self;
  final $Res Function(_IndexedVisit) _then;

/// Create a copy of IndexedVisit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? title = null,}) {
  return _then(_IndexedVisit(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SearchIndex {

 bool get isPrivate; IList<IndexedPage> get tabs; IList<IndexedSpace> get spaces; IList<IndexedPage> get archive; IList<IndexedVisit> get history;
/// Create a copy of SearchIndex
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchIndexCopyWith<SearchIndex> get copyWith => _$SearchIndexCopyWithImpl<SearchIndex>(this as SearchIndex, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchIndex;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchIndex&&(identical(other.isPrivate, _this.isPrivate) || other.isPrivate == _this.isPrivate)&&const DeepCollectionEquality().equals(other.tabs, _this.tabs)&&const DeepCollectionEquality().equals(other.spaces, _this.spaces)&&const DeepCollectionEquality().equals(other.archive, _this.archive)&&const DeepCollectionEquality().equals(other.history, _this.history));
}


@override
int get hashCode {
  final _this = this as SearchIndex;
  return Object.hash(runtimeType,_this.isPrivate,const DeepCollectionEquality().hash(_this.tabs),const DeepCollectionEquality().hash(_this.spaces),const DeepCollectionEquality().hash(_this.archive),const DeepCollectionEquality().hash(_this.history));
}

@override
String toString() {
  final _this = this as SearchIndex;
  return 'SearchIndex(isPrivate: ${_this.isPrivate}, tabs: ${_this.tabs}, spaces: ${_this.spaces}, archive: ${_this.archive}, history: ${_this.history})';
}


}

/// @nodoc
abstract mixin class $SearchIndexCopyWith<$Res>  {
  factory $SearchIndexCopyWith(SearchIndex value, $Res Function(SearchIndex) _then) = _$SearchIndexCopyWithImpl;
@useResult
$Res call({
 bool isPrivate, IList<IndexedPage> tabs, IList<IndexedSpace> spaces, IList<IndexedPage> archive, IList<IndexedVisit> history
});




}
/// @nodoc
class _$SearchIndexCopyWithImpl<$Res>
    implements $SearchIndexCopyWith<$Res> {
  _$SearchIndexCopyWithImpl(this._self, this._then);

  final SearchIndex _self;
  final $Res Function(SearchIndex) _then;

/// Create a copy of SearchIndex
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isPrivate = null,Object? tabs = null,Object? spaces = null,Object? archive = null,Object? history = null,}) {
  return _then(SearchIndex(
isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as IList<IndexedPage>,spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as IList<IndexedSpace>,archive: null == archive ? _self.archive : archive // ignore: cast_nullable_to_non_nullable
as IList<IndexedPage>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as IList<IndexedVisit>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchIndex].
extension SearchIndexPatterns on SearchIndex {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchIndex value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchIndex() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchIndex value)  $default,){
final _that = this;
switch (_that) {
case _SearchIndex():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchIndex value)?  $default,){
final _that = this;
switch (_that) {
case _SearchIndex() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isPrivate,  IList<IndexedPage> tabs,  IList<IndexedSpace> spaces,  IList<IndexedPage> archive,  IList<IndexedVisit> history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchIndex() when $default != null:
return $default(_that.isPrivate,_that.tabs,_that.spaces,_that.archive,_that.history);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isPrivate,  IList<IndexedPage> tabs,  IList<IndexedSpace> spaces,  IList<IndexedPage> archive,  IList<IndexedVisit> history)  $default,) {final _that = this;
switch (_that) {
case _SearchIndex():
return $default(_that.isPrivate,_that.tabs,_that.spaces,_that.archive,_that.history);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isPrivate,  IList<IndexedPage> tabs,  IList<IndexedSpace> spaces,  IList<IndexedPage> archive,  IList<IndexedVisit> history)?  $default,) {final _that = this;
switch (_that) {
case _SearchIndex() when $default != null:
return $default(_that.isPrivate,_that.tabs,_that.spaces,_that.archive,_that.history);case _:
  return null;

}
}

}

/// @nodoc


class _SearchIndex implements SearchIndex {
  const _SearchIndex({this.isPrivate = false, this.tabs = const IListConst([]), this.spaces = const IListConst([]), this.archive = const IListConst([]), this.history = const IListConst([])});
  

@override@JsonKey() final  bool isPrivate;
@override@JsonKey() final  IList<IndexedPage> tabs;
@override@JsonKey() final  IList<IndexedSpace> spaces;
@override@JsonKey() final  IList<IndexedPage> archive;
@override@JsonKey() final  IList<IndexedVisit> history;

/// Create a copy of SearchIndex
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchIndexCopyWith<_SearchIndex> get copyWith => __$SearchIndexCopyWithImpl<_SearchIndex>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchIndex&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&const DeepCollectionEquality().equals(other.tabs, tabs)&&const DeepCollectionEquality().equals(other.spaces, spaces)&&const DeepCollectionEquality().equals(other.archive, archive)&&const DeepCollectionEquality().equals(other.history, history));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isPrivate,const DeepCollectionEquality().hash(tabs),const DeepCollectionEquality().hash(spaces),const DeepCollectionEquality().hash(archive),const DeepCollectionEquality().hash(history));
}

@override
String toString() {
    return 'SearchIndex(isPrivate: $isPrivate, tabs: $tabs, spaces: $spaces, archive: $archive, history: $history)';
}


}

/// @nodoc
abstract mixin class _$SearchIndexCopyWith<$Res> implements $SearchIndexCopyWith<$Res> {
  factory _$SearchIndexCopyWith(_SearchIndex value, $Res Function(_SearchIndex) _then) = __$SearchIndexCopyWithImpl;
@override @useResult
$Res call({
 bool isPrivate, IList<IndexedPage> tabs, IList<IndexedSpace> spaces, IList<IndexedPage> archive, IList<IndexedVisit> history
});




}
/// @nodoc
class __$SearchIndexCopyWithImpl<$Res>
    implements _$SearchIndexCopyWith<$Res> {
  __$SearchIndexCopyWithImpl(this._self, this._then);

  final _SearchIndex _self;
  final $Res Function(_SearchIndex) _then;

/// Create a copy of SearchIndex
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isPrivate = null,Object? tabs = null,Object? spaces = null,Object? archive = null,Object? history = null,}) {
  return _then(_SearchIndex(
isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as IList<IndexedPage>,spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as IList<IndexedSpace>,archive: null == archive ? _self.archive : archive // ignore: cast_nullable_to_non_nullable
as IList<IndexedPage>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as IList<IndexedVisit>,
  ));
}


}

// dart format on
