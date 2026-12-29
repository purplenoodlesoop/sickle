// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Folder {

 String get id; String get name; bool get collapsed; IList<Item> get items;
/// Create a copy of Folder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FolderCopyWith<Folder> get copyWith => _$FolderCopyWithImpl<Folder>(this as Folder, _$identity);

  /// Serializes this Folder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Folder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Folder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.collapsed, _this.collapsed) || other.collapsed == _this.collapsed)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Folder;
  return Object.hash(runtimeType,_this.id,_this.name,_this.collapsed,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as Folder;
  return 'Folder(id: ${_this.id}, name: ${_this.name}, collapsed: ${_this.collapsed}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $FolderCopyWith<$Res>  {
  factory $FolderCopyWith(Folder value, $Res Function(Folder) _then) = _$FolderCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool collapsed, IList<Item> items
});




}
/// @nodoc
class _$FolderCopyWithImpl<$Res>
    implements $FolderCopyWith<$Res> {
  _$FolderCopyWithImpl(this._self, this._then);

  final Folder _self;
  final $Res Function(Folder) _then;

/// Create a copy of Folder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? collapsed = null,Object? items = null,}) {
  return _then(Folder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,collapsed: null == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as IList<Item>,
  ));
}

}


/// Adds pattern-matching-related methods to [Folder].
extension FolderPatterns on Folder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Folder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Folder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Folder value)  $default,){
final _that = this;
switch (_that) {
case _Folder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Folder value)?  $default,){
final _that = this;
switch (_that) {
case _Folder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool collapsed,  IList<Item> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Folder() when $default != null:
return $default(_that.id,_that.name,_that.collapsed,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool collapsed,  IList<Item> items)  $default,) {final _that = this;
switch (_that) {
case _Folder():
return $default(_that.id,_that.name,_that.collapsed,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool collapsed,  IList<Item> items)?  $default,) {final _that = this;
switch (_that) {
case _Folder() when $default != null:
return $default(_that.id,_that.name,_that.collapsed,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Folder extends Folder {
  const _Folder({required this.id, required this.name, this.collapsed = false, this.items = const IListConst([])}): super._();
  factory _Folder.fromJson(Map<String, dynamic> json) => _$FolderFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  bool collapsed;
@override@JsonKey() final  IList<Item> items;

/// Create a copy of Folder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FolderCopyWith<_Folder> get copyWith => __$FolderCopyWithImpl<_Folder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FolderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Folder&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,collapsed,const DeepCollectionEquality().hash(items));
}

@override
String toString() {
    return 'Folder(id: $id, name: $name, collapsed: $collapsed, items: $items)';
}


}

/// @nodoc
abstract mixin class _$FolderCopyWith<$Res> implements $FolderCopyWith<$Res> {
  factory _$FolderCopyWith(_Folder value, $Res Function(_Folder) _then) = __$FolderCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool collapsed, IList<Item> items
});




}
/// @nodoc
class __$FolderCopyWithImpl<$Res>
    implements _$FolderCopyWith<$Res> {
  __$FolderCopyWithImpl(this._self, this._then);

  final _Folder _self;
  final $Res Function(_Folder) _then;

/// Create a copy of Folder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? collapsed = null,Object? items = null,}) {
  return _then(_Folder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,collapsed: null == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as IList<Item>,
  ));
}


}

/// @nodoc
mixin _$Item {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Item);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Item()';
}


}

/// @nodoc
class $ItemCopyWith<$Res>  {
$ItemCopyWith(Item _, $Res Function(Item) __);
}


