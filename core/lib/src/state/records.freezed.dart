// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'records.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ArchivedTab {

 Tab get tab; String get space;@SwiftDate() DateTime get archivedAt;
/// Create a copy of ArchivedTab
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArchivedTabCopyWith<ArchivedTab> get copyWith => _$ArchivedTabCopyWithImpl<ArchivedTab>(this as ArchivedTab, _$identity);

  /// Serializes this ArchivedTab to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ArchivedTab;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArchivedTab&&(identical(other.tab, _this.tab) || other.tab == _this.tab)&&(identical(other.space, _this.space) || other.space == _this.space)&&(identical(other.archivedAt, _this.archivedAt) || other.archivedAt == _this.archivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ArchivedTab;
  return Object.hash(runtimeType,_this.tab,_this.space,_this.archivedAt);
}

@override
String toString() {
  final _this = this as ArchivedTab;
  return 'ArchivedTab(tab: ${_this.tab}, space: ${_this.space}, archivedAt: ${_this.archivedAt})';
}


}

/// @nodoc
abstract mixin class $ArchivedTabCopyWith<$Res>  {
  factory $ArchivedTabCopyWith(ArchivedTab value, $Res Function(ArchivedTab) _then) = _$ArchivedTabCopyWithImpl;
@useResult
$Res call({
 Tab tab, String space,@SwiftDate() DateTime archivedAt
});


$TabCopyWith<$Res> get tab;

}
/// @nodoc
class _$ArchivedTabCopyWithImpl<$Res>
    implements $ArchivedTabCopyWith<$Res> {
  _$ArchivedTabCopyWithImpl(this._self, this._then);

  final ArchivedTab _self;
  final $Res Function(ArchivedTab) _then;

/// Create a copy of ArchivedTab
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tab = null,Object? space = null,Object? archivedAt = null,}) {
  return _then(ArchivedTab(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as Tab,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as String,archivedAt: null == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of ArchivedTab
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TabCopyWith<$Res> get tab {
  
  return $TabCopyWith<$Res>(_self.tab, (value) {
    return _then(_self.copyWith(tab: value));
  });
}
}


/// Adds pattern-matching-related methods to [ArchivedTab].
extension ArchivedTabPatterns on ArchivedTab {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArchivedTab value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArchivedTab() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArchivedTab value)  $default,){
final _that = this;
switch (_that) {
case _ArchivedTab():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArchivedTab value)?  $default,){
final _that = this;
switch (_that) {
case _ArchivedTab() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Tab tab,  String space, @SwiftDate()  DateTime archivedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArchivedTab() when $default != null:
return $default(_that.tab,_that.space,_that.archivedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Tab tab,  String space, @SwiftDate()  DateTime archivedAt)  $default,) {final _that = this;
switch (_that) {
case _ArchivedTab():
return $default(_that.tab,_that.space,_that.archivedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Tab tab,  String space, @SwiftDate()  DateTime archivedAt)?  $default,) {final _that = this;
switch (_that) {
case _ArchivedTab() when $default != null:
return $default(_that.tab,_that.space,_that.archivedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ArchivedTab implements ArchivedTab {
  const _ArchivedTab({required this.tab, required this.space, @SwiftDate() required this.archivedAt});
  factory _ArchivedTab.fromJson(Map<String, dynamic> json) => _$ArchivedTabFromJson(json);

@override final  Tab tab;
@override final  String space;
@override@SwiftDate() final  DateTime archivedAt;

/// Create a copy of ArchivedTab
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArchivedTabCopyWith<_ArchivedTab> get copyWith => __$ArchivedTabCopyWithImpl<_ArchivedTab>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ArchivedTabToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArchivedTab&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.space, space) || other.space == space)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tab,space,archivedAt);
}

@override
String toString() {
    return 'ArchivedTab(tab: $tab, space: $space, archivedAt: $archivedAt)';
}


}

/// @nodoc
abstract mixin class _$ArchivedTabCopyWith<$Res> implements $ArchivedTabCopyWith<$Res> {
  factory _$ArchivedTabCopyWith(_ArchivedTab value, $Res Function(_ArchivedTab) _then) = __$ArchivedTabCopyWithImpl;
@override @useResult
$Res call({
 Tab tab, String space,@SwiftDate() DateTime archivedAt
});


@override $TabCopyWith<$Res> get tab;

}
/// @nodoc
class __$ArchivedTabCopyWithImpl<$Res>
    implements _$ArchivedTabCopyWith<$Res> {
  __$ArchivedTabCopyWithImpl(this._self, this._then);

  final _ArchivedTab _self;
  final $Res Function(_ArchivedTab) _then;

/// Create a copy of ArchivedTab
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,Object? space = null,Object? archivedAt = null,}) {
  return _then(_ArchivedTab(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as Tab,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as String,archivedAt: null == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of ArchivedTab
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TabCopyWith<$Res> get tab {
  
  return $TabCopyWith<$Res>(_self.tab, (value) {
    return _then(_self.copyWith(tab: value));
  });
}
}


/// @nodoc
mixin _$HistoryEntry {

 String get url; String get title;@SwiftDate() DateTime get visitedAt; int get visits;
/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryEntryCopyWith<HistoryEntry> get copyWith => _$HistoryEntryCopyWithImpl<HistoryEntry>(this as HistoryEntry, _$identity);

  /// Serializes this HistoryEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryEntry&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.visitedAt, _this.visitedAt) || other.visitedAt == _this.visitedAt)&&(identical(other.visits, _this.visits) || other.visits == _this.visits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryEntry;
  return Object.hash(runtimeType,_this.url,_this.title,_this.visitedAt,_this.visits);
}

@override
String toString() {
  final _this = this as HistoryEntry;
  return 'HistoryEntry(url: ${_this.url}, title: ${_this.title}, visitedAt: ${_this.visitedAt}, visits: ${_this.visits})';
}


}

/// @nodoc
abstract mixin class $HistoryEntryCopyWith<$Res>  {
  factory $HistoryEntryCopyWith(HistoryEntry value, $Res Function(HistoryEntry) _then) = _$HistoryEntryCopyWithImpl;
@useResult
$Res call({
 String url, String title,@SwiftDate() DateTime visitedAt, int visits
});




}
/// @nodoc
class _$HistoryEntryCopyWithImpl<$Res>
    implements $HistoryEntryCopyWith<$Res> {
  _$HistoryEntryCopyWithImpl(this._self, this._then);

  final HistoryEntry _self;
  final $Res Function(HistoryEntry) _then;

/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? title = null,Object? visitedAt = null,Object? visits = null,}) {
  return _then(HistoryEntry(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,visitedAt: null == visitedAt ? _self.visitedAt : visitedAt // ignore: cast_nullable_to_non_nullable
as DateTime,visits: null == visits ? _self.visits : visits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryEntry].
extension HistoryEntryPatterns on HistoryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _HistoryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String title, @SwiftDate()  DateTime visitedAt,  int visits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
return $default(_that.url,_that.title,_that.visitedAt,_that.visits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String title, @SwiftDate()  DateTime visitedAt,  int visits)  $default,) {final _that = this;
switch (_that) {
case _HistoryEntry():
return $default(_that.url,_that.title,_that.visitedAt,_that.visits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String title, @SwiftDate()  DateTime visitedAt,  int visits)?  $default,) {final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
return $default(_that.url,_that.title,_that.visitedAt,_that.visits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryEntry implements HistoryEntry {
  const _HistoryEntry({required this.url, required this.title, @SwiftDate() required this.visitedAt, required this.visits});
  factory _HistoryEntry.fromJson(Map<String, dynamic> json) => _$HistoryEntryFromJson(json);

@override final  String url;
@override final  String title;
@override@SwiftDate() final  DateTime visitedAt;
@override final  int visits;

/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryEntryCopyWith<_HistoryEntry> get copyWith => __$HistoryEntryCopyWithImpl<_HistoryEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryEntry&&(identical(other.url, url) || other.url == url)&&(identical(other.title, title) || other.title == title)&&(identical(other.visitedAt, visitedAt) || other.visitedAt == visitedAt)&&(identical(other.visits, visits) || other.visits == visits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,title,visitedAt,visits);
}

@override
String toString() {
    return 'HistoryEntry(url: $url, title: $title, visitedAt: $visitedAt, visits: $visits)';
}


}

/// @nodoc
abstract mixin class _$HistoryEntryCopyWith<$Res> implements $HistoryEntryCopyWith<$Res> {
  factory _$HistoryEntryCopyWith(_HistoryEntry value, $Res Function(_HistoryEntry) _then) = __$HistoryEntryCopyWithImpl;
@override @useResult
$Res call({
 String url, String title,@SwiftDate() DateTime visitedAt, int visits
});




}
/// @nodoc
class __$HistoryEntryCopyWithImpl<$Res>
    implements _$HistoryEntryCopyWith<$Res> {
  __$HistoryEntryCopyWithImpl(this._self, this._then);

  final _HistoryEntry _self;
  final $Res Function(_HistoryEntry) _then;

/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? title = null,Object? visitedAt = null,Object? visits = null,}) {
  return _then(_HistoryEntry(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,visitedAt: null == visitedAt ? _self.visitedAt : visitedAt // ignore: cast_nullable_to_non_nullable
as DateTime,visits: null == visits ? _self.visits : visits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Session {

 IList<String> get openSpaces; String? get activeSpace;
/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionCopyWith<Session> get copyWith => _$SessionCopyWithImpl<Session>(this as Session, _$identity);

  /// Serializes this Session to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Session;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Session&&const DeepCollectionEquality().equals(other.openSpaces, _this.openSpaces)&&(identical(other.activeSpace, _this.activeSpace) || other.activeSpace == _this.activeSpace));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Session;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.openSpaces),_this.activeSpace);
}

@override
String toString() {
  final _this = this as Session;
  return 'Session(openSpaces: ${_this.openSpaces}, activeSpace: ${_this.activeSpace})';
}


}

/// @nodoc
abstract mixin class $SessionCopyWith<$Res>  {
  factory $SessionCopyWith(Session value, $Res Function(Session) _then) = _$SessionCopyWithImpl;
@useResult
$Res call({
 IList<String> openSpaces, String? activeSpace
});




}
/// @nodoc
class _$SessionCopyWithImpl<$Res>
    implements $SessionCopyWith<$Res> {
  _$SessionCopyWithImpl(this._self, this._then);

  final Session _self;
  final $Res Function(Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? openSpaces = null,Object? activeSpace = freezed,}) {
  return _then(Session(
openSpaces: null == openSpaces ? _self.openSpaces : openSpaces // ignore: cast_nullable_to_non_nullable
as IList<String>,activeSpace: freezed == activeSpace ? _self.activeSpace : activeSpace // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Session].
extension SessionPatterns on Session {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Session value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Session value)  $default,){
final _that = this;
switch (_that) {
case _Session():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Session value)?  $default,){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<String> openSpaces,  String? activeSpace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.openSpaces,_that.activeSpace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<String> openSpaces,  String? activeSpace)  $default,) {final _that = this;
switch (_that) {
case _Session():
return $default(_that.openSpaces,_that.activeSpace);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<String> openSpaces,  String? activeSpace)?  $default,) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.openSpaces,_that.activeSpace);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Session implements Session {
  const _Session({this.openSpaces = const IListConst([]), this.activeSpace});
  factory _Session.fromJson(Map<String, dynamic> json) => _$SessionFromJson(json);

@override@JsonKey() final  IList<String> openSpaces;
@override final  String? activeSpace;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionCopyWith<_Session> get copyWith => __$SessionCopyWithImpl<_Session>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Session&&const DeepCollectionEquality().equals(other.openSpaces, openSpaces)&&(identical(other.activeSpace, activeSpace) || other.activeSpace == activeSpace));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(openSpaces),activeSpace);
}

@override
String toString() {
    return 'Session(openSpaces: $openSpaces, activeSpace: $activeSpace)';
}


}

/// @nodoc
abstract mixin class _$SessionCopyWith<$Res> implements $SessionCopyWith<$Res> {
  factory _$SessionCopyWith(_Session value, $Res Function(_Session) _then) = __$SessionCopyWithImpl;
@override @useResult
$Res call({
 IList<String> openSpaces, String? activeSpace
});




}
/// @nodoc
class __$SessionCopyWithImpl<$Res>
    implements _$SessionCopyWith<$Res> {
  __$SessionCopyWithImpl(this._self, this._then);

  final _Session _self;
  final $Res Function(_Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? openSpaces = null,Object? activeSpace = freezed,}) {
  return _then(_Session(
openSpaces: null == openSpaces ? _self.openSpaces : openSpaces // ignore: cast_nullable_to_non_nullable
as IList<String>,activeSpace: freezed == activeSpace ? _self.activeSpace : activeSpace // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$KeyCombo {

 String get key; bool get command; bool get option; bool get shift; bool get control;
/// Create a copy of KeyCombo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyComboCopyWith<KeyCombo> get copyWith => _$KeyComboCopyWithImpl<KeyCombo>(this as KeyCombo, _$identity);

  /// Serializes this KeyCombo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as KeyCombo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyCombo&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.command, _this.command) || other.command == _this.command)&&(identical(other.option, _this.option) || other.option == _this.option)&&(identical(other.shift, _this.shift) || other.shift == _this.shift)&&(identical(other.control, _this.control) || other.control == _this.control));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as KeyCombo;
  return Object.hash(runtimeType,_this.key,_this.command,_this.option,_this.shift,_this.control);
}

@override
String toString() {
  final _this = this as KeyCombo;
  return 'KeyCombo(key: ${_this.key}, command: ${_this.command}, option: ${_this.option}, shift: ${_this.shift}, control: ${_this.control})';
}


}

/// @nodoc
abstract mixin class $KeyComboCopyWith<$Res>  {
  factory $KeyComboCopyWith(KeyCombo value, $Res Function(KeyCombo) _then) = _$KeyComboCopyWithImpl;
@useResult
$Res call({
 String key, bool command, bool option, bool shift, bool control
});




}
/// @nodoc
class _$KeyComboCopyWithImpl<$Res>
    implements $KeyComboCopyWith<$Res> {
  _$KeyComboCopyWithImpl(this._self, this._then);

  final KeyCombo _self;
  final $Res Function(KeyCombo) _then;

/// Create a copy of KeyCombo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? command = null,Object? option = null,Object? shift = null,Object? control = null,}) {
  return _then(KeyCombo(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as bool,option: null == option ? _self.option : option // ignore: cast_nullable_to_non_nullable
as bool,shift: null == shift ? _self.shift : shift // ignore: cast_nullable_to_non_nullable
as bool,control: null == control ? _self.control : control // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [KeyCombo].
extension KeyComboPatterns on KeyCombo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeyCombo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeyCombo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeyCombo value)  $default,){
final _that = this;
switch (_that) {
case _KeyCombo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeyCombo value)?  $default,){
final _that = this;
switch (_that) {
case _KeyCombo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  bool command,  bool option,  bool shift,  bool control)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KeyCombo() when $default != null:
return $default(_that.key,_that.command,_that.option,_that.shift,_that.control);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  bool command,  bool option,  bool shift,  bool control)  $default,) {final _that = this;
switch (_that) {
case _KeyCombo():
return $default(_that.key,_that.command,_that.option,_that.shift,_that.control);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  bool command,  bool option,  bool shift,  bool control)?  $default,) {final _that = this;
switch (_that) {
case _KeyCombo() when $default != null:
return $default(_that.key,_that.command,_that.option,_that.shift,_that.control);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _KeyCombo implements KeyCombo {
  const _KeyCombo({required this.key, this.command = false, this.option = false, this.shift = false, this.control = false});
  factory _KeyCombo.fromJson(Map<String, dynamic> json) => _$KeyComboFromJson(json);

@override final  String key;
@override@JsonKey() final  bool command;
@override@JsonKey() final  bool option;
@override@JsonKey() final  bool shift;
@override@JsonKey() final  bool control;

/// Create a copy of KeyCombo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeyComboCopyWith<_KeyCombo> get copyWith => __$KeyComboCopyWithImpl<_KeyCombo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$KeyComboToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeyCombo&&(identical(other.key, key) || other.key == key)&&(identical(other.command, command) || other.command == command)&&(identical(other.option, option) || other.option == option)&&(identical(other.shift, shift) || other.shift == shift)&&(identical(other.control, control) || other.control == control));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,command,option,shift,control);
}

@override
String toString() {
    return 'KeyCombo(key: $key, command: $command, option: $option, shift: $shift, control: $control)';
}


}

/// @nodoc
abstract mixin class _$KeyComboCopyWith<$Res> implements $KeyComboCopyWith<$Res> {
  factory _$KeyComboCopyWith(_KeyCombo value, $Res Function(_KeyCombo) _then) = __$KeyComboCopyWithImpl;
@override @useResult
$Res call({
 String key, bool command, bool option, bool shift, bool control
});




}
/// @nodoc
class __$KeyComboCopyWithImpl<$Res>
    implements _$KeyComboCopyWith<$Res> {
  __$KeyComboCopyWithImpl(this._self, this._then);

  final _KeyCombo _self;
  final $Res Function(_KeyCombo) _then;

/// Create a copy of KeyCombo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? command = null,Object? option = null,Object? shift = null,Object? control = null,}) {
  return _then(_KeyCombo(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as bool,option: null == option ? _self.option : option // ignore: cast_nullable_to_non_nullable
as bool,shift: null == shift ? _self.shift : shift // ignore: cast_nullable_to_non_nullable
as bool,control: null == control ? _self.control : control // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
