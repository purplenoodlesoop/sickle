// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncProfile {

 String get server; String get key; String get device; String get seed; String get name; Replica get replica; int get compacted;
/// Create a copy of SyncProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncProfileCopyWith<SyncProfile> get copyWith => _$SyncProfileCopyWithImpl<SyncProfile>(this as SyncProfile, _$identity);

  /// Serializes this SyncProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncProfile&&(identical(other.server, _this.server) || other.server == _this.server)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.device, _this.device) || other.device == _this.device)&&(identical(other.seed, _this.seed) || other.seed == _this.seed)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.replica, _this.replica) || other.replica == _this.replica)&&(identical(other.compacted, _this.compacted) || other.compacted == _this.compacted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncProfile;
  return Object.hash(runtimeType,_this.server,_this.key,_this.device,_this.seed,_this.name,_this.replica,_this.compacted);
}

@override
String toString() {
  final _this = this as SyncProfile;
  return 'SyncProfile(server: ${_this.server}, key: ${_this.key}, device: ${_this.device}, seed: ${_this.seed}, name: ${_this.name}, replica: ${_this.replica}, compacted: ${_this.compacted})';
}


}

/// @nodoc
abstract mixin class $SyncProfileCopyWith<$Res>  {
  factory $SyncProfileCopyWith(SyncProfile value, $Res Function(SyncProfile) _then) = _$SyncProfileCopyWithImpl;
@useResult
$Res call({
 String server, String key, String device, String seed, String name, Replica replica, int compacted
});


$ReplicaCopyWith<$Res> get replica;

}
/// @nodoc
class _$SyncProfileCopyWithImpl<$Res>
    implements $SyncProfileCopyWith<$Res> {
  _$SyncProfileCopyWithImpl(this._self, this._then);

  final SyncProfile _self;
  final $Res Function(SyncProfile) _then;

/// Create a copy of SyncProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? server = null,Object? key = null,Object? device = null,Object? seed = null,Object? name = null,Object? replica = null,Object? compacted = null,}) {
  return _then(SyncProfile(
server: null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as String,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,replica: null == replica ? _self.replica : replica // ignore: cast_nullable_to_non_nullable
as Replica,compacted: null == compacted ? _self.compacted : compacted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of SyncProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReplicaCopyWith<$Res> get replica {
  
  return $ReplicaCopyWith<$Res>(_self.replica, (value) {
    return _then(_self.copyWith(replica: value));
  });
}
}


/// Adds pattern-matching-related methods to [SyncProfile].
extension SyncProfilePatterns on SyncProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncProfile value)  $default,){
final _that = this;
switch (_that) {
case _SyncProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncProfile value)?  $default,){
final _that = this;
switch (_that) {
case _SyncProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String server,  String key,  String device,  String seed,  String name,  Replica replica,  int compacted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncProfile() when $default != null:
return $default(_that.server,_that.key,_that.device,_that.seed,_that.name,_that.replica,_that.compacted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String server,  String key,  String device,  String seed,  String name,  Replica replica,  int compacted)  $default,) {final _that = this;
switch (_that) {
case _SyncProfile():
return $default(_that.server,_that.key,_that.device,_that.seed,_that.name,_that.replica,_that.compacted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String server,  String key,  String device,  String seed,  String name,  Replica replica,  int compacted)?  $default,) {final _that = this;
switch (_that) {
case _SyncProfile() when $default != null:
return $default(_that.server,_that.key,_that.device,_that.seed,_that.name,_that.replica,_that.compacted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncProfile implements SyncProfile {
  const _SyncProfile({required this.server, required this.key, required this.device, required this.seed, required this.name, this.replica = Replica.empty, this.compacted = 0});
  factory _SyncProfile.fromJson(Map<String, dynamic> json) => _$SyncProfileFromJson(json);

@override final  String server;
@override final  String key;
@override final  String device;
@override final  String seed;
@override final  String name;
@override@JsonKey() final  Replica replica;
@override@JsonKey() final  int compacted;

/// Create a copy of SyncProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncProfileCopyWith<_SyncProfile> get copyWith => __$SyncProfileCopyWithImpl<_SyncProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncProfile&&(identical(other.server, server) || other.server == server)&&(identical(other.key, key) || other.key == key)&&(identical(other.device, device) || other.device == device)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.name, name) || other.name == name)&&(identical(other.replica, replica) || other.replica == replica)&&(identical(other.compacted, compacted) || other.compacted == compacted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,server,key,device,seed,name,replica,compacted);
}

@override
String toString() {
    return 'SyncProfile(server: $server, key: $key, device: $device, seed: $seed, name: $name, replica: $replica, compacted: $compacted)';
}


}

/// @nodoc
abstract mixin class _$SyncProfileCopyWith<$Res> implements $SyncProfileCopyWith<$Res> {
  factory _$SyncProfileCopyWith(_SyncProfile value, $Res Function(_SyncProfile) _then) = __$SyncProfileCopyWithImpl;
@override @useResult
$Res call({
 String server, String key, String device, String seed, String name, Replica replica, int compacted
});


@override $ReplicaCopyWith<$Res> get replica;

}
/// @nodoc
class __$SyncProfileCopyWithImpl<$Res>
    implements _$SyncProfileCopyWith<$Res> {
  __$SyncProfileCopyWithImpl(this._self, this._then);

  final _SyncProfile _self;
  final $Res Function(_SyncProfile) _then;

/// Create a copy of SyncProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? server = null,Object? key = null,Object? device = null,Object? seed = null,Object? name = null,Object? replica = null,Object? compacted = null,}) {
  return _then(_SyncProfile(
server: null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as String,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,replica: null == replica ? _self.replica : replica // ignore: cast_nullable_to_non_nullable
as Replica,compacted: null == compacted ? _self.compacted : compacted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of SyncProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReplicaCopyWith<$Res> get replica {
  
  return $ReplicaCopyWith<$Res>(_self.replica, (value) {
    return _then(_self.copyWith(replica: value));
  });
}
}

/// @nodoc
mixin _$Peer {

 String get id; String get name; DateTime get lastSeen; bool get me;
/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeerCopyWith<Peer> get copyWith => _$PeerCopyWithImpl<Peer>(this as Peer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Peer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Peer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lastSeen, _this.lastSeen) || other.lastSeen == _this.lastSeen)&&(identical(other.me, _this.me) || other.me == _this.me));
}


@override
int get hashCode {
  final _this = this as Peer;
  return Object.hash(runtimeType,_this.id,_this.name,_this.lastSeen,_this.me);
}

@override
String toString() {
  final _this = this as Peer;
  return 'Peer(id: ${_this.id}, name: ${_this.name}, lastSeen: ${_this.lastSeen}, me: ${_this.me})';
}


}

/// @nodoc
abstract mixin class $PeerCopyWith<$Res>  {
  factory $PeerCopyWith(Peer value, $Res Function(Peer) _then) = _$PeerCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime lastSeen, bool me
});




}
/// @nodoc
class _$PeerCopyWithImpl<$Res>
    implements $PeerCopyWith<$Res> {
  _$PeerCopyWithImpl(this._self, this._then);

  final Peer _self;
  final $Res Function(Peer) _then;

/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? lastSeen = null,Object? me = null,}) {
  return _then(Peer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lastSeen: null == lastSeen ? _self.lastSeen : lastSeen // ignore: cast_nullable_to_non_nullable
as DateTime,me: null == me ? _self.me : me // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Peer].
extension PeerPatterns on Peer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Peer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Peer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Peer value)  $default,){
final _that = this;
switch (_that) {
case _Peer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Peer value)?  $default,){
final _that = this;
switch (_that) {
case _Peer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime lastSeen,  bool me)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Peer() when $default != null:
return $default(_that.id,_that.name,_that.lastSeen,_that.me);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime lastSeen,  bool me)  $default,) {final _that = this;
switch (_that) {
case _Peer():
return $default(_that.id,_that.name,_that.lastSeen,_that.me);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime lastSeen,  bool me)?  $default,) {final _that = this;
switch (_that) {
case _Peer() when $default != null:
return $default(_that.id,_that.name,_that.lastSeen,_that.me);case _:
  return null;

}
}

}

