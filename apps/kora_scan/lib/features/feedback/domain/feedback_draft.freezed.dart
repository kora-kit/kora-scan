// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feedback_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeviceDetails {

 String get appVersion; String get appBuild; String get platform; String get osVersion; String get locale; double get textScale;
/// Create a copy of DeviceDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceDetailsCopyWith<DeviceDetails> get copyWith => _$DeviceDetailsCopyWithImpl<DeviceDetails>(this as DeviceDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeviceDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceDetails&&(identical(other.appVersion, _this.appVersion) || other.appVersion == _this.appVersion)&&(identical(other.appBuild, _this.appBuild) || other.appBuild == _this.appBuild)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.osVersion, _this.osVersion) || other.osVersion == _this.osVersion)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.textScale, _this.textScale) || other.textScale == _this.textScale));
}


@override
int get hashCode {
  final _this = this as DeviceDetails;
  return Object.hash(runtimeType,_this.appVersion,_this.appBuild,_this.platform,_this.osVersion,_this.locale,_this.textScale);
}

@override
String toString() {
  final _this = this as DeviceDetails;
  return 'DeviceDetails(appVersion: ${_this.appVersion}, appBuild: ${_this.appBuild}, platform: ${_this.platform}, osVersion: ${_this.osVersion}, locale: ${_this.locale}, textScale: ${_this.textScale})';
}


}

