// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PreviewRequest {

 String get tabId; double get x; double get y;
/// Create a copy of PreviewRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewRequestCopyWith<PreviewRequest> get copyWith => _$PreviewRequestCopyWithImpl<PreviewRequest>(this as PreviewRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PreviewRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewRequest&&(identical(other.tabId, _this.tabId) || other.tabId == _this.tabId)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}


@override
int get hashCode {
  final _this = this as PreviewRequest;
  return Object.hash(runtimeType,_this.tabId,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as PreviewRequest;
  return 'PreviewRequest(tabId: ${_this.tabId}, x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $PreviewRequestCopyWith<$Res>  {
  factory $PreviewRequestCopyWith(PreviewRequest value, $Res Function(PreviewRequest) _then) = _$PreviewRequestCopyWithImpl;
@useResult
$Res call({
 String tabId, double x, double y
});




}
/// @nodoc
class _$PreviewRequestCopyWithImpl<$Res>
    implements $PreviewRequestCopyWith<$Res> {
  _$PreviewRequestCopyWithImpl(this._self, this._then);

  final PreviewRequest _self;
  final $Res Function(PreviewRequest) _then;

/// Create a copy of PreviewRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tabId = null,Object? x = null,Object? y = null,}) {
  return _then(PreviewRequest(
null == tabId ? _self.tabId : tabId // ignore: cast_nullable_to_non_nullable
as String,null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PreviewRequest].
extension PreviewRequestPatterns on PreviewRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreviewRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreviewRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreviewRequest value)  $default,){
final _that = this;
switch (_that) {
case _PreviewRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreviewRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PreviewRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tabId,  double x,  double y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreviewRequest() when $default != null:
return $default(_that.tabId,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tabId,  double x,  double y)  $default,) {final _that = this;
switch (_that) {
case _PreviewRequest():
return $default(_that.tabId,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tabId,  double x,  double y)?  $default,) {final _that = this;
switch (_that) {
case _PreviewRequest() when $default != null:
return $default(_that.tabId,_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc


class _PreviewRequest implements PreviewRequest {
  const _PreviewRequest(this.tabId, this.x, this.y);
  

@override final  String tabId;
@override final  double x;
@override final  double y;

/// Create a copy of PreviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreviewRequestCopyWith<_PreviewRequest> get copyWith => __$PreviewRequestCopyWithImpl<_PreviewRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreviewRequest&&(identical(other.tabId, tabId) || other.tabId == tabId)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tabId,x,y);
}

@override
String toString() {
    return 'PreviewRequest(tabId: $tabId, x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$PreviewRequestCopyWith<$Res> implements $PreviewRequestCopyWith<$Res> {
  factory _$PreviewRequestCopyWith(_PreviewRequest value, $Res Function(_PreviewRequest) _then) = __$PreviewRequestCopyWithImpl;
@override @useResult
$Res call({
 String tabId, double x, double y
});




}
/// @nodoc
class __$PreviewRequestCopyWithImpl<$Res>
    implements _$PreviewRequestCopyWith<$Res> {
  __$PreviewRequestCopyWithImpl(this._self, this._then);

  final _PreviewRequest _self;
  final $Res Function(_PreviewRequest) _then;

/// Create a copy of PreviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tabId = null,Object? x = null,Object? y = null,}) {
  return _then(_PreviewRequest(
null == tabId ? _self.tabId : tabId // ignore: cast_nullable_to_non_nullable
as String,null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$TabPreview {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TabPreview);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TabPreview()';
}


}

/// @nodoc
class $TabPreviewCopyWith<$Res>  {
$TabPreviewCopyWith(TabPreview _, $Res Function(TabPreview) __);
}


/// Adds pattern-matching-related methods to [TabPreview].
extension TabPreviewPatterns on TabPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TabPreviewNone value)?  none,TResult Function( TabPreviewShown value)?  shown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TabPreviewNone() when none != null:
return none(_that);case TabPreviewShown() when shown != null:
return shown(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TabPreviewNone value)  none,required TResult Function( TabPreviewShown value)  shown,}){
final _that = this;
switch (_that) {
case TabPreviewNone():
return none(_that);case TabPreviewShown():
return shown(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TabPreviewNone value)?  none,TResult? Function( TabPreviewShown value)?  shown,}){
final _that = this;
switch (_that) {
case TabPreviewNone() when none != null:
return none(_that);case TabPreviewShown() when shown != null:
return shown(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function( PreviewRequest at,  Uint8List png,  String title)?  shown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TabPreviewNone() when none != null:
return none();case TabPreviewShown() when shown != null:
return shown(_that.at,_that.png,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function( PreviewRequest at,  Uint8List png,  String title)  shown,}) {final _that = this;
switch (_that) {
case TabPreviewNone():
return none();case TabPreviewShown():
return shown(_that.at,_that.png,_that.title);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function( PreviewRequest at,  Uint8List png,  String title)?  shown,}) {final _that = this;
switch (_that) {
case TabPreviewNone() when none != null:
return none();case TabPreviewShown() when shown != null:
return shown(_that.at,_that.png,_that.title);case _:
  return null;

}
}

}

/// @nodoc


class TabPreviewNone implements TabPreview {
  const TabPreviewNone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TabPreviewNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TabPreview.none()';
}


}




/// @nodoc


class TabPreviewShown implements TabPreview {
  const TabPreviewShown(this.at, this.png, this.title);
  

 final  PreviewRequest at;
 final  Uint8List png;
 final  String title;

/// Create a copy of TabPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TabPreviewShownCopyWith<TabPreviewShown> get copyWith => _$TabPreviewShownCopyWithImpl<TabPreviewShown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TabPreviewShown&&(identical(other.at, at) || other.at == at)&&const DeepCollectionEquality().equals(other.png, png)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,const DeepCollectionEquality().hash(png),title);
}

@override
String toString() {
    return 'TabPreview.shown(at: $at, png: $png, title: $title)';
}


}

/// @nodoc
abstract mixin class $TabPreviewShownCopyWith<$Res> implements $TabPreviewCopyWith<$Res> {
  factory $TabPreviewShownCopyWith(TabPreviewShown value, $Res Function(TabPreviewShown) _then) = _$TabPreviewShownCopyWithImpl;
@useResult
$Res call({
 PreviewRequest at, Uint8List png, String title
});


$PreviewRequestCopyWith<$Res> get at;

}
/// @nodoc
class _$TabPreviewShownCopyWithImpl<$Res>
    implements $TabPreviewShownCopyWith<$Res> {
  _$TabPreviewShownCopyWithImpl(this._self, this._then);

  final TabPreviewShown _self;
  final $Res Function(TabPreviewShown) _then;

/// Create a copy of TabPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? at = null,Object? png = null,Object? title = null,}) {
  return _then(TabPreviewShown(
null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as PreviewRequest,null == png ? _self.png : png // ignore: cast_nullable_to_non_nullable
as Uint8List,null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of TabPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PreviewRequestCopyWith<$Res> get at {
  
  return $PreviewRequestCopyWith<$Res>(_self.at, (value) {
    return _then(_self.copyWith(at: value));
  });
}
}

// dart format on
