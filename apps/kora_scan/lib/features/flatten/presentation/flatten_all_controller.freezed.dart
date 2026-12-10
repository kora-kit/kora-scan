// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flatten_all_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FlattenAllOutcome {

 bool get on; int get changed; List<int> get refusedPages; bool get cancelled;
/// Create a copy of FlattenAllOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlattenAllOutcomeCopyWith<FlattenAllOutcome> get copyWith => _$FlattenAllOutcomeCopyWithImpl<FlattenAllOutcome>(this as FlattenAllOutcome, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FlattenAllOutcome;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlattenAllOutcome&&(identical(other.on, _this.on) || other.on == _this.on)&&(identical(other.changed, _this.changed) || other.changed == _this.changed)&&const DeepCollectionEquality().equals(other.refusedPages, _this.refusedPages)&&(identical(other.cancelled, _this.cancelled) || other.cancelled == _this.cancelled));
}


@override
int get hashCode {
  final _this = this as FlattenAllOutcome;
  return Object.hash(runtimeType,_this.on,_this.changed,const DeepCollectionEquality().hash(_this.refusedPages),_this.cancelled);
}

@override
String toString() {
  final _this = this as FlattenAllOutcome;
  return 'FlattenAllOutcome(on: ${_this.on}, changed: ${_this.changed}, refusedPages: ${_this.refusedPages}, cancelled: ${_this.cancelled})';
}


}

/// @nodoc
abstract mixin class $FlattenAllOutcomeCopyWith<$Res>  {
  factory $FlattenAllOutcomeCopyWith(FlattenAllOutcome value, $Res Function(FlattenAllOutcome) _then) = _$FlattenAllOutcomeCopyWithImpl;
@useResult
$Res call({
 bool on, int changed, List<int> refusedPages, bool cancelled
});




}
/// @nodoc
class _$FlattenAllOutcomeCopyWithImpl<$Res>
    implements $FlattenAllOutcomeCopyWith<$Res> {
  _$FlattenAllOutcomeCopyWithImpl(this._self, this._then);

  final FlattenAllOutcome _self;
  final $Res Function(FlattenAllOutcome) _then;

/// Create a copy of FlattenAllOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? on = null,Object? changed = null,Object? refusedPages = null,Object? cancelled = null,}) {
  return _then(FlattenAllOutcome(
on: null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as int,refusedPages: null == refusedPages ? _self.refusedPages : refusedPages // ignore: cast_nullable_to_non_nullable
as List<int>,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FlattenAllOutcome].
extension FlattenAllOutcomePatterns on FlattenAllOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlattenAllOutcome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlattenAllOutcome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlattenAllOutcome value)  $default,){
final _that = this;
switch (_that) {
case _FlattenAllOutcome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlattenAllOutcome value)?  $default,){
final _that = this;
switch (_that) {
case _FlattenAllOutcome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool on,  int changed,  List<int> refusedPages,  bool cancelled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlattenAllOutcome() when $default != null:
return $default(_that.on,_that.changed,_that.refusedPages,_that.cancelled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool on,  int changed,  List<int> refusedPages,  bool cancelled)  $default,) {final _that = this;
switch (_that) {
case _FlattenAllOutcome():
return $default(_that.on,_that.changed,_that.refusedPages,_that.cancelled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool on,  int changed,  List<int> refusedPages,  bool cancelled)?  $default,) {final _that = this;
switch (_that) {
case _FlattenAllOutcome() when $default != null:
return $default(_that.on,_that.changed,_that.refusedPages,_that.cancelled);case _:
  return null;

}
}

}

/// @nodoc


class _FlattenAllOutcome implements FlattenAllOutcome {
  const _FlattenAllOutcome({required this.on, required this.changed, required  List<int> refusedPages, required this.cancelled}): _refusedPages = refusedPages;
  

@override final  bool on;
@override final  int changed;
 final  List<int> _refusedPages;
@override List<int> get refusedPages {
  if (_refusedPages is EqualUnmodifiableListView) return _refusedPages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_refusedPages);
}

@override final  bool cancelled;

/// Create a copy of FlattenAllOutcome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlattenAllOutcomeCopyWith<_FlattenAllOutcome> get copyWith => __$FlattenAllOutcomeCopyWithImpl<_FlattenAllOutcome>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlattenAllOutcome&&(identical(other.on, on) || other.on == on)&&(identical(other.changed, changed) || other.changed == changed)&&const DeepCollectionEquality().equals(other.refusedPages, _refusedPages)&&(identical(other.cancelled, cancelled) || other.cancelled == cancelled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,on,changed,const DeepCollectionEquality().hash(_refusedPages),cancelled);
}

