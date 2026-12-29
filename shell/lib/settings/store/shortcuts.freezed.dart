// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shortcuts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Binding {

 String get action; String? get key; bool get command; bool get option; bool get shift; bool get control;
/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BindingCopyWith<Binding> get copyWith => _$BindingCopyWithImpl<Binding>(this as Binding, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Binding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Binding&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.command, _this.command) || other.command == _this.command)&&(identical(other.option, _this.option) || other.option == _this.option)&&(identical(other.shift, _this.shift) || other.shift == _this.shift)&&(identical(other.control, _this.control) || other.control == _this.control));
}


@override
int get hashCode {
  final _this = this as Binding;
  return Object.hash(runtimeType,_this.action,_this.key,_this.command,_this.option,_this.shift,_this.control);
}

@override
String toString() {
  final _this = this as Binding;
  return 'Binding(action: ${_this.action}, key: ${_this.key}, command: ${_this.command}, option: ${_this.option}, shift: ${_this.shift}, control: ${_this.control})';
}


}

/// @nodoc
abstract mixin class $BindingCopyWith<$Res>  {
  factory $BindingCopyWith(Binding value, $Res Function(Binding) _then) = _$BindingCopyWithImpl;
@useResult
$Res call({
 String action, String? key, bool command, bool option, bool shift, bool control
});




}
/// @nodoc
class _$BindingCopyWithImpl<$Res>
    implements $BindingCopyWith<$Res> {
  _$BindingCopyWithImpl(this._self, this._then);

  final Binding _self;
  final $Res Function(Binding) _then;

/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? action = null,Object? key = freezed,Object? command = null,Object? option = null,Object? shift = null,Object? control = null,}) {
  return _then(Binding(
action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as bool,option: null == option ? _self.option : option // ignore: cast_nullable_to_non_nullable
as bool,shift: null == shift ? _self.shift : shift // ignore: cast_nullable_to_non_nullable
as bool,control: null == control ? _self.control : control // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Binding].
extension BindingPatterns on Binding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Binding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Binding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Binding value)  $default,){
final _that = this;
switch (_that) {
case _Binding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Binding value)?  $default,){
final _that = this;
switch (_that) {
case _Binding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String action,  String? key,  bool command,  bool option,  bool shift,  bool control)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Binding() when $default != null:
return $default(_that.action,_that.key,_that.command,_that.option,_that.shift,_that.control);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String action,  String? key,  bool command,  bool option,  bool shift,  bool control)  $default,) {final _that = this;
switch (_that) {
case _Binding():
return $default(_that.action,_that.key,_that.command,_that.option,_that.shift,_that.control);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String action,  String? key,  bool command,  bool option,  bool shift,  bool control)?  $default,) {final _that = this;
switch (_that) {
case _Binding() when $default != null:
return $default(_that.action,_that.key,_that.command,_that.option,_that.shift,_that.control);case _:
  return null;

}
}

}

/// @nodoc


class _Binding implements Binding {
  const _Binding({required this.action, this.key, this.command = false, this.option = false, this.shift = false, this.control = false});
  

@override final  String action;
@override final  String? key;
@override@JsonKey() final  bool command;
@override@JsonKey() final  bool option;
@override@JsonKey() final  bool shift;
@override@JsonKey() final  bool control;

/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BindingCopyWith<_Binding> get copyWith => __$BindingCopyWithImpl<_Binding>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Binding&&(identical(other.action, action) || other.action == action)&&(identical(other.key, key) || other.key == key)&&(identical(other.command, command) || other.command == command)&&(identical(other.option, option) || other.option == option)&&(identical(other.shift, shift) || other.shift == shift)&&(identical(other.control, control) || other.control == control));
}


@override
int get hashCode {
    return Object.hash(runtimeType,action,key,command,option,shift,control);
}

@override
String toString() {
    return 'Binding(action: $action, key: $key, command: $command, option: $option, shift: $shift, control: $control)';
}


}

/// @nodoc
abstract mixin class _$BindingCopyWith<$Res> implements $BindingCopyWith<$Res> {
  factory _$BindingCopyWith(_Binding value, $Res Function(_Binding) _then) = __$BindingCopyWithImpl;
@override @useResult
$Res call({
 String action, String? key, bool command, bool option, bool shift, bool control
});




}
/// @nodoc
class __$BindingCopyWithImpl<$Res>
    implements _$BindingCopyWith<$Res> {
  __$BindingCopyWithImpl(this._self, this._then);

  final _Binding _self;
  final $Res Function(_Binding) _then;

/// Create a copy of Binding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? action = null,Object? key = freezed,Object? command = null,Object? option = null,Object? shift = null,Object? control = null,}) {
  return _then(_Binding(
action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as bool,option: null == option ? _self.option : option // ignore: cast_nullable_to_non_nullable
as bool,shift: null == shift ? _self.shift : shift // ignore: cast_nullable_to_non_nullable
as bool,control: null == control ? _self.control : control // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
