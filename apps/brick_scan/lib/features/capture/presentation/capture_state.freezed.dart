// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'capture_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CaptureState {

 CapturePhase get phase; List<CapturedPage> get pages; CaptureMode get mode; List<String> get documentIds; int? get retaking; bool get storing; CaptureFailure? get failure; String? get folderId; String? get madeCard; bool get autoCapture;
/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureStateCopyWith<CaptureState> get copyWith => _$CaptureStateCopyWithImpl<CaptureState>(this as CaptureState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CaptureState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.documentIds, _this.documentIds)&&(identical(other.retaking, _this.retaking) || other.retaking == _this.retaking)&&(identical(other.storing, _this.storing) || other.storing == _this.storing)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.madeCard, _this.madeCard) || other.madeCard == _this.madeCard)&&(identical(other.autoCapture, _this.autoCapture) || other.autoCapture == _this.autoCapture));
}


@override
int get hashCode {
  final _this = this as CaptureState;
  return Object.hash(runtimeType,_this.phase,const DeepCollectionEquality().hash(_this.pages),_this.mode,const DeepCollectionEquality().hash(_this.documentIds),_this.retaking,_this.storing,_this.failure,_this.folderId,_this.madeCard,_this.autoCapture);
}

@override
String toString() {
  final _this = this as CaptureState;
  return 'CaptureState(phase: ${_this.phase}, pages: ${_this.pages}, mode: ${_this.mode}, documentIds: ${_this.documentIds}, retaking: ${_this.retaking}, storing: ${_this.storing}, failure: ${_this.failure}, folderId: ${_this.folderId}, madeCard: ${_this.madeCard}, autoCapture: ${_this.autoCapture})';
}


}

/// @nodoc
abstract mixin class $CaptureStateCopyWith<$Res>  {
  factory $CaptureStateCopyWith(CaptureState value, $Res Function(CaptureState) _then) = _$CaptureStateCopyWithImpl;
@useResult
$Res call({
 CapturePhase phase, List<CapturedPage> pages, CaptureMode mode, List<String> documentIds, int? retaking, bool storing, CaptureFailure? failure, String? folderId, String? madeCard, bool autoCapture
});




}
/// @nodoc
class _$CaptureStateCopyWithImpl<$Res>
    implements $CaptureStateCopyWith<$Res> {
  _$CaptureStateCopyWithImpl(this._self, this._then);

  final CaptureState _self;
  final $Res Function(CaptureState) _then;

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? pages = null,Object? mode = null,Object? documentIds = null,Object? retaking = freezed,Object? storing = null,Object? failure = freezed,Object? folderId = freezed,Object? madeCard = freezed,Object? autoCapture = null,}) {
  return _then(CaptureState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CapturePhase,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<CapturedPage>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CaptureMode,documentIds: null == documentIds ? _self.documentIds : documentIds // ignore: cast_nullable_to_non_nullable
as List<String>,retaking: freezed == retaking ? _self.retaking : retaking // ignore: cast_nullable_to_non_nullable
as int?,storing: null == storing ? _self.storing : storing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CaptureFailure?,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,madeCard: freezed == madeCard ? _self.madeCard : madeCard // ignore: cast_nullable_to_non_nullable
as String?,autoCapture: null == autoCapture ? _self.autoCapture : autoCapture // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CaptureState].
extension CaptureStatePatterns on CaptureState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaptureState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaptureState value)  $default,){
final _that = this;
switch (_that) {
case _CaptureState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaptureState value)?  $default,){
final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CapturePhase phase,  List<CapturedPage> pages,  CaptureMode mode,  List<String> documentIds,  int? retaking,  bool storing,  CaptureFailure? failure,  String? folderId,  String? madeCard,  bool autoCapture)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
return $default(_that.phase,_that.pages,_that.mode,_that.documentIds,_that.retaking,_that.storing,_that.failure,_that.folderId,_that.madeCard,_that.autoCapture);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CapturePhase phase,  List<CapturedPage> pages,  CaptureMode mode,  List<String> documentIds,  int? retaking,  bool storing,  CaptureFailure? failure,  String? folderId,  String? madeCard,  bool autoCapture)  $default,) {final _that = this;
switch (_that) {
case _CaptureState():
return $default(_that.phase,_that.pages,_that.mode,_that.documentIds,_that.retaking,_that.storing,_that.failure,_that.folderId,_that.madeCard,_that.autoCapture);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CapturePhase phase,  List<CapturedPage> pages,  CaptureMode mode,  List<String> documentIds,  int? retaking,  bool storing,  CaptureFailure? failure,  String? folderId,  String? madeCard,  bool autoCapture)?  $default,) {final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
return $default(_that.phase,_that.pages,_that.mode,_that.documentIds,_that.retaking,_that.storing,_that.failure,_that.folderId,_that.madeCard,_that.autoCapture);case _:
  return null;

}
}

}

