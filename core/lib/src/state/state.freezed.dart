// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$State {

 IList<Space> get spaces; IList<Tab> get favorites; IList<ArchivedTab> get archive; Settings get settings; Session get session; IMap<String, KeyCombo> get shortcuts; IList<Rule> get rules; IList<HistoryEntry> get history; ISet<String> get loaded;
/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StateCopyWith<State> get copyWith => _$StateCopyWithImpl<State>(this as State, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as State;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is State&&const DeepCollectionEquality().equals(other.spaces, _this.spaces)&&const DeepCollectionEquality().equals(other.favorites, _this.favorites)&&const DeepCollectionEquality().equals(other.archive, _this.archive)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.session, _this.session) || other.session == _this.session)&&(identical(other.shortcuts, _this.shortcuts) || other.shortcuts == _this.shortcuts)&&const DeepCollectionEquality().equals(other.rules, _this.rules)&&const DeepCollectionEquality().equals(other.history, _this.history)&&const DeepCollectionEquality().equals(other.loaded, _this.loaded));
}


@override
int get hashCode {
  final _this = this as State;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.spaces),const DeepCollectionEquality().hash(_this.favorites),const DeepCollectionEquality().hash(_this.archive),_this.settings,_this.session,_this.shortcuts,const DeepCollectionEquality().hash(_this.rules),const DeepCollectionEquality().hash(_this.history),const DeepCollectionEquality().hash(_this.loaded));
}

@override
String toString() {
  final _this = this as State;
  return 'State(spaces: ${_this.spaces}, favorites: ${_this.favorites}, archive: ${_this.archive}, settings: ${_this.settings}, session: ${_this.session}, shortcuts: ${_this.shortcuts}, rules: ${_this.rules}, history: ${_this.history}, loaded: ${_this.loaded})';
}


}

/// @nodoc
abstract mixin class $StateCopyWith<$Res>  {
  factory $StateCopyWith(State value, $Res Function(State) _then) = _$StateCopyWithImpl;
@useResult
$Res call({
 IList<Space> spaces, IList<Tab> favorites, IList<ArchivedTab> archive, Settings settings, Session session, IMap<String, KeyCombo> shortcuts, IList<Rule> rules, IList<HistoryEntry> history, ISet<String> loaded
});


$SettingsCopyWith<$Res> get settings;$SessionCopyWith<$Res> get session;

}
/// @nodoc
class _$StateCopyWithImpl<$Res>
    implements $StateCopyWith<$Res> {
  _$StateCopyWithImpl(this._self, this._then);

  final State _self;
  final $Res Function(State) _then;

/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spaces = null,Object? favorites = null,Object? archive = null,Object? settings = null,Object? session = null,Object? shortcuts = null,Object? rules = null,Object? history = null,Object? loaded = null,}) {
  return _then(State(
spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as IList<Space>,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as IList<Tab>,archive: null == archive ? _self.archive : archive // ignore: cast_nullable_to_non_nullable
as IList<ArchivedTab>,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session,shortcuts: null == shortcuts ? _self.shortcuts : shortcuts // ignore: cast_nullable_to_non_nullable
as IMap<String, KeyCombo>,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as IList<Rule>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as IList<HistoryEntry>,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as ISet<String>,
  ));
}
/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionCopyWith<$Res> get session {
  
  return $SessionCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// Adds pattern-matching-related methods to [State].
extension StatePatterns on State {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _State value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _State() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _State value)  $default,){
final _that = this;
switch (_that) {
case _State():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _State value)?  $default,){
final _that = this;
switch (_that) {
case _State() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<Space> spaces,  IList<Tab> favorites,  IList<ArchivedTab> archive,  Settings settings,  Session session,  IMap<String, KeyCombo> shortcuts,  IList<Rule> rules,  IList<HistoryEntry> history,  ISet<String> loaded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _State() when $default != null:
return $default(_that.spaces,_that.favorites,_that.archive,_that.settings,_that.session,_that.shortcuts,_that.rules,_that.history,_that.loaded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<Space> spaces,  IList<Tab> favorites,  IList<ArchivedTab> archive,  Settings settings,  Session session,  IMap<String, KeyCombo> shortcuts,  IList<Rule> rules,  IList<HistoryEntry> history,  ISet<String> loaded)  $default,) {final _that = this;
switch (_that) {
case _State():
return $default(_that.spaces,_that.favorites,_that.archive,_that.settings,_that.session,_that.shortcuts,_that.rules,_that.history,_that.loaded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<Space> spaces,  IList<Tab> favorites,  IList<ArchivedTab> archive,  Settings settings,  Session session,  IMap<String, KeyCombo> shortcuts,  IList<Rule> rules,  IList<HistoryEntry> history,  ISet<String> loaded)?  $default,) {final _that = this;
switch (_that) {
case _State() when $default != null:
return $default(_that.spaces,_that.favorites,_that.archive,_that.settings,_that.session,_that.shortcuts,_that.rules,_that.history,_that.loaded);case _:
  return null;

}
}

}

/// @nodoc


class _State extends State {
  const _State({this.spaces = const IListConst([]), this.favorites = const IListConst([]), this.archive = const IListConst([]), this.settings = Settings.standard, this.session = Session.empty, this.shortcuts = const IMapConst({}), this.rules = const IListConst([]), this.history = const IListConst([]), this.loaded = const ISetConst({})}): super._();
  

@override@JsonKey() final  IList<Space> spaces;
@override@JsonKey() final  IList<Tab> favorites;
@override@JsonKey() final  IList<ArchivedTab> archive;
@override@JsonKey() final  Settings settings;
@override@JsonKey() final  Session session;
@override@JsonKey() final  IMap<String, KeyCombo> shortcuts;
@override@JsonKey() final  IList<Rule> rules;
@override@JsonKey() final  IList<HistoryEntry> history;
@override@JsonKey() final  ISet<String> loaded;

/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StateCopyWith<_State> get copyWith => __$StateCopyWithImpl<_State>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _State&&const DeepCollectionEquality().equals(other.spaces, spaces)&&const DeepCollectionEquality().equals(other.favorites, favorites)&&const DeepCollectionEquality().equals(other.archive, archive)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.session, session) || other.session == session)&&(identical(other.shortcuts, shortcuts) || other.shortcuts == shortcuts)&&const DeepCollectionEquality().equals(other.rules, rules)&&const DeepCollectionEquality().equals(other.history, history)&&const DeepCollectionEquality().equals(other.loaded, loaded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(spaces),const DeepCollectionEquality().hash(favorites),const DeepCollectionEquality().hash(archive),settings,session,shortcuts,const DeepCollectionEquality().hash(rules),const DeepCollectionEquality().hash(history),const DeepCollectionEquality().hash(loaded));
}

