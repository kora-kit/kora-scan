// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lock_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LockState {

 bool get ready; bool get on; LockDelay get delay; bool get locked; bool get covered; bool get available;
/// Create a copy of LockState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LockStateCopyWith<LockState> get copyWith => _$LockStateCopyWithImpl<LockState>(this as LockState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LockState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LockState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.on, _this.on) || other.on == _this.on)&&(identical(other.delay, _this.delay) || other.delay == _this.delay)&&(identical(other.locked, _this.locked) || other.locked == _this.locked)&&(identical(other.covered, _this.covered) || other.covered == _this.covered)&&(identical(other.available, _this.available) || other.available == _this.available));
}


@override
int get hashCode {
  final _this = this as LockState;
  return Object.hash(runtimeType,_this.ready,_this.on,_this.delay,_this.locked,_this.covered,_this.available);
}

@override
String toString() {
  final _this = this as LockState;
  return 'LockState(ready: ${_this.ready}, on: ${_this.on}, delay: ${_this.delay}, locked: ${_this.locked}, covered: ${_this.covered}, available: ${_this.available})';
}


}

/// @nodoc
abstract mixin class $LockStateCopyWith<$Res>  {
  factory $LockStateCopyWith(LockState value, $Res Function(LockState) _then) = _$LockStateCopyWithImpl;
@useResult
$Res call({
 bool ready, bool on, LockDelay delay, bool locked, bool covered, bool available
});




}
/// @nodoc
class _$LockStateCopyWithImpl<$Res>
    implements $LockStateCopyWith<$Res> {
  _$LockStateCopyWithImpl(this._self, this._then);

  final LockState _self;
  final $Res Function(LockState) _then;

/// Create a copy of LockState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? on = null,Object? delay = null,Object? locked = null,Object? covered = null,Object? available = null,}) {
  return _then(LockState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,on: null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,delay: null == delay ? _self.delay : delay // ignore: cast_nullable_to_non_nullable
as LockDelay,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LockState].
extension LockStatePatterns on LockState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LockState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LockState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LockState value)  $default,){
final _that = this;
switch (_that) {
case _LockState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LockState value)?  $default,){
final _that = this;
switch (_that) {
case _LockState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  bool on,  LockDelay delay,  bool locked,  bool covered,  bool available)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LockState() when $default != null:
return $default(_that.ready,_that.on,_that.delay,_that.locked,_that.covered,_that.available);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  bool on,  LockDelay delay,  bool locked,  bool covered,  bool available)  $default,) {final _that = this;
switch (_that) {
case _LockState():
return $default(_that.ready,_that.on,_that.delay,_that.locked,_that.covered,_that.available);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  bool on,  LockDelay delay,  bool locked,  bool covered,  bool available)?  $default,) {final _that = this;
switch (_that) {
case _LockState() when $default != null:
return $default(_that.ready,_that.on,_that.delay,_that.locked,_that.covered,_that.available);case _:
  return null;

}
}

}

/// @nodoc


class _LockState extends LockState {
  const _LockState({this.ready = false, this.on = false, this.delay = LockDelay.atOnce, this.locked = true, this.covered = false, this.available = false}): super._();
  

@override@JsonKey() final  bool ready;
@override@JsonKey() final  bool on;
@override@JsonKey() final  LockDelay delay;
@override@JsonKey() final  bool locked;
@override@JsonKey() final  bool covered;
@override@JsonKey() final  bool available;

/// Create a copy of LockState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LockStateCopyWith<_LockState> get copyWith => __$LockStateCopyWithImpl<_LockState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LockState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.on, on) || other.on == on)&&(identical(other.delay, delay) || other.delay == delay)&&(identical(other.locked, locked) || other.locked == locked)&&(identical(other.covered, covered) || other.covered == covered)&&(identical(other.available, available) || other.available == available));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,on,delay,locked,covered,available);
}

@override
String toString() {
    return 'LockState(ready: $ready, on: $on, delay: $delay, locked: $locked, covered: $covered, available: $available)';
}


}

/// @nodoc
abstract mixin class _$LockStateCopyWith<$Res> implements $LockStateCopyWith<$Res> {
  factory _$LockStateCopyWith(_LockState value, $Res Function(_LockState) _then) = __$LockStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, bool on, LockDelay delay, bool locked, bool covered, bool available
});




}
/// @nodoc
class __$LockStateCopyWithImpl<$Res>
    implements _$LockStateCopyWith<$Res> {
  __$LockStateCopyWithImpl(this._self, this._then);

  final _LockState _self;
  final $Res Function(_LockState) _then;

/// Create a copy of LockState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? on = null,Object? delay = null,Object? locked = null,Object? covered = null,Object? available = null,}) {
  return _then(_LockState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,on: null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,delay: null == delay ? _self.delay : delay // ignore: cast_nullable_to_non_nullable
as LockDelay,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
