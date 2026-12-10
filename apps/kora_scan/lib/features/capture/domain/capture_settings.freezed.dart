// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'capture_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CaptureSettings {

 bool get autoCapture; SessionMode get session; CaptureGuide get guide; LightMode get light; bool get grid; PageLook get look; bool get findImportEdges; bool? get rightPageFirst; bool get introduced; CardLayout get cardLayout;
/// Create a copy of CaptureSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureSettingsCopyWith<CaptureSettings> get copyWith => _$CaptureSettingsCopyWithImpl<CaptureSettings>(this as CaptureSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CaptureSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureSettings&&(identical(other.autoCapture, _this.autoCapture) || other.autoCapture == _this.autoCapture)&&(identical(other.session, _this.session) || other.session == _this.session)&&(identical(other.guide, _this.guide) || other.guide == _this.guide)&&(identical(other.light, _this.light) || other.light == _this.light)&&(identical(other.grid, _this.grid) || other.grid == _this.grid)&&(identical(other.look, _this.look) || other.look == _this.look)&&(identical(other.findImportEdges, _this.findImportEdges) || other.findImportEdges == _this.findImportEdges)&&(identical(other.rightPageFirst, _this.rightPageFirst) || other.rightPageFirst == _this.rightPageFirst)&&(identical(other.introduced, _this.introduced) || other.introduced == _this.introduced)&&(identical(other.cardLayout, _this.cardLayout) || other.cardLayout == _this.cardLayout));
}


@override
int get hashCode {
  final _this = this as CaptureSettings;
  return Object.hash(runtimeType,_this.autoCapture,_this.session,_this.guide,_this.light,_this.grid,_this.look,_this.findImportEdges,_this.rightPageFirst,_this.introduced,_this.cardLayout);
}

@override
String toString() {
  final _this = this as CaptureSettings;
  return 'CaptureSettings(autoCapture: ${_this.autoCapture}, session: ${_this.session}, guide: ${_this.guide}, light: ${_this.light}, grid: ${_this.grid}, look: ${_this.look}, findImportEdges: ${_this.findImportEdges}, rightPageFirst: ${_this.rightPageFirst}, introduced: ${_this.introduced}, cardLayout: ${_this.cardLayout})';
}


}

/// @nodoc
abstract mixin class $CaptureSettingsCopyWith<$Res>  {
  factory $CaptureSettingsCopyWith(CaptureSettings value, $Res Function(CaptureSettings) _then) = _$CaptureSettingsCopyWithImpl;
@useResult
$Res call({
 bool autoCapture, SessionMode session, CaptureGuide guide, LightMode light, bool grid, PageLook look, bool findImportEdges, bool? rightPageFirst, bool introduced, CardLayout cardLayout
});




}
/// @nodoc
class _$CaptureSettingsCopyWithImpl<$Res>
    implements $CaptureSettingsCopyWith<$Res> {
  _$CaptureSettingsCopyWithImpl(this._self, this._then);

  final CaptureSettings _self;
  final $Res Function(CaptureSettings) _then;

/// Create a copy of CaptureSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? autoCapture = null,Object? session = null,Object? guide = null,Object? light = null,Object? grid = null,Object? look = null,Object? findImportEdges = null,Object? rightPageFirst = freezed,Object? introduced = null,Object? cardLayout = null,}) {
  return _then(CaptureSettings(
autoCapture: null == autoCapture ? _self.autoCapture : autoCapture // ignore: cast_nullable_to_non_nullable
as bool,session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as SessionMode,guide: null == guide ? _self.guide : guide // ignore: cast_nullable_to_non_nullable
as CaptureGuide,light: null == light ? _self.light : light // ignore: cast_nullable_to_non_nullable
as LightMode,grid: null == grid ? _self.grid : grid // ignore: cast_nullable_to_non_nullable
as bool,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,findImportEdges: null == findImportEdges ? _self.findImportEdges : findImportEdges // ignore: cast_nullable_to_non_nullable
as bool,rightPageFirst: freezed == rightPageFirst ? _self.rightPageFirst : rightPageFirst // ignore: cast_nullable_to_non_nullable
as bool?,introduced: null == introduced ? _self.introduced : introduced // ignore: cast_nullable_to_non_nullable
as bool,cardLayout: null == cardLayout ? _self.cardLayout : cardLayout // ignore: cast_nullable_to_non_nullable
as CardLayout,
  ));
}

}


/// Adds pattern-matching-related methods to [CaptureSettings].
extension CaptureSettingsPatterns on CaptureSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaptureSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaptureSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaptureSettings value)  $default,){
final _that = this;
switch (_that) {
case _CaptureSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaptureSettings value)?  $default,){
final _that = this;
switch (_that) {
case _CaptureSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool autoCapture,  SessionMode session,  CaptureGuide guide,  LightMode light,  bool grid,  PageLook look,  bool findImportEdges,  bool? rightPageFirst,  bool introduced,  CardLayout cardLayout)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaptureSettings() when $default != null:
return $default(_that.autoCapture,_that.session,_that.guide,_that.light,_that.grid,_that.look,_that.findImportEdges,_that.rightPageFirst,_that.introduced,_that.cardLayout);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool autoCapture,  SessionMode session,  CaptureGuide guide,  LightMode light,  bool grid,  PageLook look,  bool findImportEdges,  bool? rightPageFirst,  bool introduced,  CardLayout cardLayout)  $default,) {final _that = this;
switch (_that) {
case _CaptureSettings():
return $default(_that.autoCapture,_that.session,_that.guide,_that.light,_that.grid,_that.look,_that.findImportEdges,_that.rightPageFirst,_that.introduced,_that.cardLayout);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool autoCapture,  SessionMode session,  CaptureGuide guide,  LightMode light,  bool grid,  PageLook look,  bool findImportEdges,  bool? rightPageFirst,  bool introduced,  CardLayout cardLayout)?  $default,) {final _that = this;
switch (_that) {
case _CaptureSettings() when $default != null:
return $default(_that.autoCapture,_that.session,_that.guide,_that.light,_that.grid,_that.look,_that.findImportEdges,_that.rightPageFirst,_that.introduced,_that.cardLayout);case _:
  return null;

}
}

}

