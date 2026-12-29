// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Settings {

 int get archiveRetentionDays; double get discardPinnedAfter; double get discardTodayAfter; double get sidebarWidth; int get historyLimit; ExternalLinkTarget get externalLinks; bool get rulesWithinSpace; IList<String> get autoplayAllowed; IList<String> get pictureInPictureOff; bool get blockingPaused; IList<String> get blockingOff; SiteAnswers get sites;
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsCopyWith<Settings> get copyWith => _$SettingsCopyWithImpl<Settings>(this as Settings, _$identity);

  /// Serializes this Settings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Settings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings&&(identical(other.archiveRetentionDays, _this.archiveRetentionDays) || other.archiveRetentionDays == _this.archiveRetentionDays)&&(identical(other.discardPinnedAfter, _this.discardPinnedAfter) || other.discardPinnedAfter == _this.discardPinnedAfter)&&(identical(other.discardTodayAfter, _this.discardTodayAfter) || other.discardTodayAfter == _this.discardTodayAfter)&&(identical(other.sidebarWidth, _this.sidebarWidth) || other.sidebarWidth == _this.sidebarWidth)&&(identical(other.historyLimit, _this.historyLimit) || other.historyLimit == _this.historyLimit)&&(identical(other.externalLinks, _this.externalLinks) || other.externalLinks == _this.externalLinks)&&(identical(other.rulesWithinSpace, _this.rulesWithinSpace) || other.rulesWithinSpace == _this.rulesWithinSpace)&&const DeepCollectionEquality().equals(other.autoplayAllowed, _this.autoplayAllowed)&&const DeepCollectionEquality().equals(other.pictureInPictureOff, _this.pictureInPictureOff)&&(identical(other.blockingPaused, _this.blockingPaused) || other.blockingPaused == _this.blockingPaused)&&const DeepCollectionEquality().equals(other.blockingOff, _this.blockingOff)&&(identical(other.sites, _this.sites) || other.sites == _this.sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Settings;
  return Object.hash(runtimeType,_this.archiveRetentionDays,_this.discardPinnedAfter,_this.discardTodayAfter,_this.sidebarWidth,_this.historyLimit,_this.externalLinks,_this.rulesWithinSpace,const DeepCollectionEquality().hash(_this.autoplayAllowed),const DeepCollectionEquality().hash(_this.pictureInPictureOff),_this.blockingPaused,const DeepCollectionEquality().hash(_this.blockingOff),_this.sites);
}

@override
String toString() {
  final _this = this as Settings;
  return 'Settings(archiveRetentionDays: ${_this.archiveRetentionDays}, discardPinnedAfter: ${_this.discardPinnedAfter}, discardTodayAfter: ${_this.discardTodayAfter}, sidebarWidth: ${_this.sidebarWidth}, historyLimit: ${_this.historyLimit}, externalLinks: ${_this.externalLinks}, rulesWithinSpace: ${_this.rulesWithinSpace}, autoplayAllowed: ${_this.autoplayAllowed}, pictureInPictureOff: ${_this.pictureInPictureOff}, blockingPaused: ${_this.blockingPaused}, blockingOff: ${_this.blockingOff}, sites: ${_this.sites})';
}


}

