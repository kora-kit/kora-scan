// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'redact_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RedactState {

 RedactPhase get phase; int get pageIndex; List<RedactBox> get boxes; int? get selected; int get done; int get total; bool get cancelling; int? get ticket; RedactFailure? get failure; List<List<RedactBox>> get history; RedactFound? get found;
/// Create a copy of RedactState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedactStateCopyWith<RedactState> get copyWith => _$RedactStateCopyWithImpl<RedactState>(this as RedactState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RedactState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedactState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&const DeepCollectionEquality().equals(other.boxes, _this.boxes)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&const DeepCollectionEquality().equals(other.history, _this.history)&&(identical(other.found, _this.found) || other.found == _this.found));
}


@override
int get hashCode {
  final _this = this as RedactState;
  return Object.hash(runtimeType,_this.phase,_this.pageIndex,const DeepCollectionEquality().hash(_this.boxes),_this.selected,_this.done,_this.total,_this.cancelling,_this.ticket,_this.failure,const DeepCollectionEquality().hash(_this.history),_this.found);
}

@override
String toString() {
  final _this = this as RedactState;
  return 'RedactState(phase: ${_this.phase}, pageIndex: ${_this.pageIndex}, boxes: ${_this.boxes}, selected: ${_this.selected}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, ticket: ${_this.ticket}, failure: ${_this.failure}, history: ${_this.history}, found: ${_this.found})';
}


}

/// @nodoc
abstract mixin class $RedactStateCopyWith<$Res>  {
  factory $RedactStateCopyWith(RedactState value, $Res Function(RedactState) _then) = _$RedactStateCopyWithImpl;
@useResult
$Res call({
 RedactPhase phase, int pageIndex, List<RedactBox> boxes, int? selected, int done, int total, bool cancelling, int? ticket, RedactFailure? failure, List<List<RedactBox>> history, RedactFound? found
});




}
/// @nodoc
class _$RedactStateCopyWithImpl<$Res>
    implements $RedactStateCopyWith<$Res> {
  _$RedactStateCopyWithImpl(this._self, this._then);

  final RedactState _self;
  final $Res Function(RedactState) _then;

/// Create a copy of RedactState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? pageIndex = null,Object? boxes = null,Object? selected = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? history = null,Object? found = freezed,}) {
  return _then(RedactState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as RedactPhase,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,boxes: null == boxes ? _self.boxes : boxes // ignore: cast_nullable_to_non_nullable
as List<RedactBox>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RedactFailure?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<List<RedactBox>>,found: freezed == found ? _self.found : found // ignore: cast_nullable_to_non_nullable
as RedactFound?,
  ));
}

}


/// Adds pattern-matching-related methods to [RedactState].
extension RedactStatePatterns on RedactState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedactState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedactState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedactState value)  $default,){
final _that = this;
switch (_that) {
case _RedactState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedactState value)?  $default,){
final _that = this;
switch (_that) {
case _RedactState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RedactPhase phase,  int pageIndex,  List<RedactBox> boxes,  int? selected,  int done,  int total,  bool cancelling,  int? ticket,  RedactFailure? failure,  List<List<RedactBox>> history,  RedactFound? found)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedactState() when $default != null:
return $default(_that.phase,_that.pageIndex,_that.boxes,_that.selected,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.history,_that.found);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RedactPhase phase,  int pageIndex,  List<RedactBox> boxes,  int? selected,  int done,  int total,  bool cancelling,  int? ticket,  RedactFailure? failure,  List<List<RedactBox>> history,  RedactFound? found)  $default,) {final _that = this;
switch (_that) {
case _RedactState():
return $default(_that.phase,_that.pageIndex,_that.boxes,_that.selected,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.history,_that.found);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RedactPhase phase,  int pageIndex,  List<RedactBox> boxes,  int? selected,  int done,  int total,  bool cancelling,  int? ticket,  RedactFailure? failure,  List<List<RedactBox>> history,  RedactFound? found)?  $default,) {final _that = this;
switch (_that) {
case _RedactState() when $default != null:
return $default(_that.phase,_that.pageIndex,_that.boxes,_that.selected,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.history,_that.found);case _:
  return null;

}
}

}

/// @nodoc


class _RedactState implements RedactState {
  const _RedactState({this.phase = RedactPhase.editing, this.pageIndex = 0,  List<RedactBox> boxes = const <RedactBox>[], this.selected, this.done = 0, this.total = 0, this.cancelling = false, this.ticket, this.failure,  List<List<RedactBox>> history = const <List<RedactBox>>[], this.found}): _boxes = boxes,_history = history;
  

@override@JsonKey() final  RedactPhase phase;
@override@JsonKey() final  int pageIndex;
 final  List<RedactBox> _boxes;
@override@JsonKey() List<RedactBox> get boxes {
  if (_boxes is EqualUnmodifiableListView) return _boxes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_boxes);
}

@override final  int? selected;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override final  int? ticket;
@override final  RedactFailure? failure;
 final  List<List<RedactBox>> _history;
@override@JsonKey() List<List<RedactBox>> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override final  RedactFound? found;

/// Create a copy of RedactState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedactStateCopyWith<_RedactState> get copyWith => __$RedactStateCopyWithImpl<_RedactState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedactState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&const DeepCollectionEquality().equals(other.boxes, _boxes)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.found, found) || other.found == found));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,pageIndex,const DeepCollectionEquality().hash(_boxes),selected,done,total,cancelling,ticket,failure,const DeepCollectionEquality().hash(_history),found);
}

@override
String toString() {
    return 'RedactState(phase: $phase, pageIndex: $pageIndex, boxes: $boxes, selected: $selected, done: $done, total: $total, cancelling: $cancelling, ticket: $ticket, failure: $failure, history: $history, found: $found)';
}


}

/// @nodoc
abstract mixin class _$RedactStateCopyWith<$Res> implements $RedactStateCopyWith<$Res> {
  factory _$RedactStateCopyWith(_RedactState value, $Res Function(_RedactState) _then) = __$RedactStateCopyWithImpl;
@override @useResult
$Res call({
 RedactPhase phase, int pageIndex, List<RedactBox> boxes, int? selected, int done, int total, bool cancelling, int? ticket, RedactFailure? failure, List<List<RedactBox>> history, RedactFound? found
});




}
/// @nodoc
class __$RedactStateCopyWithImpl<$Res>
    implements _$RedactStateCopyWith<$Res> {
  __$RedactStateCopyWithImpl(this._self, this._then);

  final _RedactState _self;
  final $Res Function(_RedactState) _then;

/// Create a copy of RedactState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? pageIndex = null,Object? boxes = null,Object? selected = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? history = null,Object? found = freezed,}) {
  return _then(_RedactState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as RedactPhase,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,boxes: null == boxes ? _self._boxes : boxes // ignore: cast_nullable_to_non_nullable
as List<RedactBox>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RedactFailure?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<List<RedactBox>>,found: freezed == found ? _self.found : found // ignore: cast_nullable_to_non_nullable
as RedactFound?,
  ));
}


}

// dart format on
