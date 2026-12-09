// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'signature_photo_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignaturePhotoState {

 PhotoSource get source; PhotoPhase get phase; String? get path; double get strength; InkColour get ink; InkRegion? get crop; LiftedSignature? get lifted; SignFailure? get failure; bool get shotFailed; bool get busy; bool get saving;
/// Create a copy of SignaturePhotoState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignaturePhotoStateCopyWith<SignaturePhotoState> get copyWith => _$SignaturePhotoStateCopyWithImpl<SignaturePhotoState>(this as SignaturePhotoState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SignaturePhotoState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignaturePhotoState&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.strength, _this.strength) || other.strength == _this.strength)&&(identical(other.ink, _this.ink) || other.ink == _this.ink)&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.lifted, _this.lifted) || other.lifted == _this.lifted)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.shotFailed, _this.shotFailed) || other.shotFailed == _this.shotFailed)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.saving, _this.saving) || other.saving == _this.saving));
}


@override
int get hashCode {
  final _this = this as SignaturePhotoState;
  return Object.hash(runtimeType,_this.source,_this.phase,_this.path,_this.strength,_this.ink,_this.crop,_this.lifted,_this.failure,_this.shotFailed,_this.busy,_this.saving);
}

@override
String toString() {
  final _this = this as SignaturePhotoState;
  return 'SignaturePhotoState(source: ${_this.source}, phase: ${_this.phase}, path: ${_this.path}, strength: ${_this.strength}, ink: ${_this.ink}, crop: ${_this.crop}, lifted: ${_this.lifted}, failure: ${_this.failure}, shotFailed: ${_this.shotFailed}, busy: ${_this.busy}, saving: ${_this.saving})';
}


}