/// @nodoc
abstract mixin class $SettingsCopyWith<$Res>  {
  factory $SettingsCopyWith(Settings value, $Res Function(Settings) _then) = _$SettingsCopyWithImpl;
@useResult
$Res call({
 int archiveRetentionDays, double discardPinnedAfter, double discardTodayAfter, double sidebarWidth, int historyLimit, ExternalLinkTarget externalLinks, bool rulesWithinSpace, IList<String> autoplayAllowed, IList<String> pictureInPictureOff, bool blockingPaused, IList<String> blockingOff, SiteAnswers sites
});


$SiteAnswersCopyWith<$Res> get sites;

}
/// @nodoc
class _$SettingsCopyWithImpl<$Res>
    implements $SettingsCopyWith<$Res> {
  _$SettingsCopyWithImpl(this._self, this._then);

  final Settings _self;
  final $Res Function(Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? archiveRetentionDays = null,Object? discardPinnedAfter = null,Object? discardTodayAfter = null,Object? sidebarWidth = null,Object? historyLimit = null,Object? externalLinks = null,Object? rulesWithinSpace = null,Object? autoplayAllowed = null,Object? pictureInPictureOff = null,Object? blockingPaused = null,Object? blockingOff = null,Object? sites = null,}) {
  return _then(Settings(
archiveRetentionDays: null == archiveRetentionDays ? _self.archiveRetentionDays : archiveRetentionDays // ignore: cast_nullable_to_non_nullable
as int,discardPinnedAfter: null == discardPinnedAfter ? _self.discardPinnedAfter : discardPinnedAfter // ignore: cast_nullable_to_non_nullable
as double,discardTodayAfter: null == discardTodayAfter ? _self.discardTodayAfter : discardTodayAfter // ignore: cast_nullable_to_non_nullable
as double,sidebarWidth: null == sidebarWidth ? _self.sidebarWidth : sidebarWidth // ignore: cast_nullable_to_non_nullable
as double,historyLimit: null == historyLimit ? _self.historyLimit : historyLimit // ignore: cast_nullable_to_non_nullable
as int,externalLinks: null == externalLinks ? _self.externalLinks : externalLinks // ignore: cast_nullable_to_non_nullable
as ExternalLinkTarget,rulesWithinSpace: null == rulesWithinSpace ? _self.rulesWithinSpace : rulesWithinSpace // ignore: cast_nullable_to_non_nullable
as bool,autoplayAllowed: null == autoplayAllowed ? _self.autoplayAllowed : autoplayAllowed // ignore: cast_nullable_to_non_nullable
as IList<String>,pictureInPictureOff: null == pictureInPictureOff ? _self.pictureInPictureOff : pictureInPictureOff // ignore: cast_nullable_to_non_nullable
as IList<String>,blockingPaused: null == blockingPaused ? _self.blockingPaused : blockingPaused // ignore: cast_nullable_to_non_nullable
as bool,blockingOff: null == blockingOff ? _self.blockingOff : blockingOff // ignore: cast_nullable_to_non_nullable
as IList<String>,sites: null == sites ? _self.sites : sites // ignore: cast_nullable_to_non_nullable
as SiteAnswers,
  ));
}
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteAnswersCopyWith<$Res> get sites {
  
  return $SiteAnswersCopyWith<$Res>(_self.sites, (value) {
    return _then(_self.copyWith(sites: value));
  });
}
}