/// @nodoc


class _Peer implements Peer {
  const _Peer({required this.id, required this.name, required this.lastSeen, required this.me});
  

@override final  String id;
@override final  String name;
@override final  DateTime lastSeen;
@override final  bool me;

/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeerCopyWith<_Peer> get copyWith => __$PeerCopyWithImpl<_Peer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Peer&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.lastSeen, lastSeen) || other.lastSeen == lastSeen)&&(identical(other.me, me) || other.me == me));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,lastSeen,me);
}

@override
String toString() {
    return 'Peer(id: $id, name: $name, lastSeen: $lastSeen, me: $me)';
}


}

/// @nodoc
abstract mixin class _$PeerCopyWith<$Res> implements $PeerCopyWith<$Res> {
  factory _$PeerCopyWith(_Peer value, $Res Function(_Peer) _then) = __$PeerCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime lastSeen, bool me
});




}
/// @nodoc
class __$PeerCopyWithImpl<$Res>
    implements _$PeerCopyWith<$Res> {
  __$PeerCopyWithImpl(this._self, this._then);

  final _Peer _self;
  final $Res Function(_Peer) _then;

/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? lastSeen = null,Object? me = null,}) {
  return _then(_Peer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lastSeen: null == lastSeen ? _self.lastSeen : lastSeen // ignore: cast_nullable_to_non_nullable
as DateTime,me: null == me ? _self.me : me // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SyncStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncStatus()';
}


}