/// Adds pattern-matching-related methods to [Item].
extension ItemPatterns on Item {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TabItem value)?  tab,TResult Function( FolderItem value)?  folder,TResult Function( SplitItem value)?  split,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TabItem() when tab != null:
return tab(_that);case FolderItem() when folder != null:
return folder(_that);case SplitItem() when split != null:
return split(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TabItem value)  tab,required TResult Function( FolderItem value)  folder,required TResult Function( SplitItem value)  split,}){
final _that = this;
switch (_that) {
case TabItem():
return tab(_that);case FolderItem():
return folder(_that);case SplitItem():
return split(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TabItem value)?  tab,TResult? Function( FolderItem value)?  folder,TResult? Function( SplitItem value)?  split,}){
final _that = this;
switch (_that) {
case TabItem() when tab != null:
return tab(_that);case FolderItem() when folder != null:
return folder(_that);case SplitItem() when split != null:
return split(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Tab tab)?  tab,TResult Function( Folder folder)?  folder,TResult Function( Split split)?  split,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TabItem() when tab != null:
return tab(_that.tab);case FolderItem() when folder != null:
return folder(_that.folder);case SplitItem() when split != null:
return split(_that.split);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Tab tab)  tab,required TResult Function( Folder folder)  folder,required TResult Function( Split split)  split,}) {final _that = this;
switch (_that) {
case TabItem():
return tab(_that.tab);case FolderItem():
return folder(_that.folder);case SplitItem():
return split(_that.split);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Tab tab)?  tab,TResult? Function( Folder folder)?  folder,TResult? Function( Split split)?  split,}) {final _that = this;
switch (_that) {
case TabItem() when tab != null:
return tab(_that.tab);case FolderItem() when folder != null:
return folder(_that.folder);case SplitItem() when split != null:
return split(_that.split);case _:
  return null;

}
}

}

/// @nodoc


class TabItem extends Item {
  const TabItem(this.tab): super._();
  

 final  Tab tab;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TabItemCopyWith<TabItem> get copyWith => _$TabItemCopyWithImpl<TabItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TabItem&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'Item.tab(tab: $tab)';
}


}

/// @nodoc
abstract mixin class $TabItemCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory $TabItemCopyWith(TabItem value, $Res Function(TabItem) _then) = _$TabItemCopyWithImpl;
@useResult
$Res call({
 Tab tab
});


$TabCopyWith<$Res> get tab;

}
/// @nodoc
class _$TabItemCopyWithImpl<$Res>
    implements $TabItemCopyWith<$Res> {
  _$TabItemCopyWithImpl(this._self, this._then);

  final TabItem _self;
  final $Res Function(TabItem) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tab = null,}) {
  return _then(TabItem(
null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as Tab,
  ));
}

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TabCopyWith<$Res> get tab {
  
  return $TabCopyWith<$Res>(_self.tab, (value) {
    return _then(_self.copyWith(tab: value));
  });
}
}

/// @nodoc


class FolderItem extends Item {
  const FolderItem(this.folder): super._();
  

 final  Folder folder;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FolderItemCopyWith<FolderItem> get copyWith => _$FolderItemCopyWithImpl<FolderItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FolderItem&&(identical(other.folder, folder) || other.folder == folder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,folder);
}

@override
String toString() {
    return 'Item.folder(folder: $folder)';
}


}

/// @nodoc
abstract mixin class $FolderItemCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory $FolderItemCopyWith(FolderItem value, $Res Function(FolderItem) _then) = _$FolderItemCopyWithImpl;
@useResult
$Res call({
 Folder folder
});


$FolderCopyWith<$Res> get folder;

}
/// @nodoc
class _$FolderItemCopyWithImpl<$Res>
    implements $FolderItemCopyWith<$Res> {
  _$FolderItemCopyWithImpl(this._self, this._then);

  final FolderItem _self;
  final $Res Function(FolderItem) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? folder = null,}) {
  return _then(FolderItem(
null == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as Folder,
  ));
}

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FolderCopyWith<$Res> get folder {
  
  return $FolderCopyWith<$Res>(_self.folder, (value) {
    return _then(_self.copyWith(folder: value));
  });
}
}

/// @nodoc


class SplitItem extends Item {
  const SplitItem(this.split): super._();
  

 final  Split split;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SplitItemCopyWith<SplitItem> get copyWith => _$SplitItemCopyWithImpl<SplitItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SplitItem&&(identical(other.split, split) || other.split == split));
}


@override
int get hashCode {
    return Object.hash(runtimeType,split);
}

@override
String toString() {
    return 'Item.split(split: $split)';
}


}

/// @nodoc
abstract mixin class $SplitItemCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory $SplitItemCopyWith(SplitItem value, $Res Function(SplitItem) _then) = _$SplitItemCopyWithImpl;
@useResult
$Res call({
 Split split
});


