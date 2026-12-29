// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'page_facts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PageFacts {

 bool get loading; bool get audible; String? get mediaTitle; bool get muted; bool get hasVideo; bool get canGoBack; bool get canGoForward; bool get translated; bool get typed; bool get capturing;
/// Create a copy of PageFacts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PageFactsCopyWith<PageFacts> get copyWith => _$PageFactsCopyWithImpl<PageFacts>(this as PageFacts, _$identity);

  /// Serializes this PageFacts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PageFacts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PageFacts&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.audible, _this.audible) || other.audible == _this.audible)&&(identical(other.mediaTitle, _this.mediaTitle) || other.mediaTitle == _this.mediaTitle)&&(identical(other.muted, _this.muted) || other.muted == _this.muted)&&(identical(other.hasVideo, _this.hasVideo) || other.hasVideo == _this.hasVideo)&&(identical(other.canGoBack, _this.canGoBack) || other.canGoBack == _this.canGoBack)&&(identical(other.canGoForward, _this.canGoForward) || other.canGoForward == _this.canGoForward)&&(identical(other.translated, _this.translated) || other.translated == _this.translated)&&(identical(other.typed, _this.typed) || other.typed == _this.typed)&&(identical(other.capturing, _this.capturing) || other.capturing == _this.capturing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PageFacts;
  return Object.hash(runtimeType,_this.loading,_this.audible,_this.mediaTitle,_this.muted,_this.hasVideo,_this.canGoBack,_this.canGoForward,_this.translated,_this.typed,_this.capturing);
}

@override
String toString() {
  final _this = this as PageFacts;
  return 'PageFacts(loading: ${_this.loading}, audible: ${_this.audible}, mediaTitle: ${_this.mediaTitle}, muted: ${_this.muted}, hasVideo: ${_this.hasVideo}, canGoBack: ${_this.canGoBack}, canGoForward: ${_this.canGoForward}, translated: ${_this.translated}, typed: ${_this.typed}, capturing: ${_this.capturing})';
}


}

