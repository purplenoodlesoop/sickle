// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'consent.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Consent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Consent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Consent()';
}


}

/// @nodoc
class $ConsentCopyWith<$Res>  {
$ConsentCopyWith(Consent _, $Res Function(Consent) __);
}


/// Adds pattern-matching-related methods to [Consent].
extension ConsentPatterns on Consent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoConsent value)?  none,TResult Function( ConsentAsked value)?  asked,TResult Function( ConsentGiven value)?  given,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoConsent() when none != null:
return none(_that);case ConsentAsked() when asked != null:
return asked(_that);case ConsentGiven() when given != null:
return given(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoConsent value)  none,required TResult Function( ConsentAsked value)  asked,required TResult Function( ConsentGiven value)  given,}){
final _that = this;
switch (_that) {
case NoConsent():
return none(_that);case ConsentAsked():
return asked(_that);case ConsentGiven():
return given(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoConsent value)?  none,TResult? Function( ConsentAsked value)?  asked,TResult? Function( ConsentGiven value)?  given,}){
final _that = this;
switch (_that) {
case NoConsent() when none != null:
return none(_that);case ConsentAsked() when asked != null:
return asked(_that);case ConsentGiven() when given != null:
return given(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function( Standing standing)?  asked,TResult Function( Standing standing)?  given,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoConsent() when none != null:
return none();case ConsentAsked() when asked != null:
return asked(_that.standing);case ConsentGiven() when given != null:
return given(_that.standing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function( Standing standing)  asked,required TResult Function( Standing standing)  given,}) {final _that = this;
switch (_that) {
case NoConsent():
return none();case ConsentAsked():
return asked(_that.standing);case ConsentGiven():
return given(_that.standing);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function( Standing standing)?  asked,TResult? Function( Standing standing)?  given,}) {final _that = this;
switch (_that) {
case NoConsent() when none != null:
return none();case ConsentAsked() when asked != null:
return asked(_that.standing);case ConsentGiven() when given != null:
return given(_that.standing);case _:
  return null;

}
}

}

/// @nodoc


class NoConsent implements Consent {
  const NoConsent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoConsent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Consent.none()';
}


}




/// @nodoc


class ConsentAsked implements Consent {
  const ConsentAsked(this.standing);
  

 final  Standing standing;

/// Create a copy of Consent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConsentAskedCopyWith<ConsentAsked> get copyWith => _$ConsentAskedCopyWithImpl<ConsentAsked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConsentAsked&&(identical(other.standing, standing) || other.standing == standing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,standing);
}

@override
String toString() {
    return 'Consent.asked(standing: $standing)';
}


}

/// @nodoc
abstract mixin class $ConsentAskedCopyWith<$Res> implements $ConsentCopyWith<$Res> {
  factory $ConsentAskedCopyWith(ConsentAsked value, $Res Function(ConsentAsked) _then) = _$ConsentAskedCopyWithImpl;
@useResult
$Res call({
 Standing standing
});


$StandingCopyWith<$Res> get standing;

}
/// @nodoc
class _$ConsentAskedCopyWithImpl<$Res>
    implements $ConsentAskedCopyWith<$Res> {
  _$ConsentAskedCopyWithImpl(this._self, this._then);

  final ConsentAsked _self;
  final $Res Function(ConsentAsked) _then;

/// Create a copy of Consent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? standing = null,}) {
  return _then(ConsentAsked(
null == standing ? _self.standing : standing // ignore: cast_nullable_to_non_nullable
as Standing,
  ));
}

/// Create a copy of Consent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StandingCopyWith<$Res> get standing {
  
  return $StandingCopyWith<$Res>(_self.standing, (value) {
    return _then(_self.copyWith(standing: value));
  });
}
}

/// @nodoc


class ConsentGiven implements Consent {
  const ConsentGiven(this.standing);
  

 final  Standing standing;

/// Create a copy of Consent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConsentGivenCopyWith<ConsentGiven> get copyWith => _$ConsentGivenCopyWithImpl<ConsentGiven>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConsentGiven&&(identical(other.standing, standing) || other.standing == standing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,standing);
}

@override
String toString() {
    return 'Consent.given(standing: $standing)';
}


}

/// @nodoc
abstract mixin class $ConsentGivenCopyWith<$Res> implements $ConsentCopyWith<$Res> {
  factory $ConsentGivenCopyWith(ConsentGiven value, $Res Function(ConsentGiven) _then) = _$ConsentGivenCopyWithImpl;
@useResult
$Res call({
 Standing standing
});


$StandingCopyWith<$Res> get standing;

}
/// @nodoc
class _$ConsentGivenCopyWithImpl<$Res>
    implements $ConsentGivenCopyWith<$Res> {
  _$ConsentGivenCopyWithImpl(this._self, this._then);

  final ConsentGiven _self;
  final $Res Function(ConsentGiven) _then;

/// Create a copy of Consent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? standing = null,}) {
  return _then(ConsentGiven(
null == standing ? _self.standing : standing // ignore: cast_nullable_to_non_nullable
as Standing,
  ));
}

/// Create a copy of Consent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StandingCopyWith<$Res> get standing {
  
  return $StandingCopyWith<$Res>(_self.standing, (value) {
    return _then(_self.copyWith(standing: value));
  });
}
}

// dart format on
