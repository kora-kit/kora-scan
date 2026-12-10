// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'long_picture_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LongPictureState {

 LongPicturePhase get phase; LongPictureWidth get width; bool get gap; List<String>? get pageIds; int? get ticket; LongPictureFailure? get failure;
/// Create a copy of LongPictureState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LongPictureStateCopyWith<LongPictureState> get copyWith => _$LongPictureStateCopyWithImpl<LongPictureState>(this as LongPictureState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LongPictureState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LongPictureState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.gap, _this.gap) || other.gap == _this.gap)&&const DeepCollectionEquality().equals(other.pageIds, _this.pageIds)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as LongPictureState;
  return Object.hash(runtimeType,_this.phase,_this.width,_this.gap,const DeepCollectionEquality().hash(_this.pageIds),_this.ticket,_this.failure);
}

@override
String toString() {
  final _this = this as LongPictureState;
  return 'LongPictureState(phase: ${_this.phase}, width: ${_this.width}, gap: ${_this.gap}, pageIds: ${_this.pageIds}, ticket: ${_this.ticket}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $LongPictureStateCopyWith<$Res>  {
  factory $LongPictureStateCopyWith(LongPictureState value, $Res Function(LongPictureState) _then) = _$LongPictureStateCopyWithImpl;
@useResult
$Res call({
 LongPicturePhase phase, LongPictureWidth width, bool gap, List<String>? pageIds, int? ticket, LongPictureFailure? failure
});




}
/// @nodoc
class _$LongPictureStateCopyWithImpl<$Res>
    implements $LongPictureStateCopyWith<$Res> {
  _$LongPictureStateCopyWithImpl(this._self, this._then);

  final LongPictureState _self;
  final $Res Function(LongPictureState) _then;

/// Create a copy of LongPictureState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? width = null,Object? gap = null,Object? pageIds = freezed,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(LongPictureState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as LongPicturePhase,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as LongPictureWidth,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as bool,pageIds: freezed == pageIds ? _self.pageIds : pageIds // ignore: cast_nullable_to_non_nullable
as List<String>?,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as LongPictureFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [LongPictureState].
extension LongPictureStatePatterns on LongPictureState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LongPictureState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LongPictureState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LongPictureState value)  $default,){
final _that = this;
switch (_that) {
case _LongPictureState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LongPictureState value)?  $default,){
final _that = this;
switch (_that) {
case _LongPictureState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LongPicturePhase phase,  LongPictureWidth width,  bool gap,  List<String>? pageIds,  int? ticket,  LongPictureFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LongPictureState() when $default != null:
return $default(_that.phase,_that.width,_that.gap,_that.pageIds,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LongPicturePhase phase,  LongPictureWidth width,  bool gap,  List<String>? pageIds,  int? ticket,  LongPictureFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _LongPictureState():
return $default(_that.phase,_that.width,_that.gap,_that.pageIds,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LongPicturePhase phase,  LongPictureWidth width,  bool gap,  List<String>? pageIds,  int? ticket,  LongPictureFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _LongPictureState() when $default != null:
return $default(_that.phase,_that.width,_that.gap,_that.pageIds,_that.ticket,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _LongPictureState implements LongPictureState {
  const _LongPictureState({this.phase = LongPicturePhase.choosing, this.width = LongPictureWidth.standard, this.gap = true,  List<String>? pageIds, this.ticket, this.failure}): _pageIds = pageIds;
  

@override@JsonKey() final  LongPicturePhase phase;
@override@JsonKey() final  LongPictureWidth width;
@override@JsonKey() final  bool gap;
 final  List<String>? _pageIds;
@override List<String>? get pageIds {
  final value = _pageIds;
  if (value == null) return null;
  if (_pageIds is EqualUnmodifiableListView) return _pageIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? ticket;
@override final  LongPictureFailure? failure;

/// Create a copy of LongPictureState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LongPictureStateCopyWith<_LongPictureState> get copyWith => __$LongPictureStateCopyWithImpl<_LongPictureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LongPictureState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.width, width) || other.width == width)&&(identical(other.gap, gap) || other.gap == gap)&&const DeepCollectionEquality().equals(other.pageIds, _pageIds)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,width,gap,const DeepCollectionEquality().hash(_pageIds),ticket,failure);
}

@override
String toString() {
    return 'LongPictureState(phase: $phase, width: $width, gap: $gap, pageIds: $pageIds, ticket: $ticket, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$LongPictureStateCopyWith<$Res> implements $LongPictureStateCopyWith<$Res> {
  factory _$LongPictureStateCopyWith(_LongPictureState value, $Res Function(_LongPictureState) _then) = __$LongPictureStateCopyWithImpl;
@override @useResult
$Res call({
 LongPicturePhase phase, LongPictureWidth width, bool gap, List<String>? pageIds, int? ticket, LongPictureFailure? failure
});




}
/// @nodoc
class __$LongPictureStateCopyWithImpl<$Res>
    implements _$LongPictureStateCopyWith<$Res> {
  __$LongPictureStateCopyWithImpl(this._self, this._then);

  final _LongPictureState _self;
  final $Res Function(_LongPictureState) _then;

/// Create a copy of LongPictureState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? width = null,Object? gap = null,Object? pageIds = freezed,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(_LongPictureState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as LongPicturePhase,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as LongPictureWidth,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as bool,pageIds: freezed == pageIds ? _self._pageIds : pageIds // ignore: cast_nullable_to_non_nullable
as List<String>?,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as LongPictureFailure?,
  ));
}


}

// dart format on
