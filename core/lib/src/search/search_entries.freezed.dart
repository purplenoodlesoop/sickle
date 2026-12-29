// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_entries.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Entry {

 SearchHit get hit; String get title; String get url; int get recency;
/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntryCopyWith<Entry> get copyWith => _$EntryCopyWithImpl<Entry>(this as Entry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Entry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Entry&&(identical(other.hit, _this.hit) || other.hit == _this.hit)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.recency, _this.recency) || other.recency == _this.recency));
}


@override
int get hashCode {
  final _this = this as Entry;
  return Object.hash(runtimeType,_this.hit,_this.title,_this.url,_this.recency);
}

@override
String toString() {
  final _this = this as Entry;
  return 'Entry(hit: ${_this.hit}, title: ${_this.title}, url: ${_this.url}, recency: ${_this.recency})';
}


}

/// @nodoc
abstract mixin class $EntryCopyWith<$Res>  {
  factory $EntryCopyWith(Entry value, $Res Function(Entry) _then) = _$EntryCopyWithImpl;
@useResult
$Res call({
 SearchHit hit, String title, String url, int recency
});


$SearchHitCopyWith<$Res> get hit;

}
/// @nodoc
class _$EntryCopyWithImpl<$Res>
    implements $EntryCopyWith<$Res> {
  _$EntryCopyWithImpl(this._self, this._then);

  final Entry _self;
  final $Res Function(Entry) _then;

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hit = null,Object? title = null,Object? url = null,Object? recency = null,}) {
  return _then(Entry(
hit: null == hit ? _self.hit : hit // ignore: cast_nullable_to_non_nullable
as SearchHit,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,recency: null == recency ? _self.recency : recency // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchHitCopyWith<$Res> get hit {
  
  return $SearchHitCopyWith<$Res>(_self.hit, (value) {
    return _then(_self.copyWith(hit: value));
  });
}
}


/// Adds pattern-matching-related methods to [Entry].
extension EntryPatterns on Entry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Entry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Entry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Entry value)  $default,){
final _that = this;
switch (_that) {
case _Entry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Entry value)?  $default,){
final _that = this;
switch (_that) {
case _Entry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SearchHit hit,  String title,  String url,  int recency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Entry() when $default != null:
return $default(_that.hit,_that.title,_that.url,_that.recency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SearchHit hit,  String title,  String url,  int recency)  $default,) {final _that = this;
switch (_that) {
case _Entry():
return $default(_that.hit,_that.title,_that.url,_that.recency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SearchHit hit,  String title,  String url,  int recency)?  $default,) {final _that = this;
switch (_that) {
case _Entry() when $default != null:
return $default(_that.hit,_that.title,_that.url,_that.recency);case _:
  return null;

}
}

}

/// @nodoc


class _Entry extends Entry {
  const _Entry({required this.hit, required this.title, required this.url, required this.recency}): super._();
  

@override final  SearchHit hit;
@override final  String title;
@override final  String url;
@override final  int recency;

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntryCopyWith<_Entry> get copyWith => __$EntryCopyWithImpl<_Entry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Entry&&(identical(other.hit, hit) || other.hit == hit)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.recency, recency) || other.recency == recency));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hit,title,url,recency);
}

@override
String toString() {
    return 'Entry(hit: $hit, title: $title, url: $url, recency: $recency)';
}


}

/// @nodoc
abstract mixin class _$EntryCopyWith<$Res> implements $EntryCopyWith<$Res> {
  factory _$EntryCopyWith(_Entry value, $Res Function(_Entry) _then) = __$EntryCopyWithImpl;
@override @useResult
$Res call({
 SearchHit hit, String title, String url, int recency
});


@override $SearchHitCopyWith<$Res> get hit;

}
/// @nodoc
class __$EntryCopyWithImpl<$Res>
    implements _$EntryCopyWith<$Res> {
  __$EntryCopyWithImpl(this._self, this._then);

  final _Entry _self;
  final $Res Function(_Entry) _then;

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hit = null,Object? title = null,Object? url = null,Object? recency = null,}) {
  return _then(_Entry(
hit: null == hit ? _self.hit : hit // ignore: cast_nullable_to_non_nullable
as SearchHit,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,recency: null == recency ? _self.recency : recency // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchHitCopyWith<$Res> get hit {
  
  return $SearchHitCopyWith<$Res>(_self.hit, (value) {
    return _then(_self.copyWith(hit: value));
  });
}
}

/// @nodoc
mixin _$SearchEntries {

 IList<Entry> get tabs; IList<Entry> get spaces; IList<Entry> get archive; IList<Entry> get history;
/// Create a copy of SearchEntries
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchEntriesCopyWith<SearchEntries> get copyWith => _$SearchEntriesCopyWithImpl<SearchEntries>(this as SearchEntries, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchEntries;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchEntries&&const DeepCollectionEquality().equals(other.tabs, _this.tabs)&&const DeepCollectionEquality().equals(other.spaces, _this.spaces)&&const DeepCollectionEquality().equals(other.archive, _this.archive)&&const DeepCollectionEquality().equals(other.history, _this.history));
}


@override
int get hashCode {
  final _this = this as SearchEntries;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.tabs),const DeepCollectionEquality().hash(_this.spaces),const DeepCollectionEquality().hash(_this.archive),const DeepCollectionEquality().hash(_this.history));
}