/// @nodoc


class _CaptureState extends CaptureState {
  const _CaptureState({this.phase = CapturePhase.starting,  List<CapturedPage> pages = const [], this.mode = CaptureMode.oneDocument,  List<String> documentIds = const [], this.retaking, this.storing = false, this.failure, this.folderId, this.madeCard, this.autoCapture = false}): _pages = pages,_documentIds = documentIds,super._();
  

@override@JsonKey() final  CapturePhase phase;
 final  List<CapturedPage> _pages;
@override@JsonKey() List<CapturedPage> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

@override@JsonKey() final  CaptureMode mode;
 final  List<String> _documentIds;
@override@JsonKey() List<String> get documentIds {
  if (_documentIds is EqualUnmodifiableListView) return _documentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documentIds);
}

@override final  int? retaking;
@override@JsonKey() final  bool storing;
@override final  CaptureFailure? failure;
@override final  String? folderId;
@override final  String? madeCard;
@override@JsonKey() final  bool autoCapture;

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaptureStateCopyWith<_CaptureState> get copyWith => __$CaptureStateCopyWithImpl<_CaptureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaptureState&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other.pages, _pages)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.documentIds, _documentIds)&&(identical(other.retaking, retaking) || other.retaking == retaking)&&(identical(other.storing, storing) || other.storing == storing)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.madeCard, madeCard) || other.madeCard == madeCard)&&(identical(other.autoCapture, autoCapture) || other.autoCapture == autoCapture));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,const DeepCollectionEquality().hash(_pages),mode,const DeepCollectionEquality().hash(_documentIds),retaking,storing,failure,folderId,madeCard,autoCapture);
}

@override
String toString() {
    return 'CaptureState(phase: $phase, pages: $pages, mode: $mode, documentIds: $documentIds, retaking: $retaking, storing: $storing, failure: $failure, folderId: $folderId, madeCard: $madeCard, autoCapture: $autoCapture)';
}


}

/// @nodoc
abstract mixin class _$CaptureStateCopyWith<$Res> implements $CaptureStateCopyWith<$Res> {
  factory _$CaptureStateCopyWith(_CaptureState value, $Res Function(_CaptureState) _then) = __$CaptureStateCopyWithImpl;
@override @useResult
$Res call({
 CapturePhase phase, List<CapturedPage> pages, CaptureMode mode, List<String> documentIds, int? retaking, bool storing, CaptureFailure? failure, String? folderId, String? madeCard, bool autoCapture
});




}
/// @nodoc
class __$CaptureStateCopyWithImpl<$Res>
    implements _$CaptureStateCopyWith<$Res> {
  __$CaptureStateCopyWithImpl(this._self, this._then);

  final _CaptureState _self;
  final $Res Function(_CaptureState) _then;

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? pages = null,Object? mode = null,Object? documentIds = null,Object? retaking = freezed,Object? storing = null,Object? failure = freezed,Object? folderId = freezed,Object? madeCard = freezed,Object? autoCapture = null,}) {
  return _then(_CaptureState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CapturePhase,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<CapturedPage>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CaptureMode,documentIds: null == documentIds ? _self._documentIds : documentIds // ignore: cast_nullable_to_non_nullable
as List<String>,retaking: freezed == retaking ? _self.retaking : retaking // ignore: cast_nullable_to_non_nullable
as int?,storing: null == storing ? _self.storing : storing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CaptureFailure?,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,madeCard: freezed == madeCard ? _self.madeCard : madeCard // ignore: cast_nullable_to_non_nullable
as String?,autoCapture: null == autoCapture ? _self.autoCapture : autoCapture // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
