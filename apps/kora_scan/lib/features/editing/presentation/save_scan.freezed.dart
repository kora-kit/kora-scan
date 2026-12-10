// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'save_scan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SaveScanState {

 Map<String, String> get titles; SaveFormat get format; bool get busy; Map<String, DocumentFailure> get failures;
/// Create a copy of SaveScanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaveScanStateCopyWith<SaveScanState> get copyWith => _$SaveScanStateCopyWithImpl<SaveScanState>(this as SaveScanState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SaveScanState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaveScanState&&const DeepCollectionEquality().equals(other.titles, _this.titles)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&const DeepCollectionEquality().equals(other.failures, _this.failures));
}


@override
int get hashCode {
  final _this = this as SaveScanState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.titles),_this.format,_this.busy,const DeepCollectionEquality().hash(_this.failures));
}

@override
String toString() {
  final _this = this as SaveScanState;
  return 'SaveScanState(titles: ${_this.titles}, format: ${_this.format}, busy: ${_this.busy}, failures: ${_this.failures})';
}


}

/// @nodoc
abstract mixin class $SaveScanStateCopyWith<$Res>  {
  factory $SaveScanStateCopyWith(SaveScanState value, $Res Function(SaveScanState) _then) = _$SaveScanStateCopyWithImpl;
@useResult
$Res call({
 Map<String, String> titles, SaveFormat format, bool busy, Map<String, DocumentFailure> failures
});




}
/// @nodoc
class _$SaveScanStateCopyWithImpl<$Res>
    implements $SaveScanStateCopyWith<$Res> {
  _$SaveScanStateCopyWithImpl(this._self, this._then);

  final SaveScanState _self;
  final $Res Function(SaveScanState) _then;

/// Create a copy of SaveScanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? titles = null,Object? format = null,Object? busy = null,Object? failures = null,}) {
  return _then(SaveScanState(
titles: null == titles ? _self.titles : titles // ignore: cast_nullable_to_non_nullable
as Map<String, String>,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as SaveFormat,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failures: null == failures ? _self.failures : failures // ignore: cast_nullable_to_non_nullable
as Map<String, DocumentFailure>,
  ));
}

}


/// Adds pattern-matching-related methods to [SaveScanState].
extension SaveScanStatePatterns on SaveScanState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaveScanState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaveScanState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaveScanState value)  $default,){
final _that = this;
switch (_that) {
case _SaveScanState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaveScanState value)?  $default,){
final _that = this;
switch (_that) {
case _SaveScanState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, String> titles,  SaveFormat format,  bool busy,  Map<String, DocumentFailure> failures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaveScanState() when $default != null:
return $default(_that.titles,_that.format,_that.busy,_that.failures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, String> titles,  SaveFormat format,  bool busy,  Map<String, DocumentFailure> failures)  $default,) {final _that = this;
switch (_that) {
case _SaveScanState():
return $default(_that.titles,_that.format,_that.busy,_that.failures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, String> titles,  SaveFormat format,  bool busy,  Map<String, DocumentFailure> failures)?  $default,) {final _that = this;
switch (_that) {
case _SaveScanState() when $default != null:
return $default(_that.titles,_that.format,_that.busy,_that.failures);case _:
  return null;

}
}

}

/// @nodoc


class _SaveScanState extends SaveScanState {
  const _SaveScanState({ Map<String, String> titles = const <String, String>{}, this.format = SaveFormat.pdf, this.busy = false,  Map<String, DocumentFailure> failures = const <String, DocumentFailure>{}}): _titles = titles,_failures = failures,super._();
  

 final  Map<String, String> _titles;
@override@JsonKey() Map<String, String> get titles {
  if (_titles is EqualUnmodifiableMapView) return _titles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_titles);
}

@override@JsonKey() final  SaveFormat format;
@override@JsonKey() final  bool busy;
 final  Map<String, DocumentFailure> _failures;
@override@JsonKey() Map<String, DocumentFailure> get failures {
  if (_failures is EqualUnmodifiableMapView) return _failures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_failures);
}


/// Create a copy of SaveScanState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaveScanStateCopyWith<_SaveScanState> get copyWith => __$SaveScanStateCopyWithImpl<_SaveScanState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveScanState&&const DeepCollectionEquality().equals(other.titles, _titles)&&(identical(other.format, format) || other.format == format)&&(identical(other.busy, busy) || other.busy == busy)&&const DeepCollectionEquality().equals(other.failures, _failures));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_titles),format,busy,const DeepCollectionEquality().hash(_failures));
}

@override
String toString() {
    return 'SaveScanState(titles: $titles, format: $format, busy: $busy, failures: $failures)';
}


}

/// @nodoc
abstract mixin class _$SaveScanStateCopyWith<$Res> implements $SaveScanStateCopyWith<$Res> {
  factory _$SaveScanStateCopyWith(_SaveScanState value, $Res Function(_SaveScanState) _then) = __$SaveScanStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, String> titles, SaveFormat format, bool busy, Map<String, DocumentFailure> failures
});




}
/// @nodoc
class __$SaveScanStateCopyWithImpl<$Res>
    implements _$SaveScanStateCopyWith<$Res> {
  __$SaveScanStateCopyWithImpl(this._self, this._then);

  final _SaveScanState _self;
  final $Res Function(_SaveScanState) _then;

/// Create a copy of SaveScanState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? titles = null,Object? format = null,Object? busy = null,Object? failures = null,}) {
  return _then(_SaveScanState(
titles: null == titles ? _self._titles : titles // ignore: cast_nullable_to_non_nullable
as Map<String, String>,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as SaveFormat,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failures: null == failures ? _self._failures : failures // ignore: cast_nullable_to_non_nullable
as Map<String, DocumentFailure>,
  ));
}


}

// dart format on