@override
String toString() {
  final _this = this as SearchEntries;
  return 'SearchEntries(tabs: ${_this.tabs}, spaces: ${_this.spaces}, archive: ${_this.archive}, history: ${_this.history})';
}


}

/// @nodoc
abstract mixin class $SearchEntriesCopyWith<$Res>  {
  factory $SearchEntriesCopyWith(SearchEntries value, $Res Function(SearchEntries) _then) = _$SearchEntriesCopyWithImpl;
@useResult
$Res call({
 IList<Entry> tabs, IList<Entry> spaces, IList<Entry> archive, IList<Entry> history
});




}
/// @nodoc
class _$SearchEntriesCopyWithImpl<$Res>
    implements $SearchEntriesCopyWith<$Res> {
  _$SearchEntriesCopyWithImpl(this._self, this._then);

  final SearchEntries _self;
  final $Res Function(SearchEntries) _then;

/// Create a copy of SearchEntries
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tabs = null,Object? spaces = null,Object? archive = null,Object? history = null,}) {
  return _then(SearchEntries(
tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as IList<Entry>,spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as IList<Entry>,archive: null == archive ? _self.archive : archive // ignore: cast_nullable_to_non_nullable
as IList<Entry>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as IList<Entry>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchEntries].
extension SearchEntriesPatterns on SearchEntries {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchEntries value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchEntries() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchEntries value)  $default,){
final _that = this;
switch (_that) {
case _SearchEntries():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchEntries value)?  $default,){
final _that = this;
switch (_that) {
case _SearchEntries() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<Entry> tabs,  IList<Entry> spaces,  IList<Entry> archive,  IList<Entry> history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchEntries() when $default != null:
return $default(_that.tabs,_that.spaces,_that.archive,_that.history);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<Entry> tabs,  IList<Entry> spaces,  IList<Entry> archive,  IList<Entry> history)  $default,) {final _that = this;
switch (_that) {
case _SearchEntries():
return $default(_that.tabs,_that.spaces,_that.archive,_that.history);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<Entry> tabs,  IList<Entry> spaces,  IList<Entry> archive,  IList<Entry> history)?  $default,) {final _that = this;
switch (_that) {
case _SearchEntries() when $default != null:
return $default(_that.tabs,_that.spaces,_that.archive,_that.history);case _:
  return null;

}
}

}

/// @nodoc


class _SearchEntries extends SearchEntries {
  const _SearchEntries({required this.tabs, required this.spaces, required this.archive, required this.history}): super._();
  

@override final  IList<Entry> tabs;
@override final  IList<Entry> spaces;
@override final  IList<Entry> archive;
@override final  IList<Entry> history;

/// Create a copy of SearchEntries
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchEntriesCopyWith<_SearchEntries> get copyWith => __$SearchEntriesCopyWithImpl<_SearchEntries>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchEntries&&const DeepCollectionEquality().equals(other.tabs, tabs)&&const DeepCollectionEquality().equals(other.spaces, spaces)&&const DeepCollectionEquality().equals(other.archive, archive)&&const DeepCollectionEquality().equals(other.history, history));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(tabs),const DeepCollectionEquality().hash(spaces),const DeepCollectionEquality().hash(archive),const DeepCollectionEquality().hash(history));
}

@override
String toString() {
    return 'SearchEntries(tabs: $tabs, spaces: $spaces, archive: $archive, history: $history)';
}


}

/// @nodoc
abstract mixin class _$SearchEntriesCopyWith<$Res> implements $SearchEntriesCopyWith<$Res> {
  factory _$SearchEntriesCopyWith(_SearchEntries value, $Res Function(_SearchEntries) _then) = __$SearchEntriesCopyWithImpl;
@override @useResult
$Res call({
 IList<Entry> tabs, IList<Entry> spaces, IList<Entry> archive, IList<Entry> history
});




}
/// @nodoc
class __$SearchEntriesCopyWithImpl<$Res>
    implements _$SearchEntriesCopyWith<$Res> {
  __$SearchEntriesCopyWithImpl(this._self, this._then);

  final _SearchEntries _self;
  final $Res Function(_SearchEntries) _then;

/// Create a copy of SearchEntries
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tabs = null,Object? spaces = null,Object? archive = null,Object? history = null,}) {
  return _then(_SearchEntries(
tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as IList<Entry>,spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as IList<Entry>,archive: null == archive ? _self.archive : archive // ignore: cast_nullable_to_non_nullable
as IList<Entry>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as IList<Entry>,
  ));
}


}

// dart format on