/// @nodoc
abstract mixin class $SignaturePhotoStateCopyWith<$Res>  {
  factory $SignaturePhotoStateCopyWith(SignaturePhotoState value, $Res Function(SignaturePhotoState) _then) = _$SignaturePhotoStateCopyWithImpl;
@useResult
$Res call({
 PhotoSource source, PhotoPhase phase, String? path, double strength, InkColour ink, InkRegion? crop, LiftedSignature? lifted, SignFailure? failure, bool shotFailed, bool busy, bool saving
});




}
/// @nodoc
class _$SignaturePhotoStateCopyWithImpl<$Res>
    implements $SignaturePhotoStateCopyWith<$Res> {
  _$SignaturePhotoStateCopyWithImpl(this._self, this._then);

  final SignaturePhotoState _self;
  final $Res Function(SignaturePhotoState) _then;

/// Create a copy of SignaturePhotoState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? phase = null,Object? path = freezed,Object? strength = null,Object? ink = null,Object? crop = freezed,Object? lifted = freezed,Object? failure = freezed,Object? shotFailed = null,Object? busy = null,Object? saving = null,}) {
  return _then(SignaturePhotoState(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PhotoSource,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PhotoPhase,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as double,ink: null == ink ? _self.ink : ink // ignore: cast_nullable_to_non_nullable
as InkColour,crop: freezed == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as InkRegion?,lifted: freezed == lifted ? _self.lifted : lifted // ignore: cast_nullable_to_non_nullable
as LiftedSignature?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as SignFailure?,shotFailed: null == shotFailed ? _self.shotFailed : shotFailed // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SignaturePhotoState].
extension SignaturePhotoStatePatterns on SignaturePhotoState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignaturePhotoState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignaturePhotoState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignaturePhotoState value)  $default,){
final _that = this;
switch (_that) {
case _SignaturePhotoState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignaturePhotoState value)?  $default,){
final _that = this;
switch (_that) {
case _SignaturePhotoState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PhotoSource source,  PhotoPhase phase,  String? path,  double strength,  InkColour ink,  InkRegion? crop,  LiftedSignature? lifted,  SignFailure? failure,  bool shotFailed,  bool busy,  bool saving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignaturePhotoState() when $default != null:
return $default(_that.source,_that.phase,_that.path,_that.strength,_that.ink,_that.crop,_that.lifted,_that.failure,_that.shotFailed,_that.busy,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PhotoSource source,  PhotoPhase phase,  String? path,  double strength,  InkColour ink,  InkRegion? crop,  LiftedSignature? lifted,  SignFailure? failure,  bool shotFailed,  bool busy,  bool saving)  $default,) {final _that = this;
switch (_that) {
case _SignaturePhotoState():
return $default(_that.source,_that.phase,_that.path,_that.strength,_that.ink,_that.crop,_that.lifted,_that.failure,_that.shotFailed,_that.busy,_that.saving);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PhotoSource source,  PhotoPhase phase,  String? path,  double strength,  InkColour ink,  InkRegion? crop,  LiftedSignature? lifted,  SignFailure? failure,  bool shotFailed,  bool busy,  bool saving)?  $default,) {final _that = this;
switch (_that) {
case _SignaturePhotoState() when $default != null:
return $default(_that.source,_that.phase,_that.path,_that.strength,_that.ink,_that.crop,_that.lifted,_that.failure,_that.shotFailed,_that.busy,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class _SignaturePhotoState implements SignaturePhotoState {
  const _SignaturePhotoState({required this.source, this.phase = PhotoPhase.starting, this.path, this.strength = defaultLiftStrength, this.ink = InkColour.black, this.crop, this.lifted, this.failure, this.shotFailed = false, this.busy = false, this.saving = false});
  

@override final  PhotoSource source;
@override@JsonKey() final  PhotoPhase phase;
@override final  String? path;
@override@JsonKey() final  double strength;
@override@JsonKey() final  InkColour ink;
@override final  InkRegion? crop;
@override final  LiftedSignature? lifted;
@override final  SignFailure? failure;
@override@JsonKey() final  bool shotFailed;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  bool saving;

/// Create a copy of SignaturePhotoState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignaturePhotoStateCopyWith<_SignaturePhotoState> get copyWith => __$SignaturePhotoStateCopyWithImpl<_SignaturePhotoState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignaturePhotoState&&(identical(other.source, source) || other.source == source)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.path, path) || other.path == path)&&(identical(other.strength, strength) || other.strength == strength)&&(identical(other.ink, ink) || other.ink == ink)&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.lifted, lifted) || other.lifted == lifted)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.shotFailed, shotFailed) || other.shotFailed == shotFailed)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,phase,path,strength,ink,crop,lifted,failure,shotFailed,busy,saving);
}

@override
String toString() {
    return 'SignaturePhotoState(source: $source, phase: $phase, path: $path, strength: $strength, ink: $ink, crop: $crop, lifted: $lifted, failure: $failure, shotFailed: $shotFailed, busy: $busy, saving: $saving)';
}


}

/// @nodoc
abstract mixin class _$SignaturePhotoStateCopyWith<$Res> implements $SignaturePhotoStateCopyWith<$Res> {
  factory _$SignaturePhotoStateCopyWith(_SignaturePhotoState value, $Res Function(_SignaturePhotoState) _then) = __$SignaturePhotoStateCopyWithImpl;
@override @useResult
$Res call({
 PhotoSource source, PhotoPhase phase, String? path, double strength, InkColour ink, InkRegion? crop, LiftedSignature? lifted, SignFailure? failure, bool shotFailed, bool busy, bool saving
});




}
/// @nodoc
class __$SignaturePhotoStateCopyWithImpl<$Res>
    implements _$SignaturePhotoStateCopyWith<$Res> {
  __$SignaturePhotoStateCopyWithImpl(this._self, this._then);

  final _SignaturePhotoState _self;
  final $Res Function(_SignaturePhotoState) _then;

/// Create a copy of SignaturePhotoState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? phase = null,Object? path = freezed,Object? strength = null,Object? ink = null,Object? crop = freezed,Object? lifted = freezed,Object? failure = freezed,Object? shotFailed = null,Object? busy = null,Object? saving = null,}) {
  return _then(_SignaturePhotoState(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PhotoSource,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PhotoPhase,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as double,ink: null == ink ? _self.ink : ink // ignore: cast_nullable_to_non_nullable
as InkColour,crop: freezed == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as InkRegion?,lifted: freezed == lifted ? _self.lifted : lifted // ignore: cast_nullable_to_non_nullable
as LiftedSignature?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as SignFailure?,shotFailed: null == shotFailed ? _self.shotFailed : shotFailed // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
