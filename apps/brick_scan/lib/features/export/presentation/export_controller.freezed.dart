// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportState {

 ExportPhase get phase; int get done; int get total; bool get cancelling; int? get ticket; ExportFailure? get failure; int? get smallestBytes; int? get targetBytes;
/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportStateCopyWith<ExportState> get copyWith => _$ExportStateCopyWithImpl<ExportState>(this as ExportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.smallestBytes, _this.smallestBytes) || other.smallestBytes == _this.smallestBytes)&&(identical(other.targetBytes, _this.targetBytes) || other.targetBytes == _this.targetBytes));
}


@override
int get hashCode {
  final _this = this as ExportState;
  return Object.hash(runtimeType,_this.phase,_this.done,_this.total,_this.cancelling,_this.ticket,_this.failure,_this.smallestBytes,_this.targetBytes);
}

@override
String toString() {
  final _this = this as ExportState;
  return 'ExportState(phase: ${_this.phase}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, ticket: ${_this.ticket}, failure: ${_this.failure}, smallestBytes: ${_this.smallestBytes}, targetBytes: ${_this.targetBytes})';
}


}

/// @nodoc
abstract mixin class $ExportStateCopyWith<$Res>  {
  factory $ExportStateCopyWith(ExportState value, $Res Function(ExportState) _then) = _$ExportStateCopyWithImpl;
@useResult
$Res call({
 ExportPhase phase, int done, int total, bool cancelling, int? ticket, ExportFailure? failure, int? smallestBytes, int? targetBytes
});




}
/// @nodoc
class _$ExportStateCopyWithImpl<$Res>
    implements $ExportStateCopyWith<$Res> {
  _$ExportStateCopyWithImpl(this._self, this._then);

  final ExportState _self;
  final $Res Function(ExportState) _then;

/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? smallestBytes = freezed,Object? targetBytes = freezed,}) {
  return _then(ExportState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ExportPhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ExportFailure?,smallestBytes: freezed == smallestBytes ? _self.smallestBytes : smallestBytes // ignore: cast_nullable_to_non_nullable
as int?,targetBytes: freezed == targetBytes ? _self.targetBytes : targetBytes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportState].
extension ExportStatePatterns on ExportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportState value)  $default,){
final _that = this;
switch (_that) {
case _ExportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportState value)?  $default,){
final _that = this;
switch (_that) {
case _ExportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportPhase phase,  int done,  int total,  bool cancelling,  int? ticket,  ExportFailure? failure,  int? smallestBytes,  int? targetBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportState() when $default != null:
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.smallestBytes,_that.targetBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportPhase phase,  int done,  int total,  bool cancelling,  int? ticket,  ExportFailure? failure,  int? smallestBytes,  int? targetBytes)  $default,) {final _that = this;
switch (_that) {
case _ExportState():
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.smallestBytes,_that.targetBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportPhase phase,  int done,  int total,  bool cancelling,  int? ticket,  ExportFailure? failure,  int? smallestBytes,  int? targetBytes)?  $default,) {final _that = this;
switch (_that) {
case _ExportState() when $default != null:
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.smallestBytes,_that.targetBytes);case _:
  return null;

}
}

}

/// @nodoc


class _ExportState implements ExportState {
  const _ExportState({this.phase = ExportPhase.idle, this.done = 0, this.total = 0, this.cancelling = false, this.ticket, this.failure, this.smallestBytes, this.targetBytes});
  

@override@JsonKey() final  ExportPhase phase;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override final  int? ticket;
@override final  ExportFailure? failure;
@override final  int? smallestBytes;
@override final  int? targetBytes;

/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportStateCopyWith<_ExportState> get copyWith => __$ExportStateCopyWithImpl<_ExportState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.smallestBytes, smallestBytes) || other.smallestBytes == smallestBytes)&&(identical(other.targetBytes, targetBytes) || other.targetBytes == targetBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,done,total,cancelling,ticket,failure,smallestBytes,targetBytes);
}

@override
String toString() {
    return 'ExportState(phase: $phase, done: $done, total: $total, cancelling: $cancelling, ticket: $ticket, failure: $failure, smallestBytes: $smallestBytes, targetBytes: $targetBytes)';
}


}

/// @nodoc
abstract mixin class _$ExportStateCopyWith<$Res> implements $ExportStateCopyWith<$Res> {
  factory _$ExportStateCopyWith(_ExportState value, $Res Function(_ExportState) _then) = __$ExportStateCopyWithImpl;
@override @useResult
$Res call({
 ExportPhase phase, int done, int total, bool cancelling, int? ticket, ExportFailure? failure, int? smallestBytes, int? targetBytes
});




}
/// @nodoc
class __$ExportStateCopyWithImpl<$Res>
    implements _$ExportStateCopyWith<$Res> {
  __$ExportStateCopyWithImpl(this._self, this._then);

  final _ExportState _self;
  final $Res Function(_ExportState) _then;

/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? smallestBytes = freezed,Object? targetBytes = freezed,}) {
  return _then(_ExportState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ExportPhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ExportFailure?,smallestBytes: freezed == smallestBytes ? _self.smallestBytes : smallestBytes // ignore: cast_nullable_to_non_nullable
as int?,targetBytes: freezed == targetBytes ? _self.targetBytes : targetBytes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
