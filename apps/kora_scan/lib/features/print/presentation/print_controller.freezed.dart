// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'print_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrintState {

 PrintPhase get phase; int get done; int get total; bool get cancelling; bool get sent; int? get ticket; PrintFailure? get failure;
/// Create a copy of PrintState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintStateCopyWith<PrintState> get copyWith => _$PrintStateCopyWithImpl<PrintState>(this as PrintState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PrintState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as PrintState;
  return Object.hash(runtimeType,_this.phase,_this.done,_this.total,_this.cancelling,_this.sent,_this.ticket,_this.failure);
}

@override
String toString() {
  final _this = this as PrintState;
  return 'PrintState(phase: ${_this.phase}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, sent: ${_this.sent}, ticket: ${_this.ticket}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $PrintStateCopyWith<$Res>  {
  factory $PrintStateCopyWith(PrintState value, $Res Function(PrintState) _then) = _$PrintStateCopyWithImpl;
@useResult
$Res call({
 PrintPhase phase, int done, int total, bool cancelling, bool sent, int? ticket, PrintFailure? failure
});




}
/// @nodoc
class _$PrintStateCopyWithImpl<$Res>
    implements $PrintStateCopyWith<$Res> {
  _$PrintStateCopyWithImpl(this._self, this._then);

  final PrintState _self;
  final $Res Function(PrintState) _then;

/// Create a copy of PrintState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? sent = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(PrintState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PrintPhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PrintFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [PrintState].
extension PrintStatePatterns on PrintState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintState value)  $default,){
final _that = this;
switch (_that) {
case _PrintState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintState value)?  $default,){
final _that = this;
switch (_that) {
case _PrintState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PrintPhase phase,  int done,  int total,  bool cancelling,  bool sent,  int? ticket,  PrintFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintState() when $default != null:
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.sent,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PrintPhase phase,  int done,  int total,  bool cancelling,  bool sent,  int? ticket,  PrintFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _PrintState():
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.sent,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PrintPhase phase,  int done,  int total,  bool cancelling,  bool sent,  int? ticket,  PrintFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _PrintState() when $default != null:
return $default(_that.phase,_that.done,_that.total,_that.cancelling,_that.sent,_that.ticket,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _PrintState implements PrintState {
  const _PrintState({this.phase = PrintPhase.idle, this.done = 0, this.total = 0, this.cancelling = false, this.sent = false, this.ticket, this.failure});
  

@override@JsonKey() final  PrintPhase phase;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override@JsonKey() final  bool sent;
@override final  int? ticket;
@override final  PrintFailure? failure;

/// Create a copy of PrintState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintStateCopyWith<_PrintState> get copyWith => __$PrintStateCopyWithImpl<_PrintState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,done,total,cancelling,sent,ticket,failure);
}

@override
String toString() {
    return 'PrintState(phase: $phase, done: $done, total: $total, cancelling: $cancelling, sent: $sent, ticket: $ticket, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PrintStateCopyWith<$Res> implements $PrintStateCopyWith<$Res> {
  factory _$PrintStateCopyWith(_PrintState value, $Res Function(_PrintState) _then) = __$PrintStateCopyWithImpl;
@override @useResult
$Res call({
 PrintPhase phase, int done, int total, bool cancelling, bool sent, int? ticket, PrintFailure? failure
});




}
/// @nodoc
class __$PrintStateCopyWithImpl<$Res>
    implements _$PrintStateCopyWith<$Res> {
  __$PrintStateCopyWithImpl(this._self, this._then);

  final _PrintState _self;
  final $Res Function(_PrintState) _then;

/// Create a copy of PrintState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? sent = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(_PrintState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PrintPhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PrintFailure?,
  ));
}


}

// dart format on
