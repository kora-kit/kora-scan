// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'print_many_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrintManyState {

 PrintManyPhase get phase; int get index; int get count; int get done; int get total; int get sent; bool get cancelling; int? get ticket; PrintFailure? get failure; String? get failedTitle;
/// Create a copy of PrintManyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintManyStateCopyWith<PrintManyState> get copyWith => _$PrintManyStateCopyWithImpl<PrintManyState>(this as PrintManyState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PrintManyState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintManyState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failedTitle, _this.failedTitle) || other.failedTitle == _this.failedTitle));
}


@override
int get hashCode {
  final _this = this as PrintManyState;
  return Object.hash(runtimeType,_this.phase,_this.index,_this.count,_this.done,_this.total,_this.sent,_this.cancelling,_this.ticket,_this.failure,_this.failedTitle);
}

@override
String toString() {
  final _this = this as PrintManyState;
  return 'PrintManyState(phase: ${_this.phase}, index: ${_this.index}, count: ${_this.count}, done: ${_this.done}, total: ${_this.total}, sent: ${_this.sent}, cancelling: ${_this.cancelling}, ticket: ${_this.ticket}, failure: ${_this.failure}, failedTitle: ${_this.failedTitle})';
}


}

/// @nodoc
abstract mixin class $PrintManyStateCopyWith<$Res>  {
  factory $PrintManyStateCopyWith(PrintManyState value, $Res Function(PrintManyState) _then) = _$PrintManyStateCopyWithImpl;
@useResult
$Res call({
 PrintManyPhase phase, int index, int count, int done, int total, int sent, bool cancelling, int? ticket, PrintFailure? failure, String? failedTitle
});




}
/// @nodoc
class _$PrintManyStateCopyWithImpl<$Res>
    implements $PrintManyStateCopyWith<$Res> {
  _$PrintManyStateCopyWithImpl(this._self, this._then);

  final PrintManyState _self;
  final $Res Function(PrintManyState) _then;

/// Create a copy of PrintManyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? index = null,Object? count = null,Object? done = null,Object? total = null,Object? sent = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? failedTitle = freezed,}) {
  return _then(PrintManyState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PrintManyPhase,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PrintFailure?,failedTitle: freezed == failedTitle ? _self.failedTitle : failedTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PrintManyState].
extension PrintManyStatePatterns on PrintManyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintManyState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintManyState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintManyState value)  $default,){
final _that = this;
switch (_that) {
case _PrintManyState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintManyState value)?  $default,){
final _that = this;
switch (_that) {
case _PrintManyState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PrintManyPhase phase,  int index,  int count,  int done,  int total,  int sent,  bool cancelling,  int? ticket,  PrintFailure? failure,  String? failedTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintManyState() when $default != null:
return $default(_that.phase,_that.index,_that.count,_that.done,_that.total,_that.sent,_that.cancelling,_that.ticket,_that.failure,_that.failedTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PrintManyPhase phase,  int index,  int count,  int done,  int total,  int sent,  bool cancelling,  int? ticket,  PrintFailure? failure,  String? failedTitle)  $default,) {final _that = this;
switch (_that) {
case _PrintManyState():
return $default(_that.phase,_that.index,_that.count,_that.done,_that.total,_that.sent,_that.cancelling,_that.ticket,_that.failure,_that.failedTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PrintManyPhase phase,  int index,  int count,  int done,  int total,  int sent,  bool cancelling,  int? ticket,  PrintFailure? failure,  String? failedTitle)?  $default,) {final _that = this;
switch (_that) {
case _PrintManyState() when $default != null:
return $default(_that.phase,_that.index,_that.count,_that.done,_that.total,_that.sent,_that.cancelling,_that.ticket,_that.failure,_that.failedTitle);case _:
  return null;

}
}

}

/// @nodoc


class _PrintManyState implements PrintManyState {
  const _PrintManyState({this.phase = PrintManyPhase.idle, this.index = 0, this.count = 0, this.done = 0, this.total = 0, this.sent = 0, this.cancelling = false, this.ticket, this.failure, this.failedTitle});
  

@override@JsonKey() final  PrintManyPhase phase;
@override@JsonKey() final  int index;
@override@JsonKey() final  int count;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  int sent;
@override@JsonKey() final  bool cancelling;
@override final  int? ticket;
@override final  PrintFailure? failure;
@override final  String? failedTitle;

/// Create a copy of PrintManyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintManyStateCopyWith<_PrintManyState> get copyWith => __$PrintManyStateCopyWithImpl<_PrintManyState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintManyState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.index, index) || other.index == index)&&(identical(other.count, count) || other.count == count)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failedTitle, failedTitle) || other.failedTitle == failedTitle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,index,count,done,total,sent,cancelling,ticket,failure,failedTitle);
}

@override
String toString() {
    return 'PrintManyState(phase: $phase, index: $index, count: $count, done: $done, total: $total, sent: $sent, cancelling: $cancelling, ticket: $ticket, failure: $failure, failedTitle: $failedTitle)';
}


}

/// @nodoc
abstract mixin class _$PrintManyStateCopyWith<$Res> implements $PrintManyStateCopyWith<$Res> {
  factory _$PrintManyStateCopyWith(_PrintManyState value, $Res Function(_PrintManyState) _then) = __$PrintManyStateCopyWithImpl;
@override @useResult
$Res call({
 PrintManyPhase phase, int index, int count, int done, int total, int sent, bool cancelling, int? ticket, PrintFailure? failure, String? failedTitle
});




}
/// @nodoc
class __$PrintManyStateCopyWithImpl<$Res>
    implements _$PrintManyStateCopyWith<$Res> {
  __$PrintManyStateCopyWithImpl(this._self, this._then);

  final _PrintManyState _self;
  final $Res Function(_PrintManyState) _then;

/// Create a copy of PrintManyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? index = null,Object? count = null,Object? done = null,Object? total = null,Object? sent = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? failedTitle = freezed,}) {
  return _then(_PrintManyState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PrintManyPhase,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PrintFailure?,failedTitle: freezed == failedTitle ? _self.failedTitle : failedTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
