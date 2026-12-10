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

 ExportPhase get phase; ExportJobStep get step; int get done; int get total; int get document; int get documents; bool get cancelling; ExportFailure? get failure; int? get smallestBytes; int? get targetBytes; ExportResult? get result; int? get savedBytes;
/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportStateCopyWith<ExportState> get copyWith => _$ExportStateCopyWithImpl<ExportState>(this as ExportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.document, _this.document) || other.document == _this.document)&&(identical(other.documents, _this.documents) || other.documents == _this.documents)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.smallestBytes, _this.smallestBytes) || other.smallestBytes == _this.smallestBytes)&&(identical(other.targetBytes, _this.targetBytes) || other.targetBytes == _this.targetBytes)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.savedBytes, _this.savedBytes) || other.savedBytes == _this.savedBytes));
}


@override
int get hashCode {
  final _this = this as ExportState;
  return Object.hash(runtimeType,_this.phase,_this.step,_this.done,_this.total,_this.document,_this.documents,_this.cancelling,_this.failure,_this.smallestBytes,_this.targetBytes,_this.result,_this.savedBytes);
}

@override
String toString() {
  final _this = this as ExportState;
  return 'ExportState(phase: ${_this.phase}, step: ${_this.step}, done: ${_this.done}, total: ${_this.total}, document: ${_this.document}, documents: ${_this.documents}, cancelling: ${_this.cancelling}, failure: ${_this.failure}, smallestBytes: ${_this.smallestBytes}, targetBytes: ${_this.targetBytes}, result: ${_this.result}, savedBytes: ${_this.savedBytes})';
}


}

/// @nodoc
abstract mixin class $ExportStateCopyWith<$Res>  {
  factory $ExportStateCopyWith(ExportState value, $Res Function(ExportState) _then) = _$ExportStateCopyWithImpl;
@useResult
$Res call({
 ExportPhase phase, ExportJobStep step, int done, int total, int document, int documents, bool cancelling, ExportFailure? failure, int? smallestBytes, int? targetBytes, ExportResult? result, int? savedBytes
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
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? step = null,Object? done = null,Object? total = null,Object? document = null,Object? documents = null,Object? cancelling = null,Object? failure = freezed,Object? smallestBytes = freezed,Object? targetBytes = freezed,Object? result = freezed,Object? savedBytes = freezed,}) {
  return _then(ExportState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ExportPhase,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as ExportJobStep,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as int,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ExportFailure?,smallestBytes: freezed == smallestBytes ? _self.smallestBytes : smallestBytes // ignore: cast_nullable_to_non_nullable
as int?,targetBytes: freezed == targetBytes ? _self.targetBytes : targetBytes // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ExportResult?,savedBytes: freezed == savedBytes ? _self.savedBytes : savedBytes // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportPhase phase,  ExportJobStep step,  int done,  int total,  int document,  int documents,  bool cancelling,  ExportFailure? failure,  int? smallestBytes,  int? targetBytes,  ExportResult? result,  int? savedBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportState() when $default != null:
return $default(_that.phase,_that.step,_that.done,_that.total,_that.document,_that.documents,_that.cancelling,_that.failure,_that.smallestBytes,_that.targetBytes,_that.result,_that.savedBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportPhase phase,  ExportJobStep step,  int done,  int total,  int document,  int documents,  bool cancelling,  ExportFailure? failure,  int? smallestBytes,  int? targetBytes,  ExportResult? result,  int? savedBytes)  $default,) {final _that = this;
switch (_that) {
case _ExportState():
return $default(_that.phase,_that.step,_that.done,_that.total,_that.document,_that.documents,_that.cancelling,_that.failure,_that.smallestBytes,_that.targetBytes,_that.result,_that.savedBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportPhase phase,  ExportJobStep step,  int done,  int total,  int document,  int documents,  bool cancelling,  ExportFailure? failure,  int? smallestBytes,  int? targetBytes,  ExportResult? result,  int? savedBytes)?  $default,) {final _that = this;
switch (_that) {
case _ExportState() when $default != null:
return $default(_that.phase,_that.step,_that.done,_that.total,_that.document,_that.documents,_that.cancelling,_that.failure,_that.smallestBytes,_that.targetBytes,_that.result,_that.savedBytes);case _:
  return null;

}
}

}

/// @nodoc


class _ExportState implements ExportState {
  const _ExportState({this.phase = ExportPhase.idle, this.step = ExportJobStep.pages, this.done = 0, this.total = 0, this.document = 1, this.documents = 1, this.cancelling = false, this.failure, this.smallestBytes, this.targetBytes, this.result, this.savedBytes});
  

@override@JsonKey() final  ExportPhase phase;
@override@JsonKey() final  ExportJobStep step;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  int document;
@override@JsonKey() final  int documents;
@override@JsonKey() final  bool cancelling;
@override final  ExportFailure? failure;
@override final  int? smallestBytes;
@override final  int? targetBytes;
@override final  ExportResult? result;
@override final  int? savedBytes;

/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportStateCopyWith<_ExportState> get copyWith => __$ExportStateCopyWithImpl<_ExportState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.step, step) || other.step == step)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.document, document) || other.document == document)&&(identical(other.documents, documents) || other.documents == documents)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.smallestBytes, smallestBytes) || other.smallestBytes == smallestBytes)&&(identical(other.targetBytes, targetBytes) || other.targetBytes == targetBytes)&&(identical(other.result, result) || other.result == result)&&(identical(other.savedBytes, savedBytes) || other.savedBytes == savedBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,step,done,total,document,documents,cancelling,failure,smallestBytes,targetBytes,result,savedBytes);
}

@override
String toString() {
    return 'ExportState(phase: $phase, step: $step, done: $done, total: $total, document: $document, documents: $documents, cancelling: $cancelling, failure: $failure, smallestBytes: $smallestBytes, targetBytes: $targetBytes, result: $result, savedBytes: $savedBytes)';
}


}

/// @nodoc
abstract mixin class _$ExportStateCopyWith<$Res> implements $ExportStateCopyWith<$Res> {
  factory _$ExportStateCopyWith(_ExportState value, $Res Function(_ExportState) _then) = __$ExportStateCopyWithImpl;
@override @useResult
$Res call({
 ExportPhase phase, ExportJobStep step, int done, int total, int document, int documents, bool cancelling, ExportFailure? failure, int? smallestBytes, int? targetBytes, ExportResult? result, int? savedBytes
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
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? step = null,Object? done = null,Object? total = null,Object? document = null,Object? documents = null,Object? cancelling = null,Object? failure = freezed,Object? smallestBytes = freezed,Object? targetBytes = freezed,Object? result = freezed,Object? savedBytes = freezed,}) {
  return _then(_ExportState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ExportPhase,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as ExportJobStep,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as int,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ExportFailure?,smallestBytes: freezed == smallestBytes ? _self.smallestBytes : smallestBytes // ignore: cast_nullable_to_non_nullable
as int?,targetBytes: freezed == targetBytes ? _self.targetBytes : targetBytes // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ExportResult?,savedBytes: freezed == savedBytes ? _self.savedBytes : savedBytes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
