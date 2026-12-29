// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Notice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Notice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Notice()';
}


}

/// @nodoc
class $NoticeCopyWith<$Res>  {
$NoticeCopyWith(Notice _, $Res Function(Notice) __);
}


/// Adds pattern-matching-related methods to [Notice].
extension NoticePatterns on Notice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoNotice value)?  none,TResult Function( UpdateAvailable value)?  available,TResult Function( UpdateAsking value)?  asking,TResult Function( UpdateFetching value)?  fetching,TResult Function( UpdateInstalling value)?  installing,TResult Function( UpdateFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoNotice() when none != null:
return none(_that);case UpdateAvailable() when available != null:
return available(_that);case UpdateAsking() when asking != null:
return asking(_that);case UpdateFetching() when fetching != null:
return fetching(_that);case UpdateInstalling() when installing != null:
return installing(_that);case UpdateFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoNotice value)  none,required TResult Function( UpdateAvailable value)  available,required TResult Function( UpdateAsking value)  asking,required TResult Function( UpdateFetching value)  fetching,required TResult Function( UpdateInstalling value)  installing,required TResult Function( UpdateFailed value)  failed,}){
final _that = this;
switch (_that) {
case NoNotice():
return none(_that);case UpdateAvailable():
return available(_that);case UpdateAsking():
return asking(_that);case UpdateFetching():
return fetching(_that);case UpdateInstalling():
return installing(_that);case UpdateFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoNotice value)?  none,TResult? Function( UpdateAvailable value)?  available,TResult? Function( UpdateAsking value)?  asking,TResult? Function( UpdateFetching value)?  fetching,TResult? Function( UpdateInstalling value)?  installing,TResult? Function( UpdateFailed value)?  failed,}){
final _that = this;
switch (_that) {
case NoNotice() when none != null:
return none(_that);case UpdateAvailable() when available != null:
return available(_that);case UpdateAsking() when asking != null:
return asking(_that);case UpdateFetching() when fetching != null:
return fetching(_that);case UpdateInstalling() when installing != null:
return installing(_that);case UpdateFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function()?  available,TResult Function( String loss)?  asking,TResult Function( double progress)?  fetching,TResult Function()?  installing,TResult Function( String reason)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoNotice() when none != null:
return none();case UpdateAvailable() when available != null:
return available();case UpdateAsking() when asking != null:
return asking(_that.loss);case UpdateFetching() when fetching != null:
return fetching(_that.progress);case UpdateInstalling() when installing != null:
return installing();case UpdateFailed() when failed != null:
return failed(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function()  available,required TResult Function( String loss)  asking,required TResult Function( double progress)  fetching,required TResult Function()  installing,required TResult Function( String reason)  failed,}) {final _that = this;
switch (_that) {
case NoNotice():
return none();case UpdateAvailable():
return available();case UpdateAsking():
return asking(_that.loss);case UpdateFetching():
return fetching(_that.progress);case UpdateInstalling():
return installing();case UpdateFailed():
return failed(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function()?  available,TResult? Function( String loss)?  asking,TResult? Function( double progress)?  fetching,TResult? Function()?  installing,TResult? Function( String reason)?  failed,}) {final _that = this;
switch (_that) {
case NoNotice() when none != null:
return none();case UpdateAvailable() when available != null:
return available();case UpdateAsking() when asking != null:
return asking(_that.loss);case UpdateFetching() when fetching != null:
return fetching(_that.progress);case UpdateInstalling() when installing != null:
return installing();case UpdateFailed() when failed != null:
return failed(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class NoNotice implements Notice {
  const NoNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Notice.none()';
}


}




/// @nodoc


class UpdateAvailable implements Notice {
  const UpdateAvailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateAvailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Notice.available()';
}


}




/// @nodoc


class UpdateAsking implements Notice {
  const UpdateAsking({required this.loss});
  

 final  String loss;

/// Create a copy of Notice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateAskingCopyWith<UpdateAsking> get copyWith => _$UpdateAskingCopyWithImpl<UpdateAsking>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateAsking&&(identical(other.loss, loss) || other.loss == loss));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loss);
}

@override
String toString() {
    return 'Notice.asking(loss: $loss)';
}


}

/// @nodoc
abstract mixin class $UpdateAskingCopyWith<$Res> implements $NoticeCopyWith<$Res> {
  factory $UpdateAskingCopyWith(UpdateAsking value, $Res Function(UpdateAsking) _then) = _$UpdateAskingCopyWithImpl;
@useResult
$Res call({
 String loss
});




}
/// @nodoc
class _$UpdateAskingCopyWithImpl<$Res>
    implements $UpdateAskingCopyWith<$Res> {
  _$UpdateAskingCopyWithImpl(this._self, this._then);

  final UpdateAsking _self;
  final $Res Function(UpdateAsking) _then;

/// Create a copy of Notice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? loss = null,}) {
  return _then(UpdateAsking(
loss: null == loss ? _self.loss : loss // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UpdateFetching implements Notice {
  const UpdateFetching({required this.progress});
  

 final  double progress;

/// Create a copy of Notice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateFetchingCopyWith<UpdateFetching> get copyWith => _$UpdateFetchingCopyWithImpl<UpdateFetching>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateFetching&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,progress);
}

@override
String toString() {
    return 'Notice.fetching(progress: $progress)';
}


}

/// @nodoc
abstract mixin class $UpdateFetchingCopyWith<$Res> implements $NoticeCopyWith<$Res> {
  factory $UpdateFetchingCopyWith(UpdateFetching value, $Res Function(UpdateFetching) _then) = _$UpdateFetchingCopyWithImpl;
@useResult
$Res call({
 double progress
});




}
/// @nodoc
class _$UpdateFetchingCopyWithImpl<$Res>
    implements $UpdateFetchingCopyWith<$Res> {
  _$UpdateFetchingCopyWithImpl(this._self, this._then);

  final UpdateFetching _self;
  final $Res Function(UpdateFetching) _then;

/// Create a copy of Notice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? progress = null,}) {
  return _then(UpdateFetching(
progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class UpdateInstalling implements Notice {
  const UpdateInstalling();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateInstalling);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Notice.installing()';
}


}




/// @nodoc


class UpdateFailed implements Notice {
  const UpdateFailed({required this.reason});
  

 final  String reason;

/// Create a copy of Notice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateFailedCopyWith<UpdateFailed> get copyWith => _$UpdateFailedCopyWithImpl<UpdateFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateFailed&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'Notice.failed(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $UpdateFailedCopyWith<$Res> implements $NoticeCopyWith<$Res> {
  factory $UpdateFailedCopyWith(UpdateFailed value, $Res Function(UpdateFailed) _then) = _$UpdateFailedCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$UpdateFailedCopyWithImpl<$Res>
    implements $UpdateFailedCopyWith<$Res> {
  _$UpdateFailedCopyWithImpl(this._self, this._then);

  final UpdateFailed _self;
  final $Res Function(UpdateFailed) _then;

/// Create a copy of Notice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(UpdateFailed(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
