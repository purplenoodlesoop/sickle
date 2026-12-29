// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'boost.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Boost {

 String get id; String get name; IList<String> get patterns; bool get enabled; BoostScheme get colorScheme; String? get font; IList<String> get zaps; bool get allowScriptsOnSensitive;
/// Create a copy of Boost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoostCopyWith<Boost> get copyWith => _$BoostCopyWithImpl<Boost>(this as Boost, _$identity);

  /// Serializes this Boost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Boost;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Boost&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.patterns, _this.patterns)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.colorScheme, _this.colorScheme) || other.colorScheme == _this.colorScheme)&&(identical(other.font, _this.font) || other.font == _this.font)&&const DeepCollectionEquality().equals(other.zaps, _this.zaps)&&(identical(other.allowScriptsOnSensitive, _this.allowScriptsOnSensitive) || other.allowScriptsOnSensitive == _this.allowScriptsOnSensitive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Boost;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.patterns),_this.enabled,_this.colorScheme,_this.font,const DeepCollectionEquality().hash(_this.zaps),_this.allowScriptsOnSensitive);
}

@override
String toString() {
  final _this = this as Boost;
  return 'Boost(id: ${_this.id}, name: ${_this.name}, patterns: ${_this.patterns}, enabled: ${_this.enabled}, colorScheme: ${_this.colorScheme}, font: ${_this.font}, zaps: ${_this.zaps}, allowScriptsOnSensitive: ${_this.allowScriptsOnSensitive})';
}


}