$SplitCopyWith<$Res> get split;

}
/// @nodoc
class _$SplitItemCopyWithImpl<$Res>
    implements $SplitItemCopyWith<$Res> {
  _$SplitItemCopyWithImpl(this._self, this._then);

  final SplitItem _self;
  final $Res Function(SplitItem) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? split = null,}) {
  return _then(SplitItem(
null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,
  ));
}

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SplitCopyWith<$Res> get split {
  
  return $SplitCopyWith<$Res>(_self.split, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}


/// @nodoc
mixin _$ItemWire {

 Payload<Tab>? get tab; Payload<Folder>? get folder; Payload<Split>? get split;
/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemWireCopyWith<ItemWire> get copyWith => _$ItemWireCopyWithImpl<ItemWire>(this as ItemWire, _$identity);

  /// Serializes this ItemWire to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItemWire;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemWire&&(identical(other.tab, _this.tab) || other.tab == _this.tab)&&(identical(other.folder, _this.folder) || other.folder == _this.folder)&&(identical(other.split, _this.split) || other.split == _this.split));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItemWire;
  return Object.hash(runtimeType,_this.tab,_this.folder,_this.split);
}

@override
String toString() {
  final _this = this as ItemWire;
  return 'ItemWire(tab: ${_this.tab}, folder: ${_this.folder}, split: ${_this.split})';
}


}

/// @nodoc
abstract mixin class $ItemWireCopyWith<$Res>  {
  factory $ItemWireCopyWith(ItemWire value, $Res Function(ItemWire) _then) = _$ItemWireCopyWithImpl;
@useResult
$Res call({
 Payload<Tab>? tab, Payload<Folder>? folder, Payload<Split>? split
});


$PayloadCopyWith<Tab, $Res>? get tab;$PayloadCopyWith<Folder, $Res>? get folder;$PayloadCopyWith<Split, $Res>? get split;

}
/// @nodoc
class _$ItemWireCopyWithImpl<$Res>
    implements $ItemWireCopyWith<$Res> {
  _$ItemWireCopyWithImpl(this._self, this._then);

  final ItemWire _self;
  final $Res Function(ItemWire) _then;

/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tab = freezed,Object? folder = freezed,Object? split = freezed,}) {
  return _then(ItemWire(
tab: freezed == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as Payload<Tab>?,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as Payload<Folder>?,split: freezed == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Payload<Split>?,
  ));
}
/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayloadCopyWith<Tab, $Res>? get tab {
    if (_self.tab == null) {
    return null;
  }

  return $PayloadCopyWith<Tab, $Res>(_self.tab!, (value) {
    return _then(_self.copyWith(tab: value));
  });
}/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayloadCopyWith<Folder, $Res>? get folder {
    if (_self.folder == null) {
    return null;
  }

  return $PayloadCopyWith<Folder, $Res>(_self.folder!, (value) {
    return _then(_self.copyWith(folder: value));
  });
}/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayloadCopyWith<Split, $Res>? get split {
    if (_self.split == null) {
    return null;
  }

  return $PayloadCopyWith<Split, $Res>(_self.split!, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemWire].
extension ItemWirePatterns on ItemWire {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemWire value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemWire() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemWire value)  $default,){
final _that = this;
switch (_that) {
case _ItemWire():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemWire value)?  $default,){
final _that = this;
switch (_that) {
case _ItemWire() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Payload<Tab>? tab,  Payload<Folder>? folder,  Payload<Split>? split)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemWire() when $default != null:
return $default(_that.tab,_that.folder,_that.split);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Payload<Tab>? tab,  Payload<Folder>? folder,  Payload<Split>? split)  $default,) {final _that = this;
switch (_that) {
case _ItemWire():
return $default(_that.tab,_that.folder,_that.split);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Payload<Tab>? tab,  Payload<Folder>? folder,  Payload<Split>? split)?  $default,) {final _that = this;
switch (_that) {
case _ItemWire() when $default != null:
return $default(_that.tab,_that.folder,_that.split);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItemWire extends ItemWire {
  const _ItemWire({this.tab, this.folder, this.split}): super._();
  factory _ItemWire.fromJson(Map<String, dynamic> json) => _$ItemWireFromJson(json);

@override final  Payload<Tab>? tab;
@override final  Payload<Folder>? folder;
@override final  Payload<Split>? split;

/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemWireCopyWith<_ItemWire> get copyWith => __$ItemWireCopyWithImpl<_ItemWire>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemWireToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemWire&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.folder, folder) || other.folder == folder)&&(identical(other.split, split) || other.split == split));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tab,folder,split);
}

