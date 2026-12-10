// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'split_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SplitState {

 SplitMode get mode; String get rangesText; List<PageRange> get typed; bool get typedInvalid; Map<int, int> get groups; int get currentGroup; SplitPhase get phase; int get done; int get total; bool get cancelling; int get created; int? get ticket; CombineFailure? get failure;
/// Create a copy of SplitState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SplitStateCopyWith<SplitState> get copyWith => _$SplitStateCopyWithImpl<SplitState>(this as SplitState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SplitState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SplitState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.rangesText, _this.rangesText) || other.rangesText == _this.rangesText)&&const DeepCollectionEquality().equals(other.typed, _this.typed)&&(identical(other.typedInvalid, _this.typedInvalid) || other.typedInvalid == _this.typedInvalid)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&(identical(other.currentGroup, _this.currentGroup) || other.currentGroup == _this.currentGroup)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.created, _this.created) || other.created == _this.created)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as SplitState;
  return Object.hash(runtimeType,_this.mode,_this.rangesText,const DeepCollectionEquality().hash(_this.typed),_this.typedInvalid,const DeepCollectionEquality().hash(_this.groups),_this.currentGroup,_this.phase,_this.done,_this.total,_this.cancelling,_this.created,_this.ticket,_this.failure);
}

@override
String toString() {
  final _this = this as SplitState;
  return 'SplitState(mode: ${_this.mode}, rangesText: ${_this.rangesText}, typed: ${_this.typed}, typedInvalid: ${_this.typedInvalid}, groups: ${_this.groups}, currentGroup: ${_this.currentGroup}, phase: ${_this.phase}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, created: ${_this.created}, ticket: ${_this.ticket}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $SplitStateCopyWith<$Res>  {
  factory $SplitStateCopyWith(SplitState value, $Res Function(SplitState) _then) = _$SplitStateCopyWithImpl;
@useResult
$Res call({
 SplitMode mode, String rangesText, List<PageRange> typed, bool typedInvalid, Map<int, int> groups, int currentGroup, SplitPhase phase, int done, int total, bool cancelling, int created, int? ticket, CombineFailure? failure
});




}
/// @nodoc
class _$SplitStateCopyWithImpl<$Res>
    implements $SplitStateCopyWith<$Res> {
  _$SplitStateCopyWithImpl(this._self, this._then);

  final SplitState _self;
  final $Res Function(SplitState) _then;

/// Create a copy of SplitState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? rangesText = null,Object? typed = null,Object? typedInvalid = null,Object? groups = null,Object? currentGroup = null,Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? created = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(SplitState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SplitMode,rangesText: null == rangesText ? _self.rangesText : rangesText // ignore: cast_nullable_to_non_nullable
as String,typed: null == typed ? _self.typed : typed // ignore: cast_nullable_to_non_nullable
as List<PageRange>,typedInvalid: null == typedInvalid ? _self.typedInvalid : typedInvalid // ignore: cast_nullable_to_non_nullable
as bool,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as Map<int, int>,currentGroup: null == currentGroup ? _self.currentGroup : currentGroup // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SplitPhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as int,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CombineFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [SplitState].
extension SplitStatePatterns on SplitState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SplitState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SplitState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SplitState value)  $default,){
final _that = this;
switch (_that) {
case _SplitState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SplitState value)?  $default,){
final _that = this;
switch (_that) {
case _SplitState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SplitMode mode,  String rangesText,  List<PageRange> typed,  bool typedInvalid,  Map<int, int> groups,  int currentGroup,  SplitPhase phase,  int done,  int total,  bool cancelling,  int created,  int? ticket,  CombineFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SplitState() when $default != null:
return $default(_that.mode,_that.rangesText,_that.typed,_that.typedInvalid,_that.groups,_that.currentGroup,_that.phase,_that.done,_that.total,_that.cancelling,_that.created,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SplitMode mode,  String rangesText,  List<PageRange> typed,  bool typedInvalid,  Map<int, int> groups,  int currentGroup,  SplitPhase phase,  int done,  int total,  bool cancelling,  int created,  int? ticket,  CombineFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _SplitState():
return $default(_that.mode,_that.rangesText,_that.typed,_that.typedInvalid,_that.groups,_that.currentGroup,_that.phase,_that.done,_that.total,_that.cancelling,_that.created,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SplitMode mode,  String rangesText,  List<PageRange> typed,  bool typedInvalid,  Map<int, int> groups,  int currentGroup,  SplitPhase phase,  int done,  int total,  bool cancelling,  int created,  int? ticket,  CombineFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _SplitState() when $default != null:
return $default(_that.mode,_that.rangesText,_that.typed,_that.typedInvalid,_that.groups,_that.currentGroup,_that.phase,_that.done,_that.total,_that.cancelling,_that.created,_that.ticket,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _SplitState implements SplitState {
  const _SplitState({this.mode = SplitMode.ranges, this.rangesText = '',  List<PageRange> typed = const <PageRange>[], this.typedInvalid = false,  Map<int, int> groups = const <int, int>{}, this.currentGroup = 1, this.phase = SplitPhase.editing, this.done = 0, this.total = 0, this.cancelling = false, this.created = 0, this.ticket, this.failure}): _typed = typed,_groups = groups;
  

@override@JsonKey() final  SplitMode mode;
@override@JsonKey() final  String rangesText;
 final  List<PageRange> _typed;
@override@JsonKey() List<PageRange> get typed {
  if (_typed is EqualUnmodifiableListView) return _typed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_typed);
}

@override@JsonKey() final  bool typedInvalid;
 final  Map<int, int> _groups;
@override@JsonKey() Map<int, int> get groups {
  if (_groups is EqualUnmodifiableMapView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_groups);
}

@override@JsonKey() final  int currentGroup;
@override@JsonKey() final  SplitPhase phase;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override@JsonKey() final  int created;
@override final  int? ticket;
@override final  CombineFailure? failure;

/// Create a copy of SplitState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SplitStateCopyWith<_SplitState> get copyWith => __$SplitStateCopyWithImpl<_SplitState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SplitState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.rangesText, rangesText) || other.rangesText == rangesText)&&const DeepCollectionEquality().equals(other.typed, _typed)&&(identical(other.typedInvalid, typedInvalid) || other.typedInvalid == typedInvalid)&&const DeepCollectionEquality().equals(other.groups, _groups)&&(identical(other.currentGroup, currentGroup) || other.currentGroup == currentGroup)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.created, created) || other.created == created)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,rangesText,const DeepCollectionEquality().hash(_typed),typedInvalid,const DeepCollectionEquality().hash(_groups),currentGroup,phase,done,total,cancelling,created,ticket,failure);
}

@override
String toString() {
    return 'SplitState(mode: $mode, rangesText: $rangesText, typed: $typed, typedInvalid: $typedInvalid, groups: $groups, currentGroup: $currentGroup, phase: $phase, done: $done, total: $total, cancelling: $cancelling, created: $created, ticket: $ticket, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$SplitStateCopyWith<$Res> implements $SplitStateCopyWith<$Res> {
  factory _$SplitStateCopyWith(_SplitState value, $Res Function(_SplitState) _then) = __$SplitStateCopyWithImpl;
@override @useResult
$Res call({
 SplitMode mode, String rangesText, List<PageRange> typed, bool typedInvalid, Map<int, int> groups, int currentGroup, SplitPhase phase, int done, int total, bool cancelling, int created, int? ticket, CombineFailure? failure
});




}
/// @nodoc
class __$SplitStateCopyWithImpl<$Res>
    implements _$SplitStateCopyWith<$Res> {
  __$SplitStateCopyWithImpl(this._self, this._then);

  final _SplitState _self;
  final $Res Function(_SplitState) _then;

/// Create a copy of SplitState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? rangesText = null,Object? typed = null,Object? typedInvalid = null,Object? groups = null,Object? currentGroup = null,Object? phase = null,Object? done = null,Object? total = null,Object? cancelling = null,Object? created = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(_SplitState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SplitMode,rangesText: null == rangesText ? _self.rangesText : rangesText // ignore: cast_nullable_to_non_nullable
as String,typed: null == typed ? _self._typed : typed // ignore: cast_nullable_to_non_nullable
as List<PageRange>,typedInvalid: null == typedInvalid ? _self.typedInvalid : typedInvalid // ignore: cast_nullable_to_non_nullable
as bool,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as Map<int, int>,currentGroup: null == currentGroup ? _self.currentGroup : currentGroup // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SplitPhase,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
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