/// @nodoc


class _CaptureSettings implements CaptureSettings {
  const _CaptureSettings({this.autoCapture = false, this.session = SessionMode.oneDocument, this.guide = CaptureGuide.document, this.light = LightMode.auto, this.grid = false, this.look = PageLook.cleanColour, this.findImportEdges = true, this.rightPageFirst, this.introduced = false, this.cardLayout = CardLayout.oneSheet});
  

@override@JsonKey() final  bool autoCapture;
@override@JsonKey() final  SessionMode session;
@override@JsonKey() final  CaptureGuide guide;
@override@JsonKey() final  LightMode light;
@override@JsonKey() final  bool grid;
@override@JsonKey() final  PageLook look;
@override@JsonKey() final  bool findImportEdges;
@override final  bool? rightPageFirst;
@override@JsonKey() final  bool introduced;
@override@JsonKey() final  CardLayout cardLayout;

/// Create a copy of CaptureSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaptureSettingsCopyWith<_CaptureSettings> get copyWith => __$CaptureSettingsCopyWithImpl<_CaptureSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaptureSettings&&(identical(other.autoCapture, autoCapture) || other.autoCapture == autoCapture)&&(identical(other.session, session) || other.session == session)&&(identical(other.guide, guide) || other.guide == guide)&&(identical(other.light, light) || other.light == light)&&(identical(other.grid, grid) || other.grid == grid)&&(identical(other.look, look) || other.look == look)&&(identical(other.findImportEdges, findImportEdges) || other.findImportEdges == findImportEdges)&&(identical(other.rightPageFirst, rightPageFirst) || other.rightPageFirst == rightPageFirst)&&(identical(other.introduced, introduced) || other.introduced == introduced)&&(identical(other.cardLayout, cardLayout) || other.cardLayout == cardLayout));
}


@override
int get hashCode {
    return Object.hash(runtimeType,autoCapture,session,guide,light,grid,look,findImportEdges,rightPageFirst,introduced,cardLayout);
}

@override
String toString() {
    return 'CaptureSettings(autoCapture: $autoCapture, session: $session, guide: $guide, light: $light, grid: $grid, look: $look, findImportEdges: $findImportEdges, rightPageFirst: $rightPageFirst, introduced: $introduced, cardLayout: $cardLayout)';
}


}

/// @nodoc
abstract mixin class _$CaptureSettingsCopyWith<$Res> implements $CaptureSettingsCopyWith<$Res> {
  factory _$CaptureSettingsCopyWith(_CaptureSettings value, $Res Function(_CaptureSettings) _then) = __$CaptureSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool autoCapture, SessionMode session, CaptureGuide guide, LightMode light, bool grid, PageLook look, bool findImportEdges, bool? rightPageFirst, bool introduced, CardLayout cardLayout
});




}
/// @nodoc
class __$CaptureSettingsCopyWithImpl<$Res>
    implements _$CaptureSettingsCopyWith<$Res> {
  __$CaptureSettingsCopyWithImpl(this._self, this._then);

  final _CaptureSettings _self;
  final $Res Function(_CaptureSettings) _then;

/// Create a copy of CaptureSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? autoCapture = null,Object? session = null,Object? guide = null,Object? light = null,Object? grid = null,Object? look = null,Object? findImportEdges = null,Object? rightPageFirst = freezed,Object? introduced = null,Object? cardLayout = null,}) {
  return _then(_CaptureSettings(
autoCapture: null == autoCapture ? _self.autoCapture : autoCapture // ignore: cast_nullable_to_non_nullable
as bool,session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as SessionMode,guide: null == guide ? _self.guide : guide // ignore: cast_nullable_to_non_nullable
as CaptureGuide,light: null == light ? _self.light : light // ignore: cast_nullable_to_non_nullable
as LightMode,grid: null == grid ? _self.grid : grid // ignore: cast_nullable_to_non_nullable
as bool,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,findImportEdges: null == findImportEdges ? _self.findImportEdges : findImportEdges // ignore: cast_nullable_to_non_nullable
as bool,rightPageFirst: freezed == rightPageFirst ? _self.rightPageFirst : rightPageFirst // ignore: cast_nullable_to_non_nullable
as bool?,introduced: null == introduced ? _self.introduced : introduced // ignore: cast_nullable_to_non_nullable
as bool,cardLayout: null == cardLayout ? _self.cardLayout : cardLayout // ignore: cast_nullable_to_non_nullable
as CardLayout,
  ));
}


}

// dart format on