@override
String toString() {
    return 'State(spaces: $spaces, favorites: $favorites, archive: $archive, settings: $settings, session: $session, shortcuts: $shortcuts, rules: $rules, history: $history, loaded: $loaded)';
}


}

/// @nodoc
abstract mixin class _$StateCopyWith<$Res> implements $StateCopyWith<$Res> {
  factory _$StateCopyWith(_State value, $Res Function(_State) _then) = __$StateCopyWithImpl;
@override @useResult
$Res call({
 IList<Space> spaces, IList<Tab> favorites, IList<ArchivedTab> archive, Settings settings, Session session, IMap<String, KeyCombo> shortcuts, IList<Rule> rules, IList<HistoryEntry> history, ISet<String> loaded
});


@override $SettingsCopyWith<$Res> get settings;@override $SessionCopyWith<$Res> get session;

}
/// @nodoc
class __$StateCopyWithImpl<$Res>
    implements _$StateCopyWith<$Res> {
  __$StateCopyWithImpl(this._self, this._then);

  final _State _self;
  final $Res Function(_State) _then;

/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spaces = null,Object? favorites = null,Object? archive = null,Object? settings = null,Object? session = null,Object? shortcuts = null,Object? rules = null,Object? history = null,Object? loaded = null,}) {
  return _then(_State(
spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as IList<Space>,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as IList<Tab>,archive: null == archive ? _self.archive : archive // ignore: cast_nullable_to_non_nullable
as IList<ArchivedTab>,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session,shortcuts: null == shortcuts ? _self.shortcuts : shortcuts // ignore: cast_nullable_to_non_nullable
as IMap<String, KeyCombo>,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as IList<Rule>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as IList<HistoryEntry>,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as ISet<String>,
  ));
}

/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of State
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionCopyWith<$Res> get session {
  
  return $SessionCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

// dart format on