/// Adds pattern-matching-related methods to [Settings].
extension SettingsPatterns on Settings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Settings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Settings value)  $default,){
final _that = this;
switch (_that) {
case _Settings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Settings value)?  $default,){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int archiveRetentionDays,  double discardPinnedAfter,  double discardTodayAfter,  double sidebarWidth,  int historyLimit,  ExternalLinkTarget externalLinks,  bool rulesWithinSpace,  IList<String> autoplayAllowed,  IList<String> pictureInPictureOff,  bool blockingPaused,  IList<String> blockingOff,  SiteAnswers sites)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.archiveRetentionDays,_that.discardPinnedAfter,_that.discardTodayAfter,_that.sidebarWidth,_that.historyLimit,_that.externalLinks,_that.rulesWithinSpace,_that.autoplayAllowed,_that.pictureInPictureOff,_that.blockingPaused,_that.blockingOff,_that.sites);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int archiveRetentionDays,  double discardPinnedAfter,  double discardTodayAfter,  double sidebarWidth,  int historyLimit,  ExternalLinkTarget externalLinks,  bool rulesWithinSpace,  IList<String> autoplayAllowed,  IList<String> pictureInPictureOff,  bool blockingPaused,  IList<String> blockingOff,  SiteAnswers sites)  $default,) {final _that = this;
switch (_that) {
case _Settings():
return $default(_that.archiveRetentionDays,_that.discardPinnedAfter,_that.discardTodayAfter,_that.sidebarWidth,_that.historyLimit,_that.externalLinks,_that.rulesWithinSpace,_that.autoplayAllowed,_that.pictureInPictureOff,_that.blockingPaused,_that.blockingOff,_that.sites);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int archiveRetentionDays,  double discardPinnedAfter,  double discardTodayAfter,  double sidebarWidth,  int historyLimit,  ExternalLinkTarget externalLinks,  bool rulesWithinSpace,  IList<String> autoplayAllowed,  IList<String> pictureInPictureOff,  bool blockingPaused,  IList<String> blockingOff,  SiteAnswers sites)?  $default,) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.archiveRetentionDays,_that.discardPinnedAfter,_that.discardTodayAfter,_that.sidebarWidth,_that.historyLimit,_that.externalLinks,_that.rulesWithinSpace,_that.autoplayAllowed,_that.pictureInPictureOff,_that.blockingPaused,_that.blockingOff,_that.sites);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Settings extends Settings {
  const _Settings({this.archiveRetentionDays = 90, this.discardPinnedAfter = 12 * 3600, this.discardTodayAfter = 2 * 3600, this.sidebarWidth = 260, this.historyLimit = 20000, this.externalLinks = ExternalLinkTarget.littleWindow, this.rulesWithinSpace = false, this.autoplayAllowed = const IListConst([]), this.pictureInPictureOff = const IListConst([]), this.blockingPaused = false, this.blockingOff = const IListConst([]), this.sites = SiteAnswers.none}): super._();
  factory _Settings.fromJson(Map<String, dynamic> json) => _$SettingsFromJson(json);

@override@JsonKey() final  int archiveRetentionDays;
@override@JsonKey() final  double discardPinnedAfter;
@override@JsonKey() final  double discardTodayAfter;
@override@JsonKey() final  double sidebarWidth;
@override@JsonKey() final  int historyLimit;
@override@JsonKey() final  ExternalLinkTarget externalLinks;
@override@JsonKey() final  bool rulesWithinSpace;
@override@JsonKey() final  IList<String> autoplayAllowed;
@override@JsonKey() final  IList<String> pictureInPictureOff;
@override@JsonKey() final  bool blockingPaused;
@override@JsonKey() final  IList<String> blockingOff;
@override@JsonKey() final  SiteAnswers sites;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsCopyWith<_Settings> get copyWith => __$SettingsCopyWithImpl<_Settings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings&&(identical(other.archiveRetentionDays, archiveRetentionDays) || other.archiveRetentionDays == archiveRetentionDays)&&(identical(other.discardPinnedAfter, discardPinnedAfter) || other.discardPinnedAfter == discardPinnedAfter)&&(identical(other.discardTodayAfter, discardTodayAfter) || other.discardTodayAfter == discardTodayAfter)&&(identical(other.sidebarWidth, sidebarWidth) || other.sidebarWidth == sidebarWidth)&&(identical(other.historyLimit, historyLimit) || other.historyLimit == historyLimit)&&(identical(other.externalLinks, externalLinks) || other.externalLinks == externalLinks)&&(identical(other.rulesWithinSpace, rulesWithinSpace) || other.rulesWithinSpace == rulesWithinSpace)&&const DeepCollectionEquality().equals(other.autoplayAllowed, autoplayAllowed)&&const DeepCollectionEquality().equals(other.pictureInPictureOff, pictureInPictureOff)&&(identical(other.blockingPaused, blockingPaused) || other.blockingPaused == blockingPaused)&&const DeepCollectionEquality().equals(other.blockingOff, blockingOff)&&(identical(other.sites, sites) || other.sites == sites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,archiveRetentionDays,discardPinnedAfter,discardTodayAfter,sidebarWidth,historyLimit,externalLinks,rulesWithinSpace,const DeepCollectionEquality().hash(autoplayAllowed),const DeepCollectionEquality().hash(pictureInPictureOff),blockingPaused,const DeepCollectionEquality().hash(blockingOff),sites);
}

