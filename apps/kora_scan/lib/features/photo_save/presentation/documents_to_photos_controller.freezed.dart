// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'documents_to_photos_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentsToPhotosState {

 DocumentsToPhotosPhase get phase; int get index; int get saved; int? get ticket; ExportFailure? get failure;
/// Create a copy of DocumentsToPhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentsToPhotosStateCopyWith<DocumentsToPhotosState> get copyWith => _$DocumentsToPhotosStateCopyWithImpl<DocumentsToPhotosState>(this as DocumentsToPhotosState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DocumentsToPhotosState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsToPhotosState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as DocumentsToPhotosState;
  return Object.hash(runtimeType,_this.phase,_this.index,_this.saved,_this.ticket,_this.failure);
}

@override
String toString() {
  final _this = this as DocumentsToPhotosState;
  return 'DocumentsToPhotosState(phase: ${_this.phase}, index: ${_this.index}, saved: ${_this.saved}, ticket: ${_this.ticket}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $DocumentsToPhotosStateCopyWith<$Res>  {
  factory $DocumentsToPhotosStateCopyWith(DocumentsToPhotosState value, $Res Function(DocumentsToPhotosState) _then) = _$DocumentsToPhotosStateCopyWithImpl;
@useResult
$Res call({
 DocumentsToPhotosPhase phase, int index, int saved, int? ticket, ExportFailure? failure
});




}
/// @nodoc
class _$DocumentsToPhotosStateCopyWithImpl<$Res>
    implements $DocumentsToPhotosStateCopyWith<$Res> {
  _$DocumentsToPhotosStateCopyWithImpl(this._self, this._then);

  final DocumentsToPhotosState _self;
  final $Res Function(DocumentsToPhotosState) _then;

/// Create a copy of DocumentsToPhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? index = null,Object? saved = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(DocumentsToPhotosState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as DocumentsToPhotosPhase,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as int,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ExportFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentsToPhotosState].
extension DocumentsToPhotosStatePatterns on DocumentsToPhotosState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentsToPhotosState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentsToPhotosState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentsToPhotosState value)  $default,){
final _that = this;
switch (_that) {
case _DocumentsToPhotosState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentsToPhotosState value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentsToPhotosState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentsToPhotosPhase phase,  int index,  int saved,  int? ticket,  ExportFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentsToPhotosState() when $default != null:
return $default(_that.phase,_that.index,_that.saved,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentsToPhotosPhase phase,  int index,  int saved,  int? ticket,  ExportFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _DocumentsToPhotosState():
return $default(_that.phase,_that.index,_that.saved,_that.ticket,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentsToPhotosPhase phase,  int index,  int saved,  int? ticket,  ExportFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _DocumentsToPhotosState() when $default != null:
return $default(_that.phase,_that.index,_that.saved,_that.ticket,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentsToPhotosState implements DocumentsToPhotosState {
  const _DocumentsToPhotosState({this.phase = DocumentsToPhotosPhase.ready, this.index = 0, this.saved = 0, this.ticket, this.failure});
  

@override@JsonKey() final  DocumentsToPhotosPhase phase;
@override@JsonKey() final  int index;
@override@JsonKey() final  int saved;
@override final  int? ticket;
@override final  ExportFailure? failure;

/// Create a copy of DocumentsToPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentsToPhotosStateCopyWith<_DocumentsToPhotosState> get copyWith => __$DocumentsToPhotosStateCopyWithImpl<_DocumentsToPhotosState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentsToPhotosState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.index, index) || other.index == index)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,index,saved,ticket,failure);
}

@override
String toString() {
    return 'DocumentsToPhotosState(phase: $phase, index: $index, saved: $saved, ticket: $ticket, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$DocumentsToPhotosStateCopyWith<$Res> implements $DocumentsToPhotosStateCopyWith<$Res> {
  factory _$DocumentsToPhotosStateCopyWith(_DocumentsToPhotosState value, $Res Function(_DocumentsToPhotosState) _then) = __$DocumentsToPhotosStateCopyWithImpl;
@override @useResult
$Res call({
 DocumentsToPhotosPhase phase, int index, int saved, int? ticket, ExportFailure? failure
});




}
/// @nodoc
class __$DocumentsToPhotosStateCopyWithImpl<$Res>
    implements _$DocumentsToPhotosStateCopyWith<$Res> {
  __$DocumentsToPhotosStateCopyWithImpl(this._self, this._then);

  final _DocumentsToPhotosState _self;
  final $Res Function(_DocumentsToPhotosState) _then;

/// Create a copy of DocumentsToPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? index = null,Object? saved = null,Object? ticket = freezed,Object? failure = freezed,}) {
  return _then(_DocumentsToPhotosState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as DocumentsToPhotosPhase,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as int,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ExportFailure?,
  ));
}


}

// dart format on