/// @nodoc
class $SyncStatusCopyWith<$Res>  {
$SyncStatusCopyWith(SyncStatus _, $Res Function(SyncStatus) __);
}


/// Adds pattern-matching-related methods to [SyncStatus].
extension SyncStatusPatterns on SyncStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncOff value)?  off,TResult Function( SyncWorking value)?  working,TResult Function( SyncLive value)?  live,TResult Function( SyncFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncOff() when off != null:
return off(_that);case SyncWorking() when working != null:
return working(_that);case SyncLive() when live != null:
return live(_that);case SyncFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncOff value)  off,required TResult Function( SyncWorking value)  working,required TResult Function( SyncLive value)  live,required TResult Function( SyncFailed value)  failed,}){
final _that = this;
switch (_that) {
case SyncOff():
return off(_that);case SyncWorking():
return working(_that);case SyncLive():
return live(_that);case SyncFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncOff value)?  off,TResult? Function( SyncWorking value)?  working,TResult? Function( SyncLive value)?  live,TResult? Function( SyncFailed value)?  failed,}){
final _that = this;
switch (_that) {
case SyncOff() when off != null:
return off(_that);case SyncWorking() when working != null:
return working(_that);case SyncLive() when live != null:
return live(_that);case SyncFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? note)?  off,TResult Function( String server)?  working,TResult Function( String server,  IList<Peer> peers)?  live,TResult Function( String server,  String problem)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncOff() when off != null:
return off(_that.note);case SyncWorking() when working != null:
return working(_that.server);case SyncLive() when live != null:
return live(_that.server,_that.peers);case SyncFailed() when failed != null:
return failed(_that.server,_that.problem);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? note)  off,required TResult Function( String server)  working,required TResult Function( String server,  IList<Peer> peers)  live,required TResult Function( String server,  String problem)  failed,}) {final _that = this;
switch (_that) {
case SyncOff():
return off(_that.note);case SyncWorking():
return working(_that.server);case SyncLive():
return live(_that.server,_that.peers);case SyncFailed():
return failed(_that.server,_that.problem);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? note)?  off,TResult? Function( String server)?  working,TResult? Function( String server,  IList<Peer> peers)?  live,TResult? Function( String server,  String problem)?  failed,}) {final _that = this;
switch (_that) {
case SyncOff() when off != null:
return off(_that.note);case SyncWorking() when working != null:
return working(_that.server);case SyncLive() when live != null:
return live(_that.server,_that.peers);case SyncFailed() when failed != null:
return failed(_that.server,_that.problem);case _:
  return null;

}
}

}