/// @nodoc
abstract mixin class $BoostCopyWith<$Res>  {
  factory $BoostCopyWith(Boost value, $Res Function(Boost) _then) = _$BoostCopyWithImpl;
@useResult
$Res call({
 String id, String name, IList<String> patterns, bool enabled, BoostScheme colorScheme, String? font, IList<String> zaps, bool allowScriptsOnSensitive
});




}
/// @nodoc
class _$BoostCopyWithImpl<$Res>
    implements $BoostCopyWith<$Res> {
  _$BoostCopyWithImpl(this._self, this._then);

  final Boost _self;
  final $Res Function(Boost) _then;

/// Create a copy of Boost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? patterns = null,Object? enabled = null,Object? colorScheme = null,Object? font = freezed,Object? zaps = null,Object? allowScriptsOnSensitive = null,}) {
  return _then(Boost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,patterns: null == patterns ? _self.patterns : patterns // ignore: cast_nullable_to_non_nullable
as IList<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,colorScheme: null == colorScheme ? _self.colorScheme : colorScheme // ignore: cast_nullable_to_non_nullable
as BoostScheme,font: freezed == font ? _self.font : font // ignore: cast_nullable_to_non_nullable
as String?,zaps: null == zaps ? _self.zaps : zaps // ignore: cast_nullable_to_non_nullable
as IList<String>,allowScriptsOnSensitive: null == allowScriptsOnSensitive ? _self.allowScriptsOnSensitive : allowScriptsOnSensitive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Boost].
extension BoostPatterns on Boost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Boost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Boost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Boost value)  $default,){
final _that = this;
switch (_that) {
case _Boost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Boost value)?  $default,){
final _that = this;
switch (_that) {
case _Boost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  IList<String> patterns,  bool enabled,  BoostScheme colorScheme,  String? font,  IList<String> zaps,  bool allowScriptsOnSensitive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Boost() when $default != null:
return $default(_that.id,_that.name,_that.patterns,_that.enabled,_that.colorScheme,_that.font,_that.zaps,_that.allowScriptsOnSensitive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  IList<String> patterns,  bool enabled,  BoostScheme colorScheme,  String? font,  IList<String> zaps,  bool allowScriptsOnSensitive)  $default,) {final _that = this;
switch (_that) {
case _Boost():
return $default(_that.id,_that.name,_that.patterns,_that.enabled,_that.colorScheme,_that.font,_that.zaps,_that.allowScriptsOnSensitive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  IList<String> patterns,  bool enabled,  BoostScheme colorScheme,  String? font,  IList<String> zaps,  bool allowScriptsOnSensitive)?  $default,) {final _that = this;
switch (_that) {
case _Boost() when $default != null:
return $default(_that.id,_that.name,_that.patterns,_that.enabled,_that.colorScheme,_that.font,_that.zaps,_that.allowScriptsOnSensitive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Boost extends Boost {
  const _Boost({required this.id, this.name = "Boost", this.patterns = const IListConst([]), this.enabled = true, this.colorScheme = BoostScheme.auto, this.font, this.zaps = const IListConst([]), this.allowScriptsOnSensitive = false}): super._();
  factory _Boost.fromJson(Map<String, dynamic> json) => _$BoostFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override@JsonKey() final  IList<String> patterns;
@override@JsonKey() final  bool enabled;
@override@JsonKey() final  BoostScheme colorScheme;
@override final  String? font;
@override@JsonKey() final  IList<String> zaps;
@override@JsonKey() final  bool allowScriptsOnSensitive;

/// Create a copy of Boost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoostCopyWith<_Boost> get copyWith => __$BoostCopyWithImpl<_Boost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoostToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Boost&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.patterns, patterns)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.colorScheme, colorScheme) || other.colorScheme == colorScheme)&&(identical(other.font, font) || other.font == font)&&const DeepCollectionEquality().equals(other.zaps, zaps)&&(identical(other.allowScriptsOnSensitive, allowScriptsOnSensitive) || other.allowScriptsOnSensitive == allowScriptsOnSensitive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(patterns),enabled,colorScheme,font,const DeepCollectionEquality().hash(zaps),allowScriptsOnSensitive);
}

@override
String toString() {
    return 'Boost(id: $id, name: $name, patterns: $patterns, enabled: $enabled, colorScheme: $colorScheme, font: $font, zaps: $zaps, allowScriptsOnSensitive: $allowScriptsOnSensitive)';
}


}

/// @nodoc
abstract mixin class _$BoostCopyWith<$Res> implements $BoostCopyWith<$Res> {
  factory _$BoostCopyWith(_Boost value, $Res Function(_Boost) _then) = __$BoostCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, IList<String> patterns, bool enabled, BoostScheme colorScheme, String? font, IList<String> zaps, bool allowScriptsOnSensitive
});




}
/// @nodoc
class __$BoostCopyWithImpl<$Res>
    implements _$BoostCopyWith<$Res> {
  __$BoostCopyWithImpl(this._self, this._then);

  final _Boost _self;
  final $Res Function(_Boost) _then;

/// Create a copy of Boost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? patterns = null,Object? enabled = null,Object? colorScheme = null,Object? font = freezed,Object? zaps = null,Object? allowScriptsOnSensitive = null,}) {
  return _then(_Boost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,patterns: null == patterns ? _self.patterns : patterns // ignore: cast_nullable_to_non_nullable
as IList<String>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,colorScheme: null == colorScheme ? _self.colorScheme : colorScheme // ignore: cast_nullable_to_non_nullable
as BoostScheme,font: freezed == font ? _self.font : font // ignore: cast_nullable_to_non_nullable
as String?,zaps: null == zaps ? _self.zaps : zaps // ignore: cast_nullable_to_non_nullable
as IList<String>,allowScriptsOnSensitive: null == allowScriptsOnSensitive ? _self.allowScriptsOnSensitive : allowScriptsOnSensitive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BoostFiles {

 Boost get manifest; String get css; String get script;
/// Create a copy of BoostFiles
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoostFilesCopyWith<BoostFiles> get copyWith => _$BoostFilesCopyWithImpl<BoostFiles>(this as BoostFiles, _$identity);

  /// Serializes this BoostFiles to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BoostFiles;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoostFiles&&(identical(other.manifest, _this.manifest) || other.manifest == _this.manifest)&&(identical(other.css, _this.css) || other.css == _this.css)&&(identical(other.script, _this.script) || other.script == _this.script));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BoostFiles;
  return Object.hash(runtimeType,_this.manifest,_this.css,_this.script);
}

@override
String toString() {
  final _this = this as BoostFiles;
  return 'BoostFiles(manifest: ${_this.manifest}, css: ${_this.css}, script: ${_this.script})';
}


}

/// @nodoc
abstract mixin class $BoostFilesCopyWith<$Res>  {
  factory $BoostFilesCopyWith(BoostFiles value, $Res Function(BoostFiles) _then) = _$BoostFilesCopyWithImpl;
@useResult
$Res call({
 Boost manifest, String css, String script
});


$BoostCopyWith<$Res> get manifest;

}
/// @nodoc
class _$BoostFilesCopyWithImpl<$Res>
    implements $BoostFilesCopyWith<$Res> {
  _$BoostFilesCopyWithImpl(this._self, this._then);

  final BoostFiles _self;
  final $Res Function(BoostFiles) _then;

/// Create a copy of BoostFiles
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manifest = null,Object? css = null,Object? script = null,}) {
  return _then(BoostFiles(
manifest: null == manifest ? _self.manifest : manifest // ignore: cast_nullable_to_non_nullable
as Boost,css: null == css ? _self.css : css // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of BoostFiles
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoostCopyWith<$Res> get manifest {
  
  return $BoostCopyWith<$Res>(_self.manifest, (value) {
    return _then(_self.copyWith(manifest: value));
  });
}
}


/// Adds pattern-matching-related methods to [BoostFiles].
extension BoostFilesPatterns on BoostFiles {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoostFiles value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoostFiles() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoostFiles value)  $default,){
final _that = this;
switch (_that) {
case _BoostFiles():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoostFiles value)?  $default,){
final _that = this;
switch (_that) {
case _BoostFiles() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Boost manifest,  String css,  String script)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoostFiles() when $default != null:
return $default(_that.manifest,_that.css,_that.script);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Boost manifest,  String css,  String script)  $default,) {final _that = this;
switch (_that) {
case _BoostFiles():
return $default(_that.manifest,_that.css,_that.script);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Boost manifest,  String css,  String script)?  $default,) {final _that = this;
switch (_that) {
case _BoostFiles() when $default != null:
return $default(_that.manifest,_that.css,_that.script);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BoostFiles extends BoostFiles {
  const _BoostFiles({required this.manifest, this.css = "", this.script = ""}): super._();
  factory _BoostFiles.fromJson(Map<String, dynamic> json) => _$BoostFilesFromJson(json);

@override final  Boost manifest;
@override@JsonKey() final  String css;
@override@JsonKey() final  String script;

/// Create a copy of BoostFiles
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoostFilesCopyWith<_BoostFiles> get copyWith => __$BoostFilesCopyWithImpl<_BoostFiles>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoostFilesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoostFiles&&(identical(other.manifest, manifest) || other.manifest == manifest)&&(identical(other.css, css) || other.css == css)&&(identical(other.script, script) || other.script == script));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,manifest,css,script);
}

@override
String toString() {
    return 'BoostFiles(manifest: $manifest, css: $css, script: $script)';
}


}

/// @nodoc
abstract mixin class _$BoostFilesCopyWith<$Res> implements $BoostFilesCopyWith<$Res> {
  factory _$BoostFilesCopyWith(_BoostFiles value, $Res Function(_BoostFiles) _then) = __$BoostFilesCopyWithImpl;
@override @useResult
$Res call({
 Boost manifest, String css, String script
});


@override $BoostCopyWith<$Res> get manifest;

}
/// @nodoc
class __$BoostFilesCopyWithImpl<$Res>
    implements _$BoostFilesCopyWith<$Res> {
  __$BoostFilesCopyWithImpl(this._self, this._then);

  final _BoostFiles _self;
  final $Res Function(_BoostFiles) _then;

/// Create a copy of BoostFiles
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manifest = null,Object? css = null,Object? script = null,}) {
  return _then(_BoostFiles(
manifest: null == manifest ? _self.manifest : manifest // ignore: cast_nullable_to_non_nullable
as Boost,css: null == css ? _self.css : css // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of BoostFiles
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoostCopyWith<$Res> get manifest {
  
  return $BoostCopyWith<$Res>(_self.manifest, (value) {
    return _then(_self.copyWith(manifest: value));
  });
}
}

// dart format on
