// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'merge_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MergeState implements DiagnosticableTreeMixin {

 MergeStep get step; List<String> get chosen; MergePhase get phase; bool get folderPicked; String? get folderId; int get done; int get total; bool get cancelling; int? get ticket; CombineFailure? get failure; String? get createdId;
/// Create a copy of MergeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeStateCopyWith<MergeState> get copyWith => _$MergeStateCopyWithImpl<MergeState>(this as MergeState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as MergeState;
  properties
    ..add(DiagnosticsProperty('type', 'MergeState'))
    ..add(DiagnosticsProperty('step', _this.step))..add(DiagnosticsProperty('chosen', _this.chosen))..add(DiagnosticsProperty('phase', _this.phase))..add(DiagnosticsProperty('folderPicked', _this.folderPicked))..add(DiagnosticsProperty('folderId', _this.folderId))..add(DiagnosticsProperty('done', _this.done))..add(DiagnosticsProperty('total', _this.total))..add(DiagnosticsProperty('cancelling', _this.cancelling))..add(DiagnosticsProperty('ticket', _this.ticket))..add(DiagnosticsProperty('failure', _this.failure))..add(DiagnosticsProperty('createdId', _this.createdId));
}

@override
bool operator ==(Object other) {
  final _this = this as MergeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeState&&(identical(other.step, _this.step) || other.step == _this.step)&&const DeepCollectionEquality().equals(other.chosen, _this.chosen)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.folderPicked, _this.folderPicked) || other.folderPicked == _this.folderPicked)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.createdId, _this.createdId) || other.createdId == _this.createdId));
}


@override
int get hashCode {
  final _this = this as MergeState;
  return Object.hash(runtimeType,_this.step,const DeepCollectionEquality().hash(_this.chosen),_this.phase,_this.folderPicked,_this.folderId,_this.done,_this.total,_this.cancelling,_this.ticket,_this.failure,_this.createdId);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as MergeState;
  return 'MergeState(step: ${_this.step}, chosen: ${_this.chosen}, phase: ${_this.phase}, folderPicked: ${_this.folderPicked}, folderId: ${_this.folderId}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, ticket: ${_this.ticket}, failure: ${_this.failure}, createdId: ${_this.createdId})';
}


}