/// @nodoc


class SyncOff implements SyncStatus {
  const SyncOff({this.note});
  

 final  String? note;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncOffCopyWith<SyncOff> get copyWith => _$SyncOffCopyWithImpl<SyncOff>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncOff&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,note);
}

@override
String toString() {
    return 'SyncStatus.off(note: $note)';
}


}

/// @nodoc
abstract mixin class $SyncOffCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncOffCopyWith(SyncOff value, $Res Function(SyncOff) _then) = _$SyncOffCopyWithImpl;
@useResult
$Res call({
 String? note
});




}
/// @nodoc
class _$SyncOffCopyWithImpl<$Res>
    implements $SyncOffCopyWith<$Res> {
  _$SyncOffCopyWithImpl(this._self, this._then);

  final SyncOff _self;
  final $Res Function(SyncOff) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? note = freezed,}) {
  return _then(SyncOff(
note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class SyncWorking implements SyncStatus {
  const SyncWorking(this.server);
  

 final  String server;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncWorkingCopyWith<SyncWorking> get copyWith => _$SyncWorkingCopyWithImpl<SyncWorking>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncWorking&&(identical(other.server, server) || other.server == server));
}


@override
int get hashCode {
    return Object.hash(runtimeType,server);
}

@override
String toString() {
    return 'SyncStatus.working(server: $server)';
}


}

/// @nodoc
abstract mixin class $SyncWorkingCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncWorkingCopyWith(SyncWorking value, $Res Function(SyncWorking) _then) = _$SyncWorkingCopyWithImpl;
@useResult
$Res call({
 String server
});




}
/// @nodoc
class _$SyncWorkingCopyWithImpl<$Res>
    implements $SyncWorkingCopyWith<$Res> {
  _$SyncWorkingCopyWithImpl(this._self, this._then);

  final SyncWorking _self;
  final $Res Function(SyncWorking) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? server = null,}) {
  return _then(SyncWorking(
null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SyncLive implements SyncStatus {
  const SyncLive(this.server, this.peers);
  

 final  String server;
 final  IList<Peer> peers;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncLiveCopyWith<SyncLive> get copyWith => _$SyncLiveCopyWithImpl<SyncLive>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncLive&&(identical(other.server, server) || other.server == server)&&const DeepCollectionEquality().equals(other.peers, peers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,server,const DeepCollectionEquality().hash(peers));
}

@override
String toString() {
    return 'SyncStatus.live(server: $server, peers: $peers)';
}


}

/// @nodoc
abstract mixin class $SyncLiveCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncLiveCopyWith(SyncLive value, $Res Function(SyncLive) _then) = _$SyncLiveCopyWithImpl;
@useResult
$Res call({
 String server, IList<Peer> peers
});




}
/// @nodoc
class _$SyncLiveCopyWithImpl<$Res>
    implements $SyncLiveCopyWith<$Res> {
  _$SyncLiveCopyWithImpl(this._self, this._then);

  final SyncLive _self;
  final $Res Function(SyncLive) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? server = null,Object? peers = null,}) {
  return _then(SyncLive(
null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,null == peers ? _self.peers : peers // ignore: cast_nullable_to_non_nullable
as IList<Peer>,
  ));
}


}

/// @nodoc


class SyncFailed implements SyncStatus {
  const SyncFailed(this.server, this.problem);
  

 final  String server;
 final  String problem;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncFailedCopyWith<SyncFailed> get copyWith => _$SyncFailedCopyWithImpl<SyncFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncFailed&&(identical(other.server, server) || other.server == server)&&(identical(other.problem, problem) || other.problem == problem));
}