/// @nodoc
abstract mixin class $DeviceDetailsCopyWith<$Res>  {
  factory $DeviceDetailsCopyWith(DeviceDetails value, $Res Function(DeviceDetails) _then) = _$DeviceDetailsCopyWithImpl;
@useResult
$Res call({
 String appVersion, String appBuild, String platform, String osVersion, String locale, double textScale
});




}
/// @nodoc
class _$DeviceDetailsCopyWithImpl<$Res>
    implements $DeviceDetailsCopyWith<$Res> {
  _$DeviceDetailsCopyWithImpl(this._self, this._then);

  final DeviceDetails _self;
  final $Res Function(DeviceDetails) _then;

/// Create a copy of DeviceDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appVersion = null,Object? appBuild = null,Object? platform = null,Object? osVersion = null,Object? locale = null,Object? textScale = null,}) {
  return _then(DeviceDetails(
appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,appBuild: null == appBuild ? _self.appBuild : appBuild // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,osVersion: null == osVersion ? _self.osVersion : osVersion // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceDetails].
extension DeviceDetailsPatterns on DeviceDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceDetails value)  $default,){
final _that = this;
switch (_that) {
case _DeviceDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceDetails value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appVersion,  String appBuild,  String platform,  String osVersion,  String locale,  double textScale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceDetails() when $default != null:
return $default(_that.appVersion,_that.appBuild,_that.platform,_that.osVersion,_that.locale,_that.textScale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appVersion,  String appBuild,  String platform,  String osVersion,  String locale,  double textScale)  $default,) {final _that = this;
switch (_that) {
case _DeviceDetails():
return $default(_that.appVersion,_that.appBuild,_that.platform,_that.osVersion,_that.locale,_that.textScale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appVersion,  String appBuild,  String platform,  String osVersion,  String locale,  double textScale)?  $default,) {final _that = this;
switch (_that) {
case _DeviceDetails() when $default != null:
return $default(_that.appVersion,_that.appBuild,_that.platform,_that.osVersion,_that.locale,_that.textScale);case _:
  return null;

}
}

}

/// @nodoc


class _DeviceDetails implements DeviceDetails {
  const _DeviceDetails({required this.appVersion, required this.appBuild, required this.platform, required this.osVersion, required this.locale, required this.textScale});
  

@override final  String appVersion;
@override final  String appBuild;
@override final  String platform;
@override final  String osVersion;
@override final  String locale;
@override final  double textScale;

/// Create a copy of DeviceDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceDetailsCopyWith<_DeviceDetails> get copyWith => __$DeviceDetailsCopyWithImpl<_DeviceDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceDetails&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.appBuild, appBuild) || other.appBuild == appBuild)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.osVersion, osVersion) || other.osVersion == osVersion)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.textScale, textScale) || other.textScale == textScale));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appVersion,appBuild,platform,osVersion,locale,textScale);
}

@override
String toString() {
    return 'DeviceDetails(appVersion: $appVersion, appBuild: $appBuild, platform: $platform, osVersion: $osVersion, locale: $locale, textScale: $textScale)';
}


}

/// @nodoc
abstract mixin class _$DeviceDetailsCopyWith<$Res> implements $DeviceDetailsCopyWith<$Res> {
  factory _$DeviceDetailsCopyWith(_DeviceDetails value, $Res Function(_DeviceDetails) _then) = __$DeviceDetailsCopyWithImpl;
@override @useResult
$Res call({
 String appVersion, String appBuild, String platform, String osVersion, String locale, double textScale
});




}
/// @nodoc
class __$DeviceDetailsCopyWithImpl<$Res>
    implements _$DeviceDetailsCopyWith<$Res> {
  __$DeviceDetailsCopyWithImpl(this._self, this._then);

  final _DeviceDetails _self;
  final $Res Function(_DeviceDetails) _then;

/// Create a copy of DeviceDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appVersion = null,Object? appBuild = null,Object? platform = null,Object? osVersion = null,Object? locale = null,Object? textScale = null,}) {
  return _then(_DeviceDetails(
appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,appBuild: null == appBuild ? _self.appBuild : appBuild // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,osVersion: null == osVersion ? _self.osVersion : osVersion // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$FeedbackDraft {

 FeedbackKind get kind; FeedbackArea? get area; int get rating; String get description; String get expected; DeviceDetails? get device;
/// Create a copy of FeedbackDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedbackDraftCopyWith<FeedbackDraft> get copyWith => _$FeedbackDraftCopyWithImpl<FeedbackDraft>(this as FeedbackDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedbackDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedbackDraft&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.area, _this.area) || other.area == _this.area)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.expected, _this.expected) || other.expected == _this.expected)&&(identical(other.device, _this.device) || other.device == _this.device));
}


@override
int get hashCode {
  final _this = this as FeedbackDraft;
  return Object.hash(runtimeType,_this.kind,_this.area,_this.rating,_this.description,_this.expected,_this.device);
}

@override
String toString() {
  final _this = this as FeedbackDraft;
  return 'FeedbackDraft(kind: ${_this.kind}, area: ${_this.area}, rating: ${_this.rating}, description: ${_this.description}, expected: ${_this.expected}, device: ${_this.device})';
}


}

/// @nodoc
abstract mixin class $FeedbackDraftCopyWith<$Res>  {
  factory $FeedbackDraftCopyWith(FeedbackDraft value, $Res Function(FeedbackDraft) _then) = _$FeedbackDraftCopyWithImpl;
@useResult
$Res call({
 FeedbackKind kind, FeedbackArea? area, int rating, String description, String expected, DeviceDetails? device
});


$DeviceDetailsCopyWith<$Res>? get device;

}
/// @nodoc
class _$FeedbackDraftCopyWithImpl<$Res>
    implements $FeedbackDraftCopyWith<$Res> {
  _$FeedbackDraftCopyWithImpl(this._self, this._then);

  final FeedbackDraft _self;
  final $Res Function(FeedbackDraft) _then;

/// Create a copy of FeedbackDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? area = freezed,Object? rating = null,Object? description = null,Object? expected = null,Object? device = freezed,}) {
  return _then(FeedbackDraft(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeedbackKind,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as FeedbackArea?,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,expected: null == expected ? _self.expected : expected // ignore: cast_nullable_to_non_nullable
as String,device: freezed == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as DeviceDetails?,
  ));
}
/// Create a copy of FeedbackDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceDetailsCopyWith<$Res>? get device {
    if (_self.device == null) {
    return null;
  }

  return $DeviceDetailsCopyWith<$Res>(_self.device!, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}


/// Adds pattern-matching-related methods to [FeedbackDraft].
extension FeedbackDraftPatterns on FeedbackDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedbackDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedbackDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedbackDraft value)  $default,){
final _that = this;
switch (_that) {
case _FeedbackDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedbackDraft value)?  $default,){
final _that = this;
switch (_that) {
case _FeedbackDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FeedbackKind kind,  FeedbackArea? area,  int rating,  String description,  String expected,  DeviceDetails? device)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedbackDraft() when $default != null:
return $default(_that.kind,_that.area,_that.rating,_that.description,_that.expected,_that.device);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FeedbackKind kind,  FeedbackArea? area,  int rating,  String description,  String expected,  DeviceDetails? device)  $default,) {final _that = this;
switch (_that) {
case _FeedbackDraft():
return $default(_that.kind,_that.area,_that.rating,_that.description,_that.expected,_that.device);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FeedbackKind kind,  FeedbackArea? area,  int rating,  String description,  String expected,  DeviceDetails? device)?  $default,) {final _that = this;
switch (_that) {
case _FeedbackDraft() when $default != null:
return $default(_that.kind,_that.area,_that.rating,_that.description,_that.expected,_that.device);case _:
  return null;

}
}

}