/// @nodoc
abstract mixin class $MergeStateCopyWith<$Res>  {
  factory $MergeStateCopyWith(MergeState value, $Res Function(MergeState) _then) = _$MergeStateCopyWithImpl;
@useResult
$Res call({
 MergeStep step, List<String> chosen, MergePhase phase, bool folderPicked, String? folderId, int done, int total, bool cancelling, int? ticket, CombineFailure? failure, String? createdId
});




}
/// @nodoc
class _$MergeStateCopyWithImpl<$Res>
    implements $MergeStateCopyWith<$Res> {
  _$MergeStateCopyWithImpl(this._self, this._then);

  final MergeState _self;
  final $Res Function(MergeState) _then;

/// Create a copy of MergeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? chosen = null,Object? phase = null,Object? folderPicked = null,Object? folderId = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? createdId = freezed,}) {
  return _then(MergeState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as MergeStep,chosen: null == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as List<String>,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as MergePhase,folderPicked: null == folderPicked ? _self.folderPicked : folderPicked // ignore: cast_nullable_to_non_nullable
as bool,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CombineFailure?,createdId: freezed == createdId ? _self.createdId : createdId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MergeState].
extension MergeStatePatterns on MergeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MergeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MergeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MergeState value)  $default,){
final _that = this;
switch (_that) {
case _MergeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MergeState value)?  $default,){
final _that = this;
switch (_that) {
case _MergeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MergeStep step,  List<String> chosen,  MergePhase phase,  bool folderPicked,  String? folderId,  int done,  int total,  bool cancelling,  int? ticket,  CombineFailure? failure,  String? createdId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MergeState() when $default != null:
return $default(_that.step,_that.chosen,_that.phase,_that.folderPicked,_that.folderId,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.createdId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MergeStep step,  List<String> chosen,  MergePhase phase,  bool folderPicked,  String? folderId,  int done,  int total,  bool cancelling,  int? ticket,  CombineFailure? failure,  String? createdId)  $default,) {final _that = this;
switch (_that) {
case _MergeState():
return $default(_that.step,_that.chosen,_that.phase,_that.folderPicked,_that.folderId,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.createdId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MergeStep step,  List<String> chosen,  MergePhase phase,  bool folderPicked,  String? folderId,  int done,  int total,  bool cancelling,  int? ticket,  CombineFailure? failure,  String? createdId)?  $default,) {final _that = this;
switch (_that) {
case _MergeState() when $default != null:
return $default(_that.step,_that.chosen,_that.phase,_that.folderPicked,_that.folderId,_that.done,_that.total,_that.cancelling,_that.ticket,_that.failure,_that.createdId);case _:
  return null;

}
}

}

/// @nodoc


class _MergeState with DiagnosticableTreeMixin implements MergeState {
  const _MergeState({this.step = MergeStep.choose,  List<String> chosen = const <String>[], this.phase = MergePhase.editing, this.folderPicked = false, this.folderId, this.done = 0, this.total = 0, this.cancelling = false, this.ticket, this.failure, this.createdId}): _chosen = chosen;
  

@override@JsonKey() final  MergeStep step;
 final  List<String> _chosen;
@override@JsonKey() List<String> get chosen {
  if (_chosen is EqualUnmodifiableListView) return _chosen;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chosen);
}

@override@JsonKey() final  MergePhase phase;
@override@JsonKey() final  bool folderPicked;
@override final  String? folderId;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override final  int? ticket;
@override final  CombineFailure? failure;
@override final  String? createdId;

/// Create a copy of MergeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MergeStateCopyWith<_MergeState> get copyWith => __$MergeStateCopyWithImpl<_MergeState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'MergeState'))
    ..add(DiagnosticsProperty('step', step))..add(DiagnosticsProperty('chosen', chosen))..add(DiagnosticsProperty('phase', phase))..add(DiagnosticsProperty('folderPicked', folderPicked))..add(DiagnosticsProperty('folderId', folderId))..add(DiagnosticsProperty('done', done))..add(DiagnosticsProperty('total', total))..add(DiagnosticsProperty('cancelling', cancelling))..add(DiagnosticsProperty('ticket', ticket))..add(DiagnosticsProperty('failure', failure))..add(DiagnosticsProperty('createdId', createdId));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MergeState&&(identical(other.step, step) || other.step == step)&&const DeepCollectionEquality().equals(other.chosen, _chosen)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.folderPicked, folderPicked) || other.folderPicked == folderPicked)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.createdId, createdId) || other.createdId == createdId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,const DeepCollectionEquality().hash(_chosen),phase,folderPicked,folderId,done,total,cancelling,ticket,failure,createdId);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'MergeState(step: $step, chosen: $chosen, phase: $phase, folderPicked: $folderPicked, folderId: $folderId, done: $done, total: $total, cancelling: $cancelling, ticket: $ticket, failure: $failure, createdId: $createdId)';
}


}

/// @nodoc
abstract mixin class _$MergeStateCopyWith<$Res> implements $MergeStateCopyWith<$Res> {
  factory _$MergeStateCopyWith(_MergeState value, $Res Function(_MergeState) _then) = __$MergeStateCopyWithImpl;
@override @useResult
$Res call({
 MergeStep step, List<String> chosen, MergePhase phase, bool folderPicked, String? folderId, int done, int total, bool cancelling, int? ticket, CombineFailure? failure, String? createdId
});




}
/// @nodoc
class __$MergeStateCopyWithImpl<$Res>
    implements _$MergeStateCopyWith<$Res> {
  __$MergeStateCopyWithImpl(this._self, this._then);

  final _MergeState _self;
  final $Res Function(_MergeState) _then;

/// Create a copy of MergeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? chosen = null,Object? phase = null,Object? folderPicked = null,Object? folderId = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? ticket = freezed,Object? failure = freezed,Object? createdId = freezed,}) {
  return _then(_MergeState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as MergeStep,chosen: null == chosen ? _self._chosen : chosen // ignore: cast_nullable_to_non_nullable
as List<String>,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as MergePhase,folderPicked: null == folderPicked ? _self.folderPicked : folderPicked // ignore: cast_nullable_to_non_nullable
as bool,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CombineFailure?,createdId: freezed == createdId ? _self.createdId : createdId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