@override
String toString() {
    return 'ItemWire(tab: $tab, folder: $folder, split: $split)';
}


}

/// @nodoc
abstract mixin class _$ItemWireCopyWith<$Res> implements $ItemWireCopyWith<$Res> {
  factory _$ItemWireCopyWith(_ItemWire value, $Res Function(_ItemWire) _then) = __$ItemWireCopyWithImpl;
@override @useResult
$Res call({
 Payload<Tab>? tab, Payload<Folder>? folder, Payload<Split>? split
});


@override $PayloadCopyWith<Tab, $Res>? get tab;@override $PayloadCopyWith<Folder, $Res>? get folder;@override $PayloadCopyWith<Split, $Res>? get split;

}
/// @nodoc
class __$ItemWireCopyWithImpl<$Res>
    implements _$ItemWireCopyWith<$Res> {
  __$ItemWireCopyWithImpl(this._self, this._then);

  final _ItemWire _self;
  final $Res Function(_ItemWire) _then;

/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = freezed,Object? folder = freezed,Object? split = freezed,}) {
  return _then(_ItemWire(
tab: freezed == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as Payload<Tab>?,folder: freezed == folder ? _self.folder : folder // ignore: cast_nullable_to_non_nullable
as Payload<Folder>?,split: freezed == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Payload<Split>?,
  ));
}

/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayloadCopyWith<Tab, $Res>? get tab {
    if (_self.tab == null) {
    return null;
  }

  return $PayloadCopyWith<Tab, $Res>(_self.tab!, (value) {
    return _then(_self.copyWith(tab: value));
  });
}/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayloadCopyWith<Folder, $Res>? get folder {
    if (_self.folder == null) {
    return null;
  }

  return $PayloadCopyWith<Folder, $Res>(_self.folder!, (value) {
    return _then(_self.copyWith(folder: value));
  });
}/// Create a copy of ItemWire
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayloadCopyWith<Split, $Res>? get split {
    if (_self.split == null) {
    return null;
  }

  return $PayloadCopyWith<Split, $Res>(_self.split!, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}

/// @nodoc
mixin _$Slot {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Slot);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Slot()';
}


}

/// @nodoc
class $SlotCopyWith<$Res>  {
$SlotCopyWith(Slot _, $Res Function(Slot) __);
}