@override
int get hashCode {
    return Object.hash(runtimeType,server,problem);
}

@override
String toString() {
    return 'SyncStatus.failed(server: $server, problem: $problem)';
}


}

/// @nodoc
abstract mixin class $SyncFailedCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncFailedCopyWith(SyncFailed value, $Res Function(SyncFailed) _then) = _$SyncFailedCopyWithImpl;
@useResult
$Res call({
 String server, String problem
});




}
/// @nodoc
class _$SyncFailedCopyWithImpl<$Res>
    implements $SyncFailedCopyWith<$Res> {
  _$SyncFailedCopyWithImpl(this._self, this._then);

  final SyncFailed _self;
  final $Res Function(SyncFailed) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? server = null,Object? problem = null,}) {
  return _then(SyncFailed(
null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,null == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$LinkOffer {

 String get pin; String get code; DateTime get expires;
/// Create a copy of LinkOffer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkOfferCopyWith<LinkOffer> get copyWith => _$LinkOfferCopyWithImpl<LinkOffer>(this as LinkOffer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LinkOffer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkOffer&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.expires, _this.expires) || other.expires == _this.expires));
}


@override
int get hashCode {
  final _this = this as LinkOffer;
  return Object.hash(runtimeType,_this.pin,_this.code,_this.expires);
}

@override
String toString() {
  final _this = this as LinkOffer;
  return 'LinkOffer(pin: ${_this.pin}, code: ${_this.code}, expires: ${_this.expires})';
}


}

/// @nodoc
abstract mixin class $LinkOfferCopyWith<$Res>  {
  factory $LinkOfferCopyWith(LinkOffer value, $Res Function(LinkOffer) _then) = _$LinkOfferCopyWithImpl;
@useResult
$Res call({
 String pin, String code, DateTime expires
});




}
/// @nodoc
class _$LinkOfferCopyWithImpl<$Res>
    implements $LinkOfferCopyWith<$Res> {
  _$LinkOfferCopyWithImpl(this._self, this._then);

  final LinkOffer _self;
  final $Res Function(LinkOffer) _then;

/// Create a copy of LinkOffer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pin = null,Object? code = null,Object? expires = null,}) {
  return _then(LinkOffer(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,expires: null == expires ? _self.expires : expires // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkOffer].
extension LinkOfferPatterns on LinkOffer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkOffer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkOffer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkOffer value)  $default,){
final _that = this;
switch (_that) {
case _LinkOffer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkOffer value)?  $default,){
final _that = this;
switch (_that) {
case _LinkOffer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pin,  String code,  DateTime expires)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkOffer() when $default != null:
return $default(_that.pin,_that.code,_that.expires);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pin,  String code,  DateTime expires)  $default,) {final _that = this;
switch (_that) {
case _LinkOffer():
return $default(_that.pin,_that.code,_that.expires);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pin,  String code,  DateTime expires)?  $default,) {final _that = this;
switch (_that) {
case _LinkOffer() when $default != null:
return $default(_that.pin,_that.code,_that.expires);case _:
  return null;

}
}

}

/// @nodoc


class _LinkOffer implements LinkOffer {
  const _LinkOffer({required this.pin, required this.code, required this.expires});
  

@override final  String pin;
@override final  String code;
@override final  DateTime expires;

/// Create a copy of LinkOffer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkOfferCopyWith<_LinkOffer> get copyWith => __$LinkOfferCopyWithImpl<_LinkOffer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkOffer&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.code, code) || other.code == code)&&(identical(other.expires, expires) || other.expires == expires));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pin,code,expires);
}

@override
String toString() {
    return 'LinkOffer(pin: $pin, code: $code, expires: $expires)';
}


}

