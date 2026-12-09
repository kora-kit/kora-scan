// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'combine_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CombineState {

 CombinePhase get phase; int get done; int get total; bool get cancelling; int get created; int? get ticket; CombineFailure? get failure;
/// Create a copy of CombineState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CombineStateCopyWith<CombineState> get copyWith => _$CombineStateCopyWithImpl<CombineState>(this as CombineState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CombineState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CombineState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.created, _this.created) || other.created == _this.created)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as CombineState;
  return Object.hash(runtimeType,_this.phase,_this.done,_this.total,_this.cancelling,_this.created,_this.ticket,_this.failure);
}

@override
String toString() {
  final _this = this as CombineState;
  return 'CombineState(phase: ${_this.phase}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, created: ${_this.created}, ticket: ${_this.ticket}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $CombineStateCopyWith<$Res>  {
  factory $CombineStateCopyWith(CombineState value, $Res Function(CombineState) _then) = _$CombineStateCopyWithImpl;
@useResult
$Res call({
 CombinePhase phase, int done, int total, bool cancelling, int created, int? ticket, CombineFailure? failure
});




}
/// @nodoc
class _$CombineStateCopyWithImpl<$Res>
    implements $CombineStateCopyWith<$Res> {
  _$CombineStateCopyWithImpl(this._self, this._then);

  final CombineState _self;
  final $Res Function(CombineState) _then;

/// Create a copy of CombineState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? created = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(CombineState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CombinePhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as int,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CombineFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [CombineState].
extension CombineStatePatterns on CombineState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CombineState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CombineState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CombineState value)  $default,){
final _that = this;
switch (_that) {
case _CombineState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CombineState value)?  $default,){
final _that = this;
switch (_that) {
case _CombineState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CombinePhase phase,  int done,  int total,  bool cancelling,  int created,  int? ticket,  CombineFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CombineState() when $default != null:
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.created,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CombinePhase phase,  int done,  int total,  bool cancelling,  int created,  int? ticket,  CombineFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _CombineState():
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.created,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CombinePhase phase,  int done,  int total,  bool cancelling,  int created,  int? ticket,  CombineFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _CombineState() when $default != null:
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.created,_that.ticket,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _CombineState implements CombineState {
  const _CombineState({this.phase = CombinePhase.idle, this.done = 0, this.total = 0, this.cancelling = false, this.created = 0, this.ticket, this.failure});
  

@override@JsonKey() final  CombinePhase phase;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override@JsonKey() final  int created;
@override final  int? ticket;
@override final  CombineFailure? failure;

/// Create a copy of CombineState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CombineStateCopyWith<_CombineState> get copyWith => __$CombineStateCopyWithImpl<_CombineState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CombineState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.created, created) || other.created == created)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,done,total,cancelling,created,ticket,failure);
}

@override
String toString() {
    return 'CombineState(phase: $phase, done: $done, total: $total, cancelling: $cancelling, created: $created, ticket: $ticket, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$CombineStateCopyWith<$Res> implements $CombineStateCopyWith<$Res> {
  factory _$CombineStateCopyWith(_CombineState value, $Res Function(_CombineState) _then) = __$CombineStateCopyWithImpl;
@override @useResult
$Res call({
 CombinePhase phase, int done, int total, bool cancelling, int created, int? ticket, CombineFailure? failure
});




}
/// @nodoc
class __$CombineStateCopyWithImpl<$Res>
    implements _$CombineStateCopyWith<$Res> {
  __$CombineStateCopyWithImpl(this._self, this._then);

  final _CombineState _self;
  final $Res Function(_CombineState) _then;

/// Create a copy of CombineState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? created = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(_CombineState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CombinePhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as int,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CombineFailure?,
  ));
}


}

// dart format on
