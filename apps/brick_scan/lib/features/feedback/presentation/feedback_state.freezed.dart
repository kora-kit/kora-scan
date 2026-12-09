// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feedback_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedbackState {

 FeedbackDraft get draft; List<FeedbackPicture> get pictures; bool get checked; bool get adding; bool get sending; bool get sent; FeedbackFailure? get failure;
/// Create a copy of FeedbackState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedbackStateCopyWith<FeedbackState> get copyWith => _$FeedbackStateCopyWithImpl<FeedbackState>(this as FeedbackState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedbackState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedbackState&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&const DeepCollectionEquality().equals(other.pictures, _this.pictures)&&(identical(other.checked, _this.checked) || other.checked == _this.checked)&&(identical(other.adding, _this.adding) || other.adding == _this.adding)&&(identical(other.sending, _this.sending) || other.sending == _this.sending)&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as FeedbackState;
  return Object.hash(runtimeType,_this.draft,const DeepCollectionEquality().hash(_this.pictures),_this.checked,_this.adding,_this.sending,_this.sent,_this.failure);
}

@override
String toString() {
  final _this = this as FeedbackState;
  return 'FeedbackState(draft: ${_this.draft}, pictures: ${_this.pictures}, checked: ${_this.checked}, adding: ${_this.adding}, sending: ${_this.sending}, sent: ${_this.sent}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $FeedbackStateCopyWith<$Res>  {
  factory $FeedbackStateCopyWith(FeedbackState value, $Res Function(FeedbackState) _then) = _$FeedbackStateCopyWithImpl;
@useResult
$Res call({
 FeedbackDraft draft, List<FeedbackPicture> pictures, bool checked, bool adding, bool sending, bool sent, FeedbackFailure? failure
});


$FeedbackDraftCopyWith<$Res> get draft;

}
/// @nodoc
class _$FeedbackStateCopyWithImpl<$Res>
    implements $FeedbackStateCopyWith<$Res> {
  _$FeedbackStateCopyWithImpl(this._self, this._then);

  final FeedbackState _self;
  final $Res Function(FeedbackState) _then;

/// Create a copy of FeedbackState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? draft = null,Object? pictures = null,Object? checked = null,Object? adding = null,Object? sending = null,Object? sent = null,Object? failure = freezed,}) {
  return _then(FeedbackState(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as FeedbackDraft,pictures: null == pictures ? _self.pictures : pictures // ignore: cast_nullable_to_non_nullable
as List<FeedbackPicture>,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as bool,adding: null == adding ? _self.adding : adding // ignore: cast_nullable_to_non_nullable
as bool,sending: null == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FeedbackFailure?,
  ));
}
/// Create a copy of FeedbackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeedbackDraftCopyWith<$Res> get draft {
  
  return $FeedbackDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}


/// Adds pattern-matching-related methods to [FeedbackState].
extension FeedbackStatePatterns on FeedbackState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedbackState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedbackState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedbackState value)  $default,){
final _that = this;
switch (_that) {
case _FeedbackState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedbackState value)?  $default,){
final _that = this;
switch (_that) {
case _FeedbackState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FeedbackDraft draft,  List<FeedbackPicture> pictures,  bool checked,  bool adding,  bool sending,  bool sent,  FeedbackFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedbackState() when $default != null:
return $default(_that.draft,_that.pictures,_that.checked,_that.adding,_that.sending,_that.sent,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FeedbackDraft draft,  List<FeedbackPicture> pictures,  bool checked,  bool adding,  bool sending,  bool sent,  FeedbackFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _FeedbackState():
return $default(_that.draft,_that.pictures,_that.checked,_that.adding,_that.sending,_that.sent,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FeedbackDraft draft,  List<FeedbackPicture> pictures,  bool checked,  bool adding,  bool sending,  bool sent,  FeedbackFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _FeedbackState() when $default != null:
return $default(_that.draft,_that.pictures,_that.checked,_that.adding,_that.sending,_that.sent,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _FeedbackState implements FeedbackState {
  const _FeedbackState({this.draft = const FeedbackDraft(),  List<FeedbackPicture> pictures = const [], this.checked = false, this.adding = false, this.sending = false, this.sent = false, this.failure}): _pictures = pictures;
  

@override@JsonKey() final  FeedbackDraft draft;
 final  List<FeedbackPicture> _pictures;
@override@JsonKey() List<FeedbackPicture> get pictures {
  if (_pictures is EqualUnmodifiableListView) return _pictures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pictures);
}

@override@JsonKey() final  bool checked;
@override@JsonKey() final  bool adding;
@override@JsonKey() final  bool sending;
@override@JsonKey() final  bool sent;
@override final  FeedbackFailure? failure;

/// Create a copy of FeedbackState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedbackStateCopyWith<_FeedbackState> get copyWith => __$FeedbackStateCopyWithImpl<_FeedbackState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedbackState&&(identical(other.draft, draft) || other.draft == draft)&&const DeepCollectionEquality().equals(other.pictures, _pictures)&&(identical(other.checked, checked) || other.checked == checked)&&(identical(other.adding, adding) || other.adding == adding)&&(identical(other.sending, sending) || other.sending == sending)&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,const DeepCollectionEquality().hash(_pictures),checked,adding,sending,sent,failure);
}

@override
String toString() {
    return 'FeedbackState(draft: $draft, pictures: $pictures, checked: $checked, adding: $adding, sending: $sending, sent: $sent, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$FeedbackStateCopyWith<$Res> implements $FeedbackStateCopyWith<$Res> {
  factory _$FeedbackStateCopyWith(_FeedbackState value, $Res Function(_FeedbackState) _then) = __$FeedbackStateCopyWithImpl;
@override @useResult
$Res call({
 FeedbackDraft draft, List<FeedbackPicture> pictures, bool checked, bool adding, bool sending, bool sent, FeedbackFailure? failure
});


@override $FeedbackDraftCopyWith<$Res> get draft;

}
/// @nodoc
class __$FeedbackStateCopyWithImpl<$Res>
    implements _$FeedbackStateCopyWith<$Res> {
  __$FeedbackStateCopyWithImpl(this._self, this._then);

  final _FeedbackState _self;
  final $Res Function(_FeedbackState) _then;

/// Create a copy of FeedbackState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? pictures = null,Object? checked = null,Object? adding = null,Object? sending = null,Object? sent = null,Object? failure = freezed,}) {
  return _then(_FeedbackState(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as FeedbackDraft,pictures: null == pictures ? _self._pictures : pictures // ignore: cast_nullable_to_non_nullable
as List<FeedbackPicture>,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as bool,adding: null == adding ? _self.adding : adding // ignore: cast_nullable_to_non_nullable
as bool,sending: null == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FeedbackFailure?,
  ));
}

/// Create a copy of FeedbackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeedbackDraftCopyWith<$Res> get draft {
  
  return $FeedbackDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

// dart format on