/// @nodoc
abstract mixin class _$LinkOfferCopyWith<$Res> implements $LinkOfferCopyWith<$Res> {
  factory _$LinkOfferCopyWith(_LinkOffer value, $Res Function(_LinkOffer) _then) = __$LinkOfferCopyWithImpl;
@override @useResult
$Res call({
 String pin, String code, DateTime expires
});




}
/// @nodoc
class __$LinkOfferCopyWithImpl<$Res>
    implements _$LinkOfferCopyWith<$Res> {
  __$LinkOfferCopyWithImpl(this._self, this._then);

  final _LinkOffer _self;
  final $Res Function(_LinkOffer) _then;

/// Create a copy of LinkOffer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pin = null,Object? code = null,Object? expires = null,}) {
  return _then(_LinkOffer(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,expires: null == expires ? _self.expires : expires // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$LinkCode {

 Uri get server; String get key;
/// Create a copy of LinkCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkCodeCopyWith<LinkCode> get copyWith => _$LinkCodeCopyWithImpl<LinkCode>(this as LinkCode, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LinkCode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkCode&&(identical(other.server, _this.server) || other.server == _this.server)&&(identical(other.key, _this.key) || other.key == _this.key));
}


@override
int get hashCode {
  final _this = this as LinkCode;
  return Object.hash(runtimeType,_this.server,_this.key);
}

@override
String toString() {
  final _this = this as LinkCode;
  return 'LinkCode(server: ${_this.server}, key: ${_this.key})';
}


}

/// @nodoc
abstract mixin class $LinkCodeCopyWith<$Res>  {
  factory $LinkCodeCopyWith(LinkCode value, $Res Function(LinkCode) _then) = _$LinkCodeCopyWithImpl;
@useResult
$Res call({
 Uri server, String key
});




}
/// @nodoc
class _$LinkCodeCopyWithImpl<$Res>
    implements $LinkCodeCopyWith<$Res> {
  _$LinkCodeCopyWithImpl(this._self, this._then);

  final LinkCode _self;
  final $Res Function(LinkCode) _then;

/// Create a copy of LinkCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? server = null,Object? key = null,}) {
  return _then(LinkCode(
server: null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as Uri,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkCode].
extension LinkCodePatterns on LinkCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkCode value)  $default,){
final _that = this;
switch (_that) {
case _LinkCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkCode value)?  $default,){
final _that = this;
switch (_that) {
case _LinkCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri server,  String key)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkCode() when $default != null:
return $default(_that.server,_that.key);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri server,  String key)  $default,) {final _that = this;
switch (_that) {
case _LinkCode():
return $default(_that.server,_that.key);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri server,  String key)?  $default,) {final _that = this;
switch (_that) {
case _LinkCode() when $default != null:
return $default(_that.server,_that.key);case _:
  return null;

}
}

}

/// @nodoc


class _LinkCode extends LinkCode {
  const _LinkCode({required this.server, required this.key}): super._();
  

@override final  Uri server;
@override final  String key;

/// Create a copy of LinkCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkCodeCopyWith<_LinkCode> get copyWith => __$LinkCodeCopyWithImpl<_LinkCode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkCode&&(identical(other.server, server) || other.server == server)&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode {
    return Object.hash(runtimeType,server,key);
}

@override
String toString() {
    return 'LinkCode(server: $server, key: $key)';
}


}

/// @nodoc
abstract mixin class _$LinkCodeCopyWith<$Res> implements $LinkCodeCopyWith<$Res> {
  factory _$LinkCodeCopyWith(_LinkCode value, $Res Function(_LinkCode) _then) = __$LinkCodeCopyWithImpl;
@override @useResult
$Res call({
 Uri server, String key
});




}
/// @nodoc
class __$LinkCodeCopyWithImpl<$Res>
    implements _$LinkCodeCopyWith<$Res> {
  __$LinkCodeCopyWithImpl(this._self, this._then);

  final _LinkCode _self;
  final $Res Function(_LinkCode) _then;

/// Create a copy of LinkCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? server = null,Object? key = null,}) {
  return _then(_LinkCode(
server: null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as Uri,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