/// @nodoc


class _FeedbackDraft implements FeedbackDraft {
  const _FeedbackDraft({this.kind = FeedbackKind.problem, this.area, this.rating = 0, this.description = '', this.expected = '', this.device});
  

@override@JsonKey() final  FeedbackKind kind;
@override final  FeedbackArea? area;
@override@JsonKey() final  int rating;
@override@JsonKey() final  String description;
@override@JsonKey() final  String expected;
@override final  DeviceDetails? device;

/// Create a copy of FeedbackDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedbackDraftCopyWith<_FeedbackDraft> get copyWith => __$FeedbackDraftCopyWithImpl<_FeedbackDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedbackDraft&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.area, area) || other.area == area)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.description, description) || other.description == description)&&(identical(other.expected, expected) || other.expected == expected)&&(identical(other.device, device) || other.device == device));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,area,rating,description,expected,device);
}

@override
String toString() {
    return 'FeedbackDraft(kind: $kind, area: $area, rating: $rating, description: $description, expected: $expected, device: $device)';
}


}

/// @nodoc
abstract mixin class _$FeedbackDraftCopyWith<$Res> implements $FeedbackDraftCopyWith<$Res> {
  factory _$FeedbackDraftCopyWith(_FeedbackDraft value, $Res Function(_FeedbackDraft) _then) = __$FeedbackDraftCopyWithImpl;
@override @useResult
$Res call({
 FeedbackKind kind, FeedbackArea? area, int rating, String description, String expected, DeviceDetails? device
});


@override $DeviceDetailsCopyWith<$Res>? get device;

}
/// @nodoc
class __$FeedbackDraftCopyWithImpl<$Res>
    implements _$FeedbackDraftCopyWith<$Res> {
  __$FeedbackDraftCopyWithImpl(this._self, this._then);

  final _FeedbackDraft _self;
  final $Res Function(_FeedbackDraft) _then;

/// Create a copy of FeedbackDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? area = freezed,Object? rating = null,Object? description = null,Object? expected = null,Object? device = freezed,}) {
  return _then(_FeedbackDraft(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeedbackKind,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as FeedbackArea?,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,expected: null == expected ? _self.expected : expected // ignore: cast_nullable_to_non_nullable
as String,device: freezed == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as DeviceDetails?,
  ));
}

/// Create a copy of FeedbackDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceDetailsCopyWith<$Res>? get device {
    if (_self.device == null) {
    return null;
  }

  return $DeviceDetailsCopyWith<$Res>(_self.device!, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}

// dart format on
