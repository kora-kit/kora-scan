// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flatten_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FlattenState {

 bool get ready; SignPage? get before; SignPage? get after; bool get showBefore; bool get working; bool get saved; FlattenFailure? get failure;
/// Create a copy of FlattenState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlattenStateCopyWith<FlattenState> get copyWith => _$FlattenStateCopyWithImpl<FlattenState>(this as FlattenState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FlattenState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlattenState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.before, _this.before) || other.before == _this.before)&&(identical(other.after, _this.after) || other.after == _this.after)&&(identical(other.showBefore, _this.showBefore) || other.showBefore == _this.showBefore)&&(identical(other.working, _this.working) || other.working == _this.working)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as FlattenState;
  return Object.hash(runtimeType,_this.ready,_this.before,_this.after,_this.showBefore,_this.working,_this.saved,_this.failure);
}

@override
String toString() {
  final _this = this as FlattenState;
  return 'FlattenState(ready: ${_this.ready}, before: ${_this.before}, after: ${_this.after}, showBefore: ${_this.showBefore}, working: ${_this.working}, saved: ${_this.saved}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $FlattenStateCopyWith<$Res>  {
  factory $FlattenStateCopyWith(FlattenState value, $Res Function(FlattenState) _then) = _$FlattenStateCopyWithImpl;
@useResult
$Res call({
 bool ready, SignPage? before, SignPage? after, bool showBefore, bool working, bool saved, FlattenFailure? failure
});




}
/// @nodoc
class _$FlattenStateCopyWithImpl<$Res>
    implements $FlattenStateCopyWith<$Res> {
  _$FlattenStateCopyWithImpl(this._self, this._then);

  final FlattenState _self;
  final $Res Function(FlattenState) _then;

/// Create a copy of FlattenState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? before = freezed,Object? after = freezed,Object? showBefore = null,Object? working = null,Object? saved = null,Object? failure = freezed,}) {
  return _then(FlattenState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as SignPage?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as SignPage?,showBefore: null == showBefore ? _self.showBefore : showBefore // ignore: cast_nullable_to_non_nullable
as bool,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FlattenFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [FlattenState].
extension FlattenStatePatterns on FlattenState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlattenState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlattenState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlattenState value)  $default,){
final _that = this;
switch (_that) {
case _FlattenState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlattenState value)?  $default,){
final _that = this;
switch (_that) {
case _FlattenState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  SignPage? before,  SignPage? after,  bool showBefore,  bool working,  bool saved,  FlattenFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlattenState() when $default != null:
return $default(_that.ready,_that.before,_that.after,_that.showBefore,_that.working,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  SignPage? before,  SignPage? after,  bool showBefore,  bool working,  bool saved,  FlattenFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _FlattenState():
return $default(_that.ready,_that.before,_that.after,_that.showBefore,_that.working,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  SignPage? before,  SignPage? after,  bool showBefore,  bool working,  bool saved,  FlattenFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _FlattenState() when $default != null:
return $default(_that.ready,_that.before,_that.after,_that.showBefore,_that.working,_that.saved,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _FlattenState extends FlattenState {
  const _FlattenState({this.ready = false, this.before, this.after, this.showBefore = false, this.working = false, this.saved = false, this.failure}): super._();
  

@override@JsonKey() final  bool ready;
@override final  SignPage? before;
@override final  SignPage? after;
@override@JsonKey() final  bool showBefore;
@override@JsonKey() final  bool working;
@override@JsonKey() final  bool saved;
@override final  FlattenFailure? failure;

/// Create a copy of FlattenState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlattenStateCopyWith<_FlattenState> get copyWith => __$FlattenStateCopyWithImpl<_FlattenState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlattenState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.before, before) || other.before == before)&&(identical(other.after, after) || other.after == after)&&(identical(other.showBefore, showBefore) || other.showBefore == showBefore)&&(identical(other.working, working) || other.working == working)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,before,after,showBefore,working,saved,failure);
}

@override
String toString() {
    return 'FlattenState(ready: $ready, before: $before, after: $after, showBefore: $showBefore, working: $working, saved: $saved, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$FlattenStateCopyWith<$Res> implements $FlattenStateCopyWith<$Res> {
  factory _$FlattenStateCopyWith(_FlattenState value, $Res Function(_FlattenState) _then) = __$FlattenStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, SignPage? before, SignPage? after, bool showBefore, bool working, bool saved, FlattenFailure? failure
});




}
/// @nodoc
class __$FlattenStateCopyWithImpl<$Res>
    implements _$FlattenStateCopyWith<$Res> {
  __$FlattenStateCopyWithImpl(this._self, this._then);

  final _FlattenState _self;
  final $Res Function(_FlattenState) _then;

/// Create a copy of FlattenState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? before = freezed,Object? after = freezed,Object? showBefore = null,Object? working = null,Object? saved = null,Object? failure = freezed,}) {
  return _then(_FlattenState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as SignPage?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as SignPage?,showBefore: null == showBefore ? _self.showBefore : showBefore // ignore: cast_nullable_to_non_nullable
as bool,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FlattenFailure?,
  ));
}


}

// dart format on
