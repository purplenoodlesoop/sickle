// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_answers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CaptureAnswer {

 String get host; CaptureKind get kind; bool get granted;
/// Create a copy of CaptureAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureAnswerCopyWith<CaptureAnswer> get copyWith => _$CaptureAnswerCopyWithImpl<CaptureAnswer>(this as CaptureAnswer, _$identity);

  /// Serializes this CaptureAnswer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CaptureAnswer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureAnswer&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.granted, _this.granted) || other.granted == _this.granted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CaptureAnswer;
  return Object.hash(runtimeType,_this.host,_this.kind,_this.granted);
}

@override
String toString() {
  final _this = this as CaptureAnswer;
  return 'CaptureAnswer(host: ${_this.host}, kind: ${_this.kind}, granted: ${_this.granted})';
}


}

/// @nodoc
abstract mixin class $CaptureAnswerCopyWith<$Res>  {
  factory $CaptureAnswerCopyWith(CaptureAnswer value, $Res Function(CaptureAnswer) _then) = _$CaptureAnswerCopyWithImpl;
@useResult
$Res call({
 String host, CaptureKind kind, bool granted
});




}
/// @nodoc
class _$CaptureAnswerCopyWithImpl<$Res>
    implements $CaptureAnswerCopyWith<$Res> {
  _$CaptureAnswerCopyWithImpl(this._self, this._then);

  final CaptureAnswer _self;
  final $Res Function(CaptureAnswer) _then;

/// Create a copy of CaptureAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? host = null,Object? kind = null,Object? granted = null,}) {
  return _then(CaptureAnswer(
host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CaptureKind,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CaptureAnswer].
extension CaptureAnswerPatterns on CaptureAnswer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaptureAnswer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaptureAnswer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaptureAnswer value)  $default,){
final _that = this;
switch (_that) {
case _CaptureAnswer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaptureAnswer value)?  $default,){
final _that = this;
switch (_that) {
case _CaptureAnswer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String host,  CaptureKind kind,  bool granted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaptureAnswer() when $default != null:
return $default(_that.host,_that.kind,_that.granted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String host,  CaptureKind kind,  bool granted)  $default,) {final _that = this;
switch (_that) {
case _CaptureAnswer():
return $default(_that.host,_that.kind,_that.granted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String host,  CaptureKind kind,  bool granted)?  $default,) {final _that = this;
switch (_that) {
case _CaptureAnswer() when $default != null:
return $default(_that.host,_that.kind,_that.granted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CaptureAnswer implements CaptureAnswer {
  const _CaptureAnswer({required this.host, required this.kind, required this.granted});
  factory _CaptureAnswer.fromJson(Map<String, dynamic> json) => _$CaptureAnswerFromJson(json);

@override final  String host;
@override final  CaptureKind kind;
@override final  bool granted;

/// Create a copy of CaptureAnswer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaptureAnswerCopyWith<_CaptureAnswer> get copyWith => __$CaptureAnswerCopyWithImpl<_CaptureAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaptureAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaptureAnswer&&(identical(other.host, host) || other.host == host)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.granted, granted) || other.granted == granted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,host,kind,granted);
}

@override
String toString() {
    return 'CaptureAnswer(host: $host, kind: $kind, granted: $granted)';
}


}

/// @nodoc
abstract mixin class _$CaptureAnswerCopyWith<$Res> implements $CaptureAnswerCopyWith<$Res> {
  factory _$CaptureAnswerCopyWith(_CaptureAnswer value, $Res Function(_CaptureAnswer) _then) = __$CaptureAnswerCopyWithImpl;
@override @useResult
$Res call({
 String host, CaptureKind kind, bool granted
});




}
/// @nodoc
class __$CaptureAnswerCopyWithImpl<$Res>
    implements _$CaptureAnswerCopyWith<$Res> {
  __$CaptureAnswerCopyWithImpl(this._self, this._then);

  final _CaptureAnswer _self;
  final $Res Function(_CaptureAnswer) _then;

/// Create a copy of CaptureAnswer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? host = null,Object? kind = null,Object? granted = null,}) {
  return _then(_CaptureAnswer(
host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CaptureKind,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SiteAnswers {

 IList<CaptureAnswer> get capture; IList<String> get appLinks; IMap<String, double> get zoom;
/// Create a copy of SiteAnswers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteAnswersCopyWith<SiteAnswers> get copyWith => _$SiteAnswersCopyWithImpl<SiteAnswers>(this as SiteAnswers, _$identity);

  /// Serializes this SiteAnswers to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SiteAnswers;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteAnswers&&const DeepCollectionEquality().equals(other.capture, _this.capture)&&const DeepCollectionEquality().equals(other.appLinks, _this.appLinks)&&(identical(other.zoom, _this.zoom) || other.zoom == _this.zoom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SiteAnswers;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.capture),const DeepCollectionEquality().hash(_this.appLinks),_this.zoom);
}

@override
String toString() {
  final _this = this as SiteAnswers;
  return 'SiteAnswers(capture: ${_this.capture}, appLinks: ${_this.appLinks}, zoom: ${_this.zoom})';
}


}

/// @nodoc
abstract mixin class $SiteAnswersCopyWith<$Res>  {
  factory $SiteAnswersCopyWith(SiteAnswers value, $Res Function(SiteAnswers) _then) = _$SiteAnswersCopyWithImpl;
@useResult
$Res call({
 IList<CaptureAnswer> capture, IList<String> appLinks, IMap<String, double> zoom
});




}
/// @nodoc
class _$SiteAnswersCopyWithImpl<$Res>
    implements $SiteAnswersCopyWith<$Res> {
  _$SiteAnswersCopyWithImpl(this._self, this._then);

  final SiteAnswers _self;
  final $Res Function(SiteAnswers) _then;

/// Create a copy of SiteAnswers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? capture = null,Object? appLinks = null,Object? zoom = null,}) {
  return _then(SiteAnswers(
capture: null == capture ? _self.capture : capture // ignore: cast_nullable_to_non_nullable
as IList<CaptureAnswer>,appLinks: null == appLinks ? _self.appLinks : appLinks // ignore: cast_nullable_to_non_nullable
as IList<String>,zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as IMap<String, double>,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteAnswers].
extension SiteAnswersPatterns on SiteAnswers {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteAnswers value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteAnswers() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteAnswers value)  $default,){
final _that = this;
switch (_that) {
case _SiteAnswers():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteAnswers value)?  $default,){
final _that = this;
switch (_that) {
case _SiteAnswers() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<CaptureAnswer> capture,  IList<String> appLinks,  IMap<String, double> zoom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteAnswers() when $default != null:
return $default(_that.capture,_that.appLinks,_that.zoom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<CaptureAnswer> capture,  IList<String> appLinks,  IMap<String, double> zoom)  $default,) {final _that = this;
switch (_that) {
case _SiteAnswers():
return $default(_that.capture,_that.appLinks,_that.zoom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<CaptureAnswer> capture,  IList<String> appLinks,  IMap<String, double> zoom)?  $default,) {final _that = this;
switch (_that) {
case _SiteAnswers() when $default != null:
return $default(_that.capture,_that.appLinks,_that.zoom);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SiteAnswers extends SiteAnswers {
  const _SiteAnswers({this.capture = const IListConst([]), this.appLinks = const IListConst([]), this.zoom = const IMapConst({})}): super._();
  factory _SiteAnswers.fromJson(Map<String, dynamic> json) => _$SiteAnswersFromJson(json);

@override@JsonKey() final  IList<CaptureAnswer> capture;
@override@JsonKey() final  IList<String> appLinks;
@override@JsonKey() final  IMap<String, double> zoom;

/// Create a copy of SiteAnswers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteAnswersCopyWith<_SiteAnswers> get copyWith => __$SiteAnswersCopyWithImpl<_SiteAnswers>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteAnswersToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteAnswers&&const DeepCollectionEquality().equals(other.capture, capture)&&const DeepCollectionEquality().equals(other.appLinks, appLinks)&&(identical(other.zoom, zoom) || other.zoom == zoom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(capture),const DeepCollectionEquality().hash(appLinks),zoom);
}

@override
String toString() {
    return 'SiteAnswers(capture: $capture, appLinks: $appLinks, zoom: $zoom)';
}


}

/// @nodoc
abstract mixin class _$SiteAnswersCopyWith<$Res> implements $SiteAnswersCopyWith<$Res> {
  factory _$SiteAnswersCopyWith(_SiteAnswers value, $Res Function(_SiteAnswers) _then) = __$SiteAnswersCopyWithImpl;
@override @useResult
$Res call({
 IList<CaptureAnswer> capture, IList<String> appLinks, IMap<String, double> zoom
});




}
/// @nodoc
class __$SiteAnswersCopyWithImpl<$Res>
    implements _$SiteAnswersCopyWith<$Res> {
  __$SiteAnswersCopyWithImpl(this._self, this._then);

  final _SiteAnswers _self;
  final $Res Function(_SiteAnswers) _then;

/// Create a copy of SiteAnswers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? capture = null,Object? appLinks = null,Object? zoom = null,}) {
  return _then(_SiteAnswers(
capture: null == capture ? _self.capture : capture // ignore: cast_nullable_to_non_nullable
as IList<CaptureAnswer>,appLinks: null == appLinks ? _self.appLinks : appLinks // ignore: cast_nullable_to_non_nullable
as IList<String>,zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as IMap<String, double>,
  ));
}


}

// dart format on
