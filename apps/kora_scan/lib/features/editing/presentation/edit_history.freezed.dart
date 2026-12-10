// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_history.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EditHistoryState {

 List<PageEdit> get undo; List<PageEdit> get redo; PageEdit? get latest; EditStep? get step; int get serial; DocumentFailure? get failure;
/// Create a copy of EditHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditHistoryStateCopyWith<EditHistoryState> get copyWith => _$EditHistoryStateCopyWithImpl<EditHistoryState>(this as EditHistoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EditHistoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditHistoryState&&const DeepCollectionEquality().equals(other.undo, _this.undo)&&const DeepCollectionEquality().equals(other.redo, _this.redo)&&(identical(other.latest, _this.latest) || other.latest == _this.latest)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as EditHistoryState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.undo),const DeepCollectionEquality().hash(_this.redo),_this.latest,_this.step,_this.serial,_this.failure);
}

@override
String toString() {
  final _this = this as EditHistoryState;
  return 'EditHistoryState(undo: ${_this.undo}, redo: ${_this.redo}, latest: ${_this.latest}, step: ${_this.step}, serial: ${_this.serial}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $EditHistoryStateCopyWith<$Res>  {
  factory $EditHistoryStateCopyWith(EditHistoryState value, $Res Function(EditHistoryState) _then) = _$EditHistoryStateCopyWithImpl;
@useResult
$Res call({
 List<PageEdit> undo, List<PageEdit> redo, PageEdit? latest, EditStep? step, int serial, DocumentFailure? failure
});




}
/// @nodoc
class _$EditHistoryStateCopyWithImpl<$Res>
    implements $EditHistoryStateCopyWith<$Res> {
  _$EditHistoryStateCopyWithImpl(this._self, this._then);

  final EditHistoryState _self;
  final $Res Function(EditHistoryState) _then;

/// Create a copy of EditHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? undo = null,Object? redo = null,Object? latest = freezed,Object? step = freezed,Object? serial = null,Object? failure = freezed,}) {
  return _then(EditHistoryState(
undo: null == undo ? _self.undo : undo // ignore: cast_nullable_to_non_nullable
as List<PageEdit>,redo: null == redo ? _self.redo : redo // ignore: cast_nullable_to_non_nullable
as List<PageEdit>,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as PageEdit?,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as EditStep?,serial: null == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DocumentFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [EditHistoryState].
extension EditHistoryStatePatterns on EditHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditHistoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditHistoryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditHistoryState value)  $default,){
final _that = this;
switch (_that) {
case _EditHistoryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditHistoryState value)?  $default,){
final _that = this;
switch (_that) {
case _EditHistoryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PageEdit> undo,  List<PageEdit> redo,  PageEdit? latest,  EditStep? step,  int serial,  DocumentFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EditHistoryState() when $default != null:
return $default(_that.undo,_that.redo,_that.latest,_that.step,_that.serial,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PageEdit> undo,  List<PageEdit> redo,  PageEdit? latest,  EditStep? step,  int serial,  DocumentFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _EditHistoryState():
return $default(_that.undo,_that.redo,_that.latest,_that.step,_that.serial,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PageEdit> undo,  List<PageEdit> redo,  PageEdit? latest,  EditStep? step,  int serial,  DocumentFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _EditHistoryState() when $default != null:
return $default(_that.undo,_that.redo,_that.latest,_that.step,_that.serial,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _EditHistoryState extends EditHistoryState {
  const _EditHistoryState({ List<PageEdit> undo = const <PageEdit>[],  List<PageEdit> redo = const <PageEdit>[], this.latest, this.step, this.serial = 0, this.failure}): _undo = undo,_redo = redo,super._();
  

 final  List<PageEdit> _undo;
@override@JsonKey() List<PageEdit> get undo {
  if (_undo is EqualUnmodifiableListView) return _undo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_undo);
}

 final  List<PageEdit> _redo;
@override@JsonKey() List<PageEdit> get redo {
  if (_redo is EqualUnmodifiableListView) return _redo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redo);
}

@override final  PageEdit? latest;
@override final  EditStep? step;
@override@JsonKey() final  int serial;
@override final  DocumentFailure? failure;

/// Create a copy of EditHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditHistoryStateCopyWith<_EditHistoryState> get copyWith => __$EditHistoryStateCopyWithImpl<_EditHistoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditHistoryState&&const DeepCollectionEquality().equals(other.undo, _undo)&&const DeepCollectionEquality().equals(other.redo, _redo)&&(identical(other.latest, latest) || other.latest == latest)&&(identical(other.step, step) || other.step == step)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_undo),const DeepCollectionEquality().hash(_redo),latest,step,serial,failure);
}

@override
String toString() {
    return 'EditHistoryState(undo: $undo, redo: $redo, latest: $latest, step: $step, serial: $serial, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$EditHistoryStateCopyWith<$Res> implements $EditHistoryStateCopyWith<$Res> {
  factory _$EditHistoryStateCopyWith(_EditHistoryState value, $Res Function(_EditHistoryState) _then) = __$EditHistoryStateCopyWithImpl;
@override @useResult
$Res call({
 List<PageEdit> undo, List<PageEdit> redo, PageEdit? latest, EditStep? step, int serial, DocumentFailure? failure
});




}
/// @nodoc
class __$EditHistoryStateCopyWithImpl<$Res>
    implements _$EditHistoryStateCopyWith<$Res> {
  __$EditHistoryStateCopyWithImpl(this._self, this._then);

  final _EditHistoryState _self;
  final $Res Function(_EditHistoryState) _then;

/// Create a copy of EditHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? undo = null,Object? redo = null,Object? latest = freezed,Object? step = freezed,Object? serial = null,Object? failure = freezed,}) {
  return _then(_EditHistoryState(
undo: null == undo ? _self._undo : undo // ignore: cast_nullable_to_non_nullable
as List<PageEdit>,redo: null == redo ? _self._redo : redo // ignore: cast_nullable_to_non_nullable
as List<PageEdit>,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as PageEdit?,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as EditStep?,serial: null == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DocumentFailure?,
  ));
}


}

// dart format on