@override
String toString() {
    return 'FlattenAllOutcome(on: $on, changed: $changed, refusedPages: $refusedPages, cancelled: $cancelled)';
}


}

/// @nodoc
abstract mixin class _$FlattenAllOutcomeCopyWith<$Res> implements $FlattenAllOutcomeCopyWith<$Res> {
  factory _$FlattenAllOutcomeCopyWith(_FlattenAllOutcome value, $Res Function(_FlattenAllOutcome) _then) = __$FlattenAllOutcomeCopyWithImpl;
@override @useResult
$Res call({
 bool on, int changed, List<int> refusedPages, bool cancelled
});




}
/// @nodoc
class __$FlattenAllOutcomeCopyWithImpl<$Res>
    implements _$FlattenAllOutcomeCopyWith<$Res> {
  __$FlattenAllOutcomeCopyWithImpl(this._self, this._then);

  final _FlattenAllOutcome _self;
  final $Res Function(_FlattenAllOutcome) _then;

/// Create a copy of FlattenAllOutcome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? on = null,Object? changed = null,Object? refusedPages = null,Object? cancelled = null,}) {
  return _then(_FlattenAllOutcome(
on: null == on ? _self.on : on // ignore: cast_nullable_to_non_nullable
as bool,changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as int,refusedPages: null == refusedPages ? _self._refusedPages : refusedPages // ignore: cast_nullable_to_non_nullable
as List<int>,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FlattenAllState {

 int? get ticket; int get done; int get total; bool get cancelling; FlattenAllOutcome? get outcome; FlattenFailure? get failure;
/// Create a copy of FlattenAllState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlattenAllStateCopyWith<FlattenAllState> get copyWith => _$FlattenAllStateCopyWithImpl<FlattenAllState>(this as FlattenAllState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FlattenAllState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlattenAllState&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cancelling, _this.cancelling) || other.cancelling == _this.cancelling)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as FlattenAllState;
  return Object.hash(runtimeType,_this.ticket,_this.done,_this.total,_this.cancelling,_this.outcome,_this.failure);
}

@override
String toString() {
  final _this = this as FlattenAllState;
  return 'FlattenAllState(ticket: ${_this.ticket}, done: ${_this.done}, total: ${_this.total}, cancelling: ${_this.cancelling}, outcome: ${_this.outcome}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $FlattenAllStateCopyWith<$Res>  {
  factory $FlattenAllStateCopyWith(FlattenAllState value, $Res Function(FlattenAllState) _then) = _$FlattenAllStateCopyWithImpl;
@useResult
$Res call({
 int? ticket, int done, int total, bool cancelling, FlattenAllOutcome? outcome, FlattenFailure? failure
});


$FlattenAllOutcomeCopyWith<$Res>? get outcome;

}
/// @nodoc
class _$FlattenAllStateCopyWithImpl<$Res>
    implements $FlattenAllStateCopyWith<$Res> {
  _$FlattenAllStateCopyWithImpl(this._self, this._then);

  final FlattenAllState _self;
  final $Res Function(FlattenAllState) _then;

/// Create a copy of FlattenAllState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ticket = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? outcome = freezed,Object? failure = freezed,}) {
  return _then(FlattenAllState(
ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as FlattenAllOutcome?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FlattenFailure?,
  ));
}
/// Create a copy of FlattenAllState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FlattenAllOutcomeCopyWith<$Res>? get outcome {
    if (_self.outcome == null) {
    return null;
  }

  return $FlattenAllOutcomeCopyWith<$Res>(_self.outcome!, (value) {
    return _then(_self.copyWith(outcome: value));
  });
}
}


/// Adds pattern-matching-related methods to [FlattenAllState].
extension FlattenAllStatePatterns on FlattenAllState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlattenAllState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlattenAllState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlattenAllState value)  $default,){
final _that = this;
switch (_that) {
case _FlattenAllState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlattenAllState value)?  $default,){
final _that = this;
switch (_that) {
case _FlattenAllState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? ticket,  int done,  int total,  bool cancelling,  FlattenAllOutcome? outcome,  FlattenFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlattenAllState() when $default != null:
return $default(_that.ticket,_that.done,_that.total,_that.cancelling,_that.outcome,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? ticket,  int done,  int total,  bool cancelling,  FlattenAllOutcome? outcome,  FlattenFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _FlattenAllState():
return $default(_that.ticket,_that.done,_that.total,_that.cancelling,_that.outcome,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? ticket,  int done,  int total,  bool cancelling,  FlattenAllOutcome? outcome,  FlattenFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _FlattenAllState() when $default != null:
return $default(_that.ticket,_that.done,_that.total,_that.cancelling,_that.outcome,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _FlattenAllState extends FlattenAllState {
  const _FlattenAllState({this.ticket, this.done = 0, this.total = 0, this.cancelling = false, this.outcome, this.failure}): super._();
  

@override final  int? ticket;
@override@JsonKey() final  int done;
@override@JsonKey() final  int total;
@override@JsonKey() final  bool cancelling;
@override final  FlattenAllOutcome? outcome;
@override final  FlattenFailure? failure;

/// Create a copy of FlattenAllState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlattenAllStateCopyWith<_FlattenAllState> get copyWith => __$FlattenAllStateCopyWithImpl<_FlattenAllState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlattenAllState&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ticket,done,total,cancelling,outcome,failure);
}

@override
String toString() {
    return 'FlattenAllState(ticket: $ticket, done: $done, total: $total, cancelling: $cancelling, outcome: $outcome, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$FlattenAllStateCopyWith<$Res> implements $FlattenAllStateCopyWith<$Res> {
  factory _$FlattenAllStateCopyWith(_FlattenAllState value, $Res Function(_FlattenAllState) _then) = __$FlattenAllStateCopyWithImpl;
@override @useResult
$Res call({
 int? ticket, int done, int total, bool cancelling, FlattenAllOutcome? outcome, FlattenFailure? failure
});


@override $FlattenAllOutcomeCopyWith<$Res>? get outcome;

}
/// @nodoc
class __$FlattenAllStateCopyWithImpl<$Res>
    implements _$FlattenAllStateCopyWith<$Res> {
  __$FlattenAllStateCopyWithImpl(this._self, this._then);

  final _FlattenAllState _self;
  final $Res Function(_FlattenAllState) _then;

/// Create a copy of FlattenAllState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ticket = freezed,Object? done = null,Object? total = null,Object? cancelling = null,Object? outcome = freezed,Object? failure = freezed,}) {
  return _then(_FlattenAllState(
ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as int?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as FlattenAllOutcome?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FlattenFailure?,
  ));
}

/// Create a copy of FlattenAllState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FlattenAllOutcomeCopyWith<$Res>? get outcome {
    if (_self.outcome == null) {
    return null;
  }

  return $FlattenAllOutcomeCopyWith<$Res>(_self.outcome!, (value) {
    return _then(_self.copyWith(outcome: value));
  });
}
}

// dart format on