@override
String toString() {
    return 'Settings(archiveRetentionDays: $archiveRetentionDays, discardPinnedAfter: $discardPinnedAfter, discardTodayAfter: $discardTodayAfter, sidebarWidth: $sidebarWidth, historyLimit: $historyLimit, externalLinks: $externalLinks, rulesWithinSpace: $rulesWithinSpace, autoplayAllowed: $autoplayAllowed, pictureInPictureOff: $pictureInPictureOff, blockingPaused: $blockingPaused, blockingOff: $blockingOff, sites: $sites)';
}


}

/// @nodoc
abstract mixin class _$SettingsCopyWith<$Res> implements $SettingsCopyWith<$Res> {
  factory _$SettingsCopyWith(_Settings value, $Res Function(_Settings) _then) = __$SettingsCopyWithImpl;
@override @useResult
$Res call({
 int archiveRetentionDays, double discardPinnedAfter, double discardTodayAfter, double sidebarWidth, int historyLimit, ExternalLinkTarget externalLinks, bool rulesWithinSpace, IList<String> autoplayAllowed, IList<String> pictureInPictureOff, bool blockingPaused, IList<String> blockingOff, SiteAnswers sites
});


@override $SiteAnswersCopyWith<$Res> get sites;

}
/// @nodoc
class __$SettingsCopyWithImpl<$Res>
    implements _$SettingsCopyWith<$Res> {
  __$SettingsCopyWithImpl(this._self, this._then);

  final _Settings _self;
  final $Res Function(_Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? archiveRetentionDays = null,Object? discardPinnedAfter = null,Object? discardTodayAfter = null,Object? sidebarWidth = null,Object? historyLimit = null,Object? externalLinks = null,Object? rulesWithinSpace = null,Object? autoplayAllowed = null,Object? pictureInPictureOff = null,Object? blockingPaused = null,Object? blockingOff = null,Object? sites = null,}) {
  return _then(_Settings(
archiveRetentionDays: null == archiveRetentionDays ? _self.archiveRetentionDays : archiveRetentionDays // ignore: cast_nullable_to_non_nullable
as int,discardPinnedAfter: null == discardPinnedAfter ? _self.discardPinnedAfter : discardPinnedAfter // ignore: cast_nullable_to_non_nullable
as double,discardTodayAfter: null == discardTodayAfter ? _self.discardTodayAfter : discardTodayAfter // ignore: cast_nullable_to_non_nullable
as double,sidebarWidth: null == sidebarWidth ? _self.sidebarWidth : sidebarWidth // ignore: cast_nullable_to_non_nullable
as double,historyLimit: null == historyLimit ? _self.historyLimit : historyLimit // ignore: cast_nullable_to_non_nullable
as int,externalLinks: null == externalLinks ? _self.externalLinks : externalLinks // ignore: cast_nullable_to_non_nullable
as ExternalLinkTarget,rulesWithinSpace: null == rulesWithinSpace ? _self.rulesWithinSpace : rulesWithinSpace // ignore: cast_nullable_to_non_nullable
as bool,autoplayAllowed: null == autoplayAllowed ? _self.autoplayAllowed : autoplayAllowed // ignore: cast_nullable_to_non_nullable
as IList<String>,pictureInPictureOff: null == pictureInPictureOff ? _self.pictureInPictureOff : pictureInPictureOff // ignore: cast_nullable_to_non_nullable
as IList<String>,blockingPaused: null == blockingPaused ? _self.blockingPaused : blockingPaused // ignore: cast_nullable_to_non_nullable
as bool,blockingOff: null == blockingOff ? _self.blockingOff : blockingOff // ignore: cast_nullable_to_non_nullable
as IList<String>,sites: null == sites ? _self.sites : sites // ignore: cast_nullable_to_non_nullable
as SiteAnswers,
  ));
}

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteAnswersCopyWith<$Res> get sites {
  
  return $SiteAnswersCopyWith<$Res>(_self.sites, (value) {
    return _then(_self.copyWith(sites: value));
  });
}
}

// dart format on