/// Adds pattern-matching-related methods to [Slot].
extension SlotPatterns on Slot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RootSlot value)?  root,TResult Function( FolderSlot value)?  folder,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RootSlot() when root != null:
return root(_that);case FolderSlot() when folder != null:
return folder(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RootSlot value)  root,required TResult Function( FolderSlot value)  folder,}){
final _that = this;
switch (_that) {
case RootSlot():
return root(_that);case FolderSlot():
return folder(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RootSlot value)?  root,TResult? Function( FolderSlot value)?  folder,}){
final _that = this;
switch (_that) {
case RootSlot() when root != null:
return root(_that);case FolderSlot() when folder != null:
return folder(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  root,TResult Function( String id)?  folder,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RootSlot() when root != null:
return root();case FolderSlot() when folder != null:
return folder(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  root,required TResult Function( String id)  folder,}) {final _that = this;
switch (_that) {
case RootSlot():
return root();case FolderSlot():
return folder(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  root,TResult? Function( String id)?  folder,}) {final _that = this;
switch (_that) {
case RootSlot() when root != null:
return root();case FolderSlot() when folder != null:
return folder(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class RootSlot implements Slot {
  const RootSlot();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RootSlot);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Slot.root()';
}


}




/// @nodoc


class FolderSlot implements Slot {
  const FolderSlot(this.id);
  

 final  String id;

/// Create a copy of Slot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FolderSlotCopyWith<FolderSlot> get copyWith => _$FolderSlotCopyWithImpl<FolderSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FolderSlot&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'Slot.folder(id: $id)';
}


}

/// @nodoc
abstract mixin class $FolderSlotCopyWith<$Res> implements $SlotCopyWith<$Res> {
  factory $FolderSlotCopyWith(FolderSlot value, $Res Function(FolderSlot) _then) = _$FolderSlotCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$FolderSlotCopyWithImpl<$Res>
    implements $FolderSlotCopyWith<$Res> {
  _$FolderSlotCopyWithImpl(this._self, this._then);

  final FolderSlot _self;
  final $Res Function(FolderSlot) _then;

/// Create a copy of Slot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(FolderSlot(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$Placement {

 Slot get slot; int get index;
/// Create a copy of Placement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacementCopyWith<Placement> get copyWith => _$PlacementCopyWithImpl<Placement>(this as Placement, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Placement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Placement&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.index, _this.index) || other.index == _this.index));
}


@override
int get hashCode {
  final _this = this as Placement;
  return Object.hash(runtimeType,_this.slot,_this.index);
}

@override
String toString() {
  final _this = this as Placement;
  return 'Placement(slot: ${_this.slot}, index: ${_this.index})';
}


}

/// @nodoc
abstract mixin class $PlacementCopyWith<$Res>  {
  factory $PlacementCopyWith(Placement value, $Res Function(Placement) _then) = _$PlacementCopyWithImpl;
@useResult
$Res call({
 Slot slot, int index
});


$SlotCopyWith<$Res> get slot;

}
/// @nodoc
class _$PlacementCopyWithImpl<$Res>
    implements $PlacementCopyWith<$Res> {
  _$PlacementCopyWithImpl(this._self, this._then);

  final Placement _self;
  final $Res Function(Placement) _then;

/// Create a copy of Placement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slot = null,Object? index = null,}) {
  return _then(Placement(
null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as Slot,null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Placement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SlotCopyWith<$Res> get slot {
  
  return $SlotCopyWith<$Res>(_self.slot, (value) {
    return _then(_self.copyWith(slot: value));
  });
}
}


/// Adds pattern-matching-related methods to [Placement].
extension PlacementPatterns on Placement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Placement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Placement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Placement value)  $default,){
final _that = this;
switch (_that) {
case _Placement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Placement value)?  $default,){
final _that = this;
switch (_that) {
case _Placement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Slot slot,  int index)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Placement() when $default != null:
return $default(_that.slot,_that.index);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Slot slot,  int index)  $default,) {final _that = this;
switch (_that) {
case _Placement():
return $default(_that.slot,_that.index);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Slot slot,  int index)?  $default,) {final _that = this;
switch (_that) {
case _Placement() when $default != null:
return $default(_that.slot,_that.index);case _:
  return null;

}
}

}

/// @nodoc


class _Placement implements Placement {
  const _Placement(this.slot, this.index);
  

@override final  Slot slot;
@override final  int index;

/// Create a copy of Placement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlacementCopyWith<_Placement> get copyWith => __$PlacementCopyWithImpl<_Placement>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Placement&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slot,index);
}

@override
String toString() {
    return 'Placement(slot: $slot, index: $index)';
}


}

/// @nodoc
abstract mixin class _$PlacementCopyWith<$Res> implements $PlacementCopyWith<$Res> {
  factory _$PlacementCopyWith(_Placement value, $Res Function(_Placement) _then) = __$PlacementCopyWithImpl;
@override @useResult
$Res call({
 Slot slot, int index
});


@override $SlotCopyWith<$Res> get slot;

}
/// @nodoc
class __$PlacementCopyWithImpl<$Res>
    implements _$PlacementCopyWith<$Res> {
  __$PlacementCopyWithImpl(this._self, this._then);

  final _Placement _self;
  final $Res Function(_Placement) _then;

/// Create a copy of Placement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slot = null,Object? index = null,}) {
  return _then(_Placement(
null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as Slot,null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Placement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SlotCopyWith<$Res> get slot {
  
  return $SlotCopyWith<$Res>(_self.slot, (value) {
    return _then(_self.copyWith(slot: value));
  });
}
}

// dart format on