/// @nodoc
abstract mixin class $PageFactsCopyWith<$Res>  {
  factory $PageFactsCopyWith(PageFacts value, $Res Function(PageFacts) _then) = _$PageFactsCopyWithImpl;
@useResult
$Res call({
 bool loading, bool audible, String? mediaTitle, bool muted, bool hasVideo, bool canGoBack, bool canGoForward, bool translated, bool typed, bool capturing
});




}
/// @nodoc
class _$PageFactsCopyWithImpl<$Res>
    implements $PageFactsCopyWith<$Res> {
  _$PageFactsCopyWithImpl(this._self, this._then);

  final PageFacts _self;
  final $Res Function(PageFacts) _then;

/// Create a copy of PageFacts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? audible = null,Object? mediaTitle = freezed,Object? muted = null,Object? hasVideo = null,Object? canGoBack = null,Object? canGoForward = null,Object? translated = null,Object? typed = null,Object? capturing = null,}) {
  return _then(PageFacts(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,audible: null == audible ? _self.audible : audible // ignore: cast_nullable_to_non_nullable
as bool,mediaTitle: freezed == mediaTitle ? _self.mediaTitle : mediaTitle // ignore: cast_nullable_to_non_nullable
as String?,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,hasVideo: null == hasVideo ? _self.hasVideo : hasVideo // ignore: cast_nullable_to_non_nullable
as bool,canGoBack: null == canGoBack ? _self.canGoBack : canGoBack // ignore: cast_nullable_to_non_nullable
as bool,canGoForward: null == canGoForward ? _self.canGoForward : canGoForward // ignore: cast_nullable_to_non_nullable
as bool,translated: null == translated ? _self.translated : translated // ignore: cast_nullable_to_non_nullable
as bool,typed: null == typed ? _self.typed : typed // ignore: cast_nullable_to_non_nullable
as bool,capturing: null == capturing ? _self.capturing : capturing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PageFacts].
extension PageFactsPatterns on PageFacts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PageFacts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PageFacts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PageFacts value)  $default,){
final _that = this;
switch (_that) {
case _PageFacts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PageFacts value)?  $default,){
final _that = this;
switch (_that) {
case _PageFacts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  bool audible,  String? mediaTitle,  bool muted,  bool hasVideo,  bool canGoBack,  bool canGoForward,  bool translated,  bool typed,  bool capturing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PageFacts() when $default != null:
return $default(_that.loading,_that.audible,_that.mediaTitle,_that.muted,_that.hasVideo,_that.canGoBack,_that.canGoForward,_that.translated,_that.typed,_that.capturing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  bool audible,  String? mediaTitle,  bool muted,  bool hasVideo,  bool canGoBack,  bool canGoForward,  bool translated,  bool typed,  bool capturing)  $default,) {final _that = this;
switch (_that) {
case _PageFacts():
return $default(_that.loading,_that.audible,_that.mediaTitle,_that.muted,_that.hasVideo,_that.canGoBack,_that.canGoForward,_that.translated,_that.typed,_that.capturing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  bool audible,  String? mediaTitle,  bool muted,  bool hasVideo,  bool canGoBack,  bool canGoForward,  bool translated,  bool typed,  bool capturing)?  $default,) {final _that = this;
switch (_that) {
case _PageFacts() when $default != null:
return $default(_that.loading,_that.audible,_that.mediaTitle,_that.muted,_that.hasVideo,_that.canGoBack,_that.canGoForward,_that.translated,_that.typed,_that.capturing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PageFacts implements PageFacts {
  const _PageFacts({this.loading = false, this.audible = false, this.mediaTitle, this.muted = false, this.hasVideo = false, this.canGoBack = false, this.canGoForward = false, this.translated = false, this.typed = false, this.capturing = false});
  factory _PageFacts.fromJson(Map<String, dynamic> json) => _$PageFactsFromJson(json);

@override@JsonKey() final  bool loading;
@override@JsonKey() final  bool audible;
@override final  String? mediaTitle;
@override@JsonKey() final  bool muted;
@override@JsonKey() final  bool hasVideo;
@override@JsonKey() final  bool canGoBack;
@override@JsonKey() final  bool canGoForward;
@override@JsonKey() final  bool translated;
@override@JsonKey() final  bool typed;
@override@JsonKey() final  bool capturing;

/// Create a copy of PageFacts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PageFactsCopyWith<_PageFacts> get copyWith => __$PageFactsCopyWithImpl<_PageFacts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PageFactsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PageFacts&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.audible, audible) || other.audible == audible)&&(identical(other.mediaTitle, mediaTitle) || other.mediaTitle == mediaTitle)&&(identical(other.muted, muted) || other.muted == muted)&&(identical(other.hasVideo, hasVideo) || other.hasVideo == hasVideo)&&(identical(other.canGoBack, canGoBack) || other.canGoBack == canGoBack)&&(identical(other.canGoForward, canGoForward) || other.canGoForward == canGoForward)&&(identical(other.translated, translated) || other.translated == translated)&&(identical(other.typed, typed) || other.typed == typed)&&(identical(other.capturing, capturing) || other.capturing == capturing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,loading,audible,mediaTitle,muted,hasVideo,canGoBack,canGoForward,translated,typed,capturing);
}

@override
String toString() {
    return 'PageFacts(loading: $loading, audible: $audible, mediaTitle: $mediaTitle, muted: $muted, hasVideo: $hasVideo, canGoBack: $canGoBack, canGoForward: $canGoForward, translated: $translated, typed: $typed, capturing: $capturing)';
}


}

/// @nodoc
abstract mixin class _$PageFactsCopyWith<$Res> implements $PageFactsCopyWith<$Res> {
  factory _$PageFactsCopyWith(_PageFacts value, $Res Function(_PageFacts) _then) = __$PageFactsCopyWithImpl;
@override @useResult
$Res call({
 bool loading, bool audible, String? mediaTitle, bool muted, bool hasVideo, bool canGoBack, bool canGoForward, bool translated, bool typed, bool capturing
});




}
/// @nodoc
class __$PageFactsCopyWithImpl<$Res>
    implements _$PageFactsCopyWith<$Res> {
  __$PageFactsCopyWithImpl(this._self, this._then);

  final _PageFacts _self;
  final $Res Function(_PageFacts) _then;

/// Create a copy of PageFacts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? audible = null,Object? mediaTitle = freezed,Object? muted = null,Object? hasVideo = null,Object? canGoBack = null,Object? canGoForward = null,Object? translated = null,Object? typed = null,Object? capturing = null,}) {
  return _then(_PageFacts(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,audible: null == audible ? _self.audible : audible // ignore: cast_nullable_to_non_nullable
as bool,mediaTitle: freezed == mediaTitle ? _self.mediaTitle : mediaTitle // ignore: cast_nullable_to_non_nullable
as String?,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,hasVideo: null == hasVideo ? _self.hasVideo : hasVideo // ignore: cast_nullable_to_non_nullable
as bool,canGoBack: null == canGoBack ? _self.canGoBack : canGoBack // ignore: cast_nullable_to_non_nullable
as bool,canGoForward: null == canGoForward ? _self.canGoForward : canGoForward // ignore: cast_nullable_to_non_nullable
as bool,translated: null == translated ? _self.translated : translated // ignore: cast_nullable_to_non_nullable
as bool,typed: null == typed ? _self.typed : typed // ignore: cast_nullable_to_non_nullable
as bool,capturing: null == capturing ? _self.capturing : capturing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$NativeFacts {

 IMap<String, PageFacts> get pages; IMap<String, String> get icons; IList<String> get playing; String? get blockingProblem; bool get systemDark;
/// Create a copy of NativeFacts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NativeFactsCopyWith<NativeFacts> get copyWith => _$NativeFactsCopyWithImpl<NativeFacts>(this as NativeFacts, _$identity);

  /// Serializes this NativeFacts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NativeFacts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NativeFacts&&(identical(other.pages, _this.pages) || other.pages == _this.pages)&&(identical(other.icons, _this.icons) || other.icons == _this.icons)&&const DeepCollectionEquality().equals(other.playing, _this.playing)&&(identical(other.blockingProblem, _this.blockingProblem) || other.blockingProblem == _this.blockingProblem)&&(identical(other.systemDark, _this.systemDark) || other.systemDark == _this.systemDark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NativeFacts;
  return Object.hash(runtimeType,_this.pages,_this.icons,const DeepCollectionEquality().hash(_this.playing),_this.blockingProblem,_this.systemDark);
}

@override
String toString() {
  final _this = this as NativeFacts;
  return 'NativeFacts(pages: ${_this.pages}, icons: ${_this.icons}, playing: ${_this.playing}, blockingProblem: ${_this.blockingProblem}, systemDark: ${_this.systemDark})';
}


}

/// @nodoc
abstract mixin class $NativeFactsCopyWith<$Res>  {
  factory $NativeFactsCopyWith(NativeFacts value, $Res Function(NativeFacts) _then) = _$NativeFactsCopyWithImpl;
@useResult
$Res call({
 IMap<String, PageFacts> pages, IMap<String, String> icons, IList<String> playing, String? blockingProblem, bool systemDark
});




}
/// @nodoc
class _$NativeFactsCopyWithImpl<$Res>
    implements $NativeFactsCopyWith<$Res> {
  _$NativeFactsCopyWithImpl(this._self, this._then);

  final NativeFacts _self;
  final $Res Function(NativeFacts) _then;

/// Create a copy of NativeFacts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pages = null,Object? icons = null,Object? playing = null,Object? blockingProblem = freezed,Object? systemDark = null,}) {
  return _then(NativeFacts(
pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as IMap<String, PageFacts>,icons: null == icons ? _self.icons : icons // ignore: cast_nullable_to_non_nullable
as IMap<String, String>,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as IList<String>,blockingProblem: freezed == blockingProblem ? _self.blockingProblem : blockingProblem // ignore: cast_nullable_to_non_nullable
as String?,systemDark: null == systemDark ? _self.systemDark : systemDark // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NativeFacts].
extension NativeFactsPatterns on NativeFacts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NativeFacts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NativeFacts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NativeFacts value)  $default,){
final _that = this;
switch (_that) {
case _NativeFacts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NativeFacts value)?  $default,){
final _that = this;
switch (_that) {
case _NativeFacts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IMap<String, PageFacts> pages,  IMap<String, String> icons,  IList<String> playing,  String? blockingProblem,  bool systemDark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NativeFacts() when $default != null:
return $default(_that.pages,_that.icons,_that.playing,_that.blockingProblem,_that.systemDark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IMap<String, PageFacts> pages,  IMap<String, String> icons,  IList<String> playing,  String? blockingProblem,  bool systemDark)  $default,) {final _that = this;
switch (_that) {
case _NativeFacts():
return $default(_that.pages,_that.icons,_that.playing,_that.blockingProblem,_that.systemDark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IMap<String, PageFacts> pages,  IMap<String, String> icons,  IList<String> playing,  String? blockingProblem,  bool systemDark)?  $default,) {final _that = this;
switch (_that) {
case _NativeFacts() when $default != null:
return $default(_that.pages,_that.icons,_that.playing,_that.blockingProblem,_that.systemDark);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NativeFacts implements NativeFacts {
  const _NativeFacts({this.pages = const IMapConst({}), this.icons = const IMapConst({}), this.playing = const IListConst([]), this.blockingProblem, this.systemDark = true});
  factory _NativeFacts.fromJson(Map<String, dynamic> json) => _$NativeFactsFromJson(json);

@override@JsonKey() final  IMap<String, PageFacts> pages;
@override@JsonKey() final  IMap<String, String> icons;
@override@JsonKey() final  IList<String> playing;
@override final  String? blockingProblem;
@override@JsonKey() final  bool systemDark;

/// Create a copy of NativeFacts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NativeFactsCopyWith<_NativeFacts> get copyWith => __$NativeFactsCopyWithImpl<_NativeFacts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NativeFactsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NativeFacts&&(identical(other.pages, pages) || other.pages == pages)&&(identical(other.icons, icons) || other.icons == icons)&&const DeepCollectionEquality().equals(other.playing, playing)&&(identical(other.blockingProblem, blockingProblem) || other.blockingProblem == blockingProblem)&&(identical(other.systemDark, systemDark) || other.systemDark == systemDark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pages,icons,const DeepCollectionEquality().hash(playing),blockingProblem,systemDark);
}

@override
String toString() {
    return 'NativeFacts(pages: $pages, icons: $icons, playing: $playing, blockingProblem: $blockingProblem, systemDark: $systemDark)';
}


}

/// @nodoc
abstract mixin class _$NativeFactsCopyWith<$Res> implements $NativeFactsCopyWith<$Res> {
  factory _$NativeFactsCopyWith(_NativeFacts value, $Res Function(_NativeFacts) _then) = __$NativeFactsCopyWithImpl;
@override @useResult
$Res call({
 IMap<String, PageFacts> pages, IMap<String, String> icons, IList<String> playing, String? blockingProblem, bool systemDark
});




}
/// @nodoc
class __$NativeFactsCopyWithImpl<$Res>
    implements _$NativeFactsCopyWith<$Res> {
  __$NativeFactsCopyWithImpl(this._self, this._then);

  final _NativeFacts _self;
  final $Res Function(_NativeFacts) _then;

/// Create a copy of NativeFacts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pages = null,Object? icons = null,Object? playing = null,Object? blockingProblem = freezed,Object? systemDark = null,}) {
  return _then(_NativeFacts(
pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as IMap<String, PageFacts>,icons: null == icons ? _self.icons : icons // ignore: cast_nullable_to_non_nullable
as IMap<String, String>,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as IList<String>,blockingProblem: freezed == blockingProblem ? _self.blockingProblem : blockingProblem // ignore: cast_nullable_to_non_nullable
as String?,systemDark: null == systemDark ? _self.systemDark : systemDark // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
