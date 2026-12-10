// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignState {

 SignPhase get phase; int get pageIndex; List<SignPlacement> get placements; int? get selected; int get done; int get total; bool get cancelling; int? get ticket; SignFailure? get failure; DrawnSignature? get drawn; List<List<SignPlacement>> get history;
/// Create a copy of SignState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignStateCopyWith<SignState> get copyWith => _$SignStateCopyWithImpl<SignState>(this as SignState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SignState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&const DeepCollectionEquality().equals(other.placements, _this.placements)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.drawn, _this.drawn) || other.drawn == _this.drawn)&&const DeepCollectionEquality().equals(other.history, _this.history));
}


@override
int get hashCode {
  final _this = this as SignState;
  return Object.hash(runtimeType,_this.phase,_this.pageIndex,const DeepCollectionEquality().hash(_this.placements),_this.selected,_this.done,_this.total,_this.cancelling,_this.ticket,_this.failure,_this.drawn,const DeepCollectionEquality().hash(_this.history));
}

@override
String toString() {
  final _this = this as SignState;
  return 'SignState(phase: ${_this.phase}, pageIndex: ${_this.pageIndex}, placements: ${_this.placements}, selected: ${_this.selected}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, ticket: ${_this.ticket}, failure: ${_this.failure}, drawn: ${_this.drawn}, history: ${_this.history})';
}


}

/// @nodoc
abstract mixin class $SignStateCopyWith<$Res>  {
  factory $SignStateCopyWith(SignState value, $Res Function(SignState) _then) = _$SignStateCopyWithImpl;
@useResult
$Res call({
 SignPhase phase, int pageIndex, List<SignPlacement> placements, int? selected, int done, int total, bool cancelling, int? ticket, SignFailure? failure, DrawnSignature? drawn, List<List<SignPlacement>> history
});




}
/// @nodoc
class _$SignStateCopyWithImpl<$Res>
    implements $SignStateCopyWith<$Res> {
  _$SignStateCopyWithImpl(this._self, this._then);

  final SignState _self;
  final $Res Function(SignState) _then;

/// Create a copy of SignState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? pageIndex = null,Object? placements = null,Object? selected = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? drawn = freezed,Object? history = null,}) {
  return _then(SignState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SignPhase,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,placements: null == placements ? _self.placements : placements // ignore: cast_nullable_to_non_nullable
as List<SignPlacement>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as SignFailure?,drawn: freezed == drawn ? _self.drawn : drawn // ignore: cast_nullable_to_non_nullable
as DrawnSignature?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<List<SignPlacement>>,
  ));
}

}


/// Adds pattern-matching-related methods to [SignState].
extension SignStatePatterns on SignState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignState value)  $default,){
final _that = this;
switch (_that) {
case _SignState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignState value)?  $default,){
final _that = this;
switch (_that) {
case _SignState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SignPhase phase,  int pageIndex,  List<SignPlacement> placements,  int? selected,  int done,  int total,  bool cancelling,  int? ticket,  SignFailure? failure,  DrawnSignature? drawn,  List<List<SignPlacement>> history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignState() when $default != null:
return $default(_that.phase,_that.pageIndex,_that.placements,_that.selected,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.drawn,_that.history);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SignPhase phase,  int pageIndex,  List<SignPlacement> placements,  int? selected,  int done,  int total,  bool cancelling,  int? ticket,  SignFailure? failure,  DrawnSignature? drawn,  List<List<SignPlacement>> history)  $default,) {final _that = this;
switch (_that) {
case _SignState():
return $default(_that.phase,_that.pageIndex,_that.placements,_that.selected,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.drawn,_that.history);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SignPhase phase,  int pageIndex,  List<SignPlacement> placements,  int? selected,  int done,  int total,  bool cancelling,  int? ticket,  SignFailure? failure,  DrawnSignature? drawn,  List<List<SignPlacement>> history)?  $default,) {final _that = this;
switch (_that) {
case _SignState() when $default != null:
return $default(_that.phase,_that.pageIndex,_that.placements,_that.selected,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.drawn,_that.history);case _:
  return null;

}
}

}

/// @nodoc


class _SignState implements SignState {
  const _SignState({this.phase = SignPhase.editing, this.pageIndex = 0,  List<SignPlacement> placements = const <SignPlacement>[], this.selected, this.done = 0, this.total = 0, this.cancelling = false, this.ticket, this.failure, this.drawn,  List<List<SignPlacement>> history = const <List<SignPlacement>>[]}): _placements = placements,_history = history;
  

@override@JsonKey() final  SignPhase phase;
@override@JsonKey() final  int pageIndex;
 final  List<SignPlacement> _placements;
@override@JsonKey() List<SignPlacement> get placements {
  if (_placements is EqualUnmodifiableListView) return _placements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_placements);
}

@override final  int? selected;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override final  int? ticket;
@override final  SignFailure? failure;
@override final  DrawnSignature? drawn;
 final  List<List<SignPlacement>> _history;
@override@JsonKey() List<List<SignPlacement>> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}


/// Create a copy of SignState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignStateCopyWith<_SignState> get copyWith => __$SignStateCopyWithImpl<_SignState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&const DeepCollectionEquality().equals(other.placements, _placements)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.drawn, drawn) || other.drawn == drawn)&&const DeepCollectionEquality().equals(other.history, _history));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,pageIndex,const DeepCollectionEquality().hash(_placements),selected,done,total,cancelling,ticket,failure,drawn,const DeepCollectionEquality().hash(_history));
}

@override
String toString() {
    return 'SignState(phase: $phase, pageIndex: $pageIndex, placements: $placements, selected: $selected, done: $done, total: $total, cancelling: $cancelling, ticket: $ticket, failure: $failure, drawn: $drawn, history: $history)';
}


}

/// @nodoc
abstract mixin class _$SignStateCopyWith<$Res> implements $SignStateCopyWith<$Res> {
  factory _$SignStateCopyWith(_SignState value, $Res Function(_SignState) _then) = __$SignStateCopyWithImpl;
@override @useResult
$Res call({
 SignPhase phase, int pageIndex, List<SignPlacement> placements, int? selected, int done, int total, bool cancelling, int? ticket, SignFailure? failure, DrawnSignature? drawn, List<List<SignPlacement>> history
});




}
/// @nodoc
class __$SignStateCopyWithImpl<$Res>
    implements _$SignStateCopyWith<$Res> {
  __$SignStateCopyWithImpl(this._self, this._then);

  final _SignState _self;
  final $Res Function(_SignState) _then;

/// Create a copy of SignState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? pageIndex = null,Object? placements = null,Object? selected = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? drawn = freezed,Object? history = null,}) {
  return _then(_SignState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SignPhase,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,placements: null == placements ? _self._placements : placements // ignore: cast_nullable_to_non_nullable
as List<SignPlacement>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as SignFailure?,drawn: freezed == drawn ? _self.drawn : drawn // ignore: cast_nullable_to_non_nullable
as DrawnSignature?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<List<SignPlacement>>,
  ));
}


}

// dart format on
