// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'engine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Replica {

 Ledger get confirmed; IList<Change> get pending; int get sent;
/// Create a copy of Replica
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplicaCopyWith<Replica> get copyWith => _$ReplicaCopyWithImpl<Replica>(this as Replica, _$identity);

  /// Serializes this Replica to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Replica;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Replica&&(identical(other.confirmed, _this.confirmed) || other.confirmed == _this.confirmed)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.sent, _this.sent) || other.sent == _this.sent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Replica;
  return Object.hash(runtimeType,_this.confirmed,const DeepCollectionEquality().hash(_this.pending),_this.sent);
}

@override
String toString() {
  final _this = this as Replica;
  return 'Replica(confirmed: ${_this.confirmed}, pending: ${_this.pending}, sent: ${_this.sent})';
}


}

/// @nodoc
abstract mixin class $ReplicaCopyWith<$Res>  {
  factory $ReplicaCopyWith(Replica value, $Res Function(Replica) _then) = _$ReplicaCopyWithImpl;
@useResult
$Res call({
 Ledger confirmed, IList<Change> pending, int sent
});


$LedgerCopyWith<$Res> get confirmed;

}
/// @nodoc
class _$ReplicaCopyWithImpl<$Res>
    implements $ReplicaCopyWith<$Res> {
  _$ReplicaCopyWithImpl(this._self, this._then);

  final Replica _self;
  final $Res Function(Replica) _then;

/// Create a copy of Replica
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? confirmed = null,Object? pending = null,Object? sent = null,}) {
  return _then(Replica(
confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as Ledger,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as IList<Change>,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Replica
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LedgerCopyWith<$Res> get confirmed {
  
  return $LedgerCopyWith<$Res>(_self.confirmed, (value) {
    return _then(_self.copyWith(confirmed: value));
  });
}
}


/// Adds pattern-matching-related methods to [Replica].
extension ReplicaPatterns on Replica {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Replica value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Replica() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Replica value)  $default,){
final _that = this;
switch (_that) {
case _Replica():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Replica value)?  $default,){
final _that = this;
switch (_that) {
case _Replica() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Ledger confirmed,  IList<Change> pending,  int sent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Replica() when $default != null:
return $default(_that.confirmed,_that.pending,_that.sent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Ledger confirmed,  IList<Change> pending,  int sent)  $default,) {final _that = this;
switch (_that) {
case _Replica():
return $default(_that.confirmed,_that.pending,_that.sent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Ledger confirmed,  IList<Change> pending,  int sent)?  $default,) {final _that = this;
switch (_that) {
case _Replica() when $default != null:
return $default(_that.confirmed,_that.pending,_that.sent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Replica extends Replica {
  const _Replica({this.confirmed = Ledger.empty, this.pending = const IListConst([]), this.sent = 0}): super._();
  factory _Replica.fromJson(Map<String, dynamic> json) => _$ReplicaFromJson(json);

@override@JsonKey() final  Ledger confirmed;
@override@JsonKey() final  IList<Change> pending;
@override@JsonKey() final  int sent;

/// Create a copy of Replica
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReplicaCopyWith<_Replica> get copyWith => __$ReplicaCopyWithImpl<_Replica>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReplicaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Replica&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed)&&const DeepCollectionEquality().equals(other.pending, pending)&&(identical(other.sent, sent) || other.sent == sent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,confirmed,const DeepCollectionEquality().hash(pending),sent);
}

@override
String toString() {
    return 'Replica(confirmed: $confirmed, pending: $pending, sent: $sent)';
}


}

/// @nodoc
abstract mixin class _$ReplicaCopyWith<$Res> implements $ReplicaCopyWith<$Res> {
  factory _$ReplicaCopyWith(_Replica value, $Res Function(_Replica) _then) = __$ReplicaCopyWithImpl;
@override @useResult
$Res call({
 Ledger confirmed, IList<Change> pending, int sent
});


@override $LedgerCopyWith<$Res> get confirmed;

}
/// @nodoc
class __$ReplicaCopyWithImpl<$Res>
    implements _$ReplicaCopyWith<$Res> {
  __$ReplicaCopyWithImpl(this._self, this._then);

  final _Replica _self;
  final $Res Function(_Replica) _then;

/// Create a copy of Replica
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? confirmed = null,Object? pending = null,Object? sent = null,}) {
  return _then(_Replica(
confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as Ledger,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as IList<Change>,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Replica
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LedgerCopyWith<$Res> get confirmed {
  
  return $LedgerCopyWith<$Res>(_self.confirmed, (value) {
    return _then(_self.copyWith(confirmed: value));
  });
}
}

// dart format on
