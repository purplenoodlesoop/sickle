// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'command_bar.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CommandBar {

 bool get open; String get query; IList<CommandResult> get results; int get selected; int get generation; bool get fresh; bool get standalone; SearchEntries? get index;
/// Create a copy of CommandBar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommandBarCopyWith<CommandBar> get copyWith => _$CommandBarCopyWithImpl<CommandBar>(this as CommandBar, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommandBar;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommandBar&&(identical(other.open, _this.open) || other.open == _this.open)&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.results, _this.results)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.generation, _this.generation) || other.generation == _this.generation)&&(identical(other.fresh, _this.fresh) || other.fresh == _this.fresh)&&(identical(other.standalone, _this.standalone) || other.standalone == _this.standalone)&&(identical(other.index, _this.index) || other.index == _this.index));
}


@override
int get hashCode {
  final _this = this as CommandBar;
  return Object.hash(runtimeType,_this.open,_this.query,const DeepCollectionEquality().hash(_this.results),_this.selected,_this.generation,_this.fresh,_this.standalone,_this.index);
}

@override
String toString() {
  final _this = this as CommandBar;
  return 'CommandBar(open: ${_this.open}, query: ${_this.query}, results: ${_this.results}, selected: ${_this.selected}, generation: ${_this.generation}, fresh: ${_this.fresh}, standalone: ${_this.standalone}, index: ${_this.index})';
}


}

/// @nodoc
abstract mixin class $CommandBarCopyWith<$Res>  {
  factory $CommandBarCopyWith(CommandBar value, $Res Function(CommandBar) _then) = _$CommandBarCopyWithImpl;
@useResult
$Res call({
 bool open, String query, IList<CommandResult> results, int selected, int generation, bool fresh, bool standalone, SearchEntries? index
});


$SearchEntriesCopyWith<$Res>? get index;

}
/// @nodoc
class _$CommandBarCopyWithImpl<$Res>
    implements $CommandBarCopyWith<$Res> {
  _$CommandBarCopyWithImpl(this._self, this._then);

  final CommandBar _self;
  final $Res Function(CommandBar) _then;

/// Create a copy of CommandBar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? open = null,Object? query = null,Object? results = null,Object? selected = null,Object? generation = null,Object? fresh = null,Object? standalone = null,Object? index = freezed,}) {
  return _then(CommandBar(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as bool,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as IList<CommandResult>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int,generation: null == generation ? _self.generation : generation // ignore: cast_nullable_to_non_nullable
as int,fresh: null == fresh ? _self.fresh : fresh // ignore: cast_nullable_to_non_nullable
as bool,standalone: null == standalone ? _self.standalone : standalone // ignore: cast_nullable_to_non_nullable
as bool,index: freezed == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as SearchEntries?,
  ));
}
/// Create a copy of CommandBar
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchEntriesCopyWith<$Res>? get index {
    if (_self.index == null) {
    return null;
  }

  return $SearchEntriesCopyWith<$Res>(_self.index!, (value) {
    return _then(_self.copyWith(index: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommandBar].
extension CommandBarPatterns on CommandBar {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommandBar value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommandBar() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommandBar value)  $default,){
final _that = this;
switch (_that) {
case _CommandBar():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommandBar value)?  $default,){
final _that = this;
switch (_that) {
case _CommandBar() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool open,  String query,  IList<CommandResult> results,  int selected,  int generation,  bool fresh,  bool standalone,  SearchEntries? index)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommandBar() when $default != null:
return $default(_that.open,_that.query,_that.results,_that.selected,_that.generation,_that.fresh,_that.standalone,_that.index);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool open,  String query,  IList<CommandResult> results,  int selected,  int generation,  bool fresh,  bool standalone,  SearchEntries? index)  $default,) {final _that = this;
switch (_that) {
case _CommandBar():
return $default(_that.open,_that.query,_that.results,_that.selected,_that.generation,_that.fresh,_that.standalone,_that.index);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool open,  String query,  IList<CommandResult> results,  int selected,  int generation,  bool fresh,  bool standalone,  SearchEntries? index)?  $default,) {final _that = this;
switch (_that) {
case _CommandBar() when $default != null:
return $default(_that.open,_that.query,_that.results,_that.selected,_that.generation,_that.fresh,_that.standalone,_that.index);case _:
  return null;

}
}

}

/// @nodoc


class _CommandBar extends CommandBar {
  const _CommandBar({required this.open, required this.query, this.results = const IListConst([]), this.selected = 0, this.generation = 0, this.fresh = false, this.standalone = false, this.index}): super._();
  

@override final  bool open;
@override final  String query;
@override@JsonKey() final  IList<CommandResult> results;
@override@JsonKey() final  int selected;
@override@JsonKey() final  int generation;
@override@JsonKey() final  bool fresh;
@override@JsonKey() final  bool standalone;
@override final  SearchEntries? index;

/// Create a copy of CommandBar
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommandBarCopyWith<_CommandBar> get copyWith => __$CommandBarCopyWithImpl<_CommandBar>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommandBar&&(identical(other.open, open) || other.open == open)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.results, results)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.generation, generation) || other.generation == generation)&&(identical(other.fresh, fresh) || other.fresh == fresh)&&(identical(other.standalone, standalone) || other.standalone == standalone)&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,open,query,const DeepCollectionEquality().hash(results),selected,generation,fresh,standalone,index);
}

@override
String toString() {
    return 'CommandBar(open: $open, query: $query, results: $results, selected: $selected, generation: $generation, fresh: $fresh, standalone: $standalone, index: $index)';
}


}

/// @nodoc
abstract mixin class _$CommandBarCopyWith<$Res> implements $CommandBarCopyWith<$Res> {
  factory _$CommandBarCopyWith(_CommandBar value, $Res Function(_CommandBar) _then) = __$CommandBarCopyWithImpl;
@override @useResult
$Res call({
 bool open, String query, IList<CommandResult> results, int selected, int generation, bool fresh, bool standalone, SearchEntries? index
});


@override $SearchEntriesCopyWith<$Res>? get index;

}
/// @nodoc
class __$CommandBarCopyWithImpl<$Res>
    implements _$CommandBarCopyWith<$Res> {
  __$CommandBarCopyWithImpl(this._self, this._then);

  final _CommandBar _self;
  final $Res Function(_CommandBar) _then;

/// Create a copy of CommandBar
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? open = null,Object? query = null,Object? results = null,Object? selected = null,Object? generation = null,Object? fresh = null,Object? standalone = null,Object? index = freezed,}) {
  return _then(_CommandBar(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as bool,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as IList<CommandResult>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int,generation: null == generation ? _self.generation : generation // ignore: cast_nullable_to_non_nullable
as int,fresh: null == fresh ? _self.fresh : fresh // ignore: cast_nullable_to_non_nullable
as bool,standalone: null == standalone ? _self.standalone : standalone // ignore: cast_nullable_to_non_nullable
as bool,index: freezed == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as SearchEntries?,
  ));
}

/// Create a copy of CommandBar
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchEntriesCopyWith<$Res>? get index {
    if (_self.index == null) {
    return null;
  }

  return $SearchEntriesCopyWith<$Res>(_self.index!, (value) {
    return _then(_self.copyWith(index: value));
  });
}
}

// dart format on
