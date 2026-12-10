// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'look_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LookPreview {

 PageLook get look; Uint8List get image; LookAdjustment? get adjustment; int? get inkThreshold;
/// Create a copy of LookPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookPreviewCopyWith<LookPreview> get copyWith => _$LookPreviewCopyWithImpl<LookPreview>(this as LookPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LookPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookPreview&&(identical(other.look, _this.look) || other.look == _this.look)&&const DeepCollectionEquality().equals(other.image, _this.image)&&(identical(other.adjustment, _this.adjustment) || other.adjustment == _this.adjustment)&&(identical(other.inkThreshold, _this.inkThreshold) || other.inkThreshold == _this.inkThreshold));
}


@override
int get hashCode {
  final _this = this as LookPreview;
  return Object.hash(runtimeType,_this.look,const DeepCollectionEquality().hash(_this.image),_this.adjustment,_this.inkThreshold);
}

@override
String toString() {
  final _this = this as LookPreview;
  return 'LookPreview(look: ${_this.look}, image: ${_this.image}, adjustment: ${_this.adjustment}, inkThreshold: ${_this.inkThreshold})';
}


}

/// @nodoc
abstract mixin class $LookPreviewCopyWith<$Res>  {
  factory $LookPreviewCopyWith(LookPreview value, $Res Function(LookPreview) _then) = _$LookPreviewCopyWithImpl;
@useResult
$Res call({
 PageLook look, Uint8List image, LookAdjustment? adjustment, int? inkThreshold
});




}
/// @nodoc
class _$LookPreviewCopyWithImpl<$Res>
    implements $LookPreviewCopyWith<$Res> {
  _$LookPreviewCopyWithImpl(this._self, this._then);

  final LookPreview _self;
  final $Res Function(LookPreview) _then;

/// Create a copy of LookPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? look = null,Object? image = null,Object? adjustment = freezed,Object? inkThreshold = freezed,}) {
  return _then(LookPreview(
look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as Uint8List,adjustment: freezed == adjustment ? _self.adjustment : adjustment // ignore: cast_nullable_to_non_nullable
as LookAdjustment?,inkThreshold: freezed == inkThreshold ? _self.inkThreshold : inkThreshold // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [LookPreview].
extension LookPreviewPatterns on LookPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookPreview value)  $default,){
final _that = this;
switch (_that) {
case _LookPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookPreview value)?  $default,){
final _that = this;
switch (_that) {
case _LookPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PageLook look,  Uint8List image,  LookAdjustment? adjustment,  int? inkThreshold)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookPreview() when $default != null:
return $default(_that.look,_that.image,_that.adjustment,_that.inkThreshold);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PageLook look,  Uint8List image,  LookAdjustment? adjustment,  int? inkThreshold)  $default,) {final _that = this;
switch (_that) {
case _LookPreview():
return $default(_that.look,_that.image,_that.adjustment,_that.inkThreshold);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PageLook look,  Uint8List image,  LookAdjustment? adjustment,  int? inkThreshold)?  $default,) {final _that = this;
switch (_that) {
case _LookPreview() when $default != null:
return $default(_that.look,_that.image,_that.adjustment,_that.inkThreshold);case _:
  return null;

}
}

}

/// @nodoc


class _LookPreview implements LookPreview {
  const _LookPreview({required this.look, required this.image, this.adjustment, this.inkThreshold});
  

@override final  PageLook look;
@override final  Uint8List image;
@override final  LookAdjustment? adjustment;
@override final  int? inkThreshold;

/// Create a copy of LookPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookPreviewCopyWith<_LookPreview> get copyWith => __$LookPreviewCopyWithImpl<_LookPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookPreview&&(identical(other.look, look) || other.look == look)&&const DeepCollectionEquality().equals(other.image, image)&&(identical(other.adjustment, adjustment) || other.adjustment == adjustment)&&(identical(other.inkThreshold, inkThreshold) || other.inkThreshold == inkThreshold));
}


@override
int get hashCode {
    return Object.hash(runtimeType,look,const DeepCollectionEquality().hash(image),adjustment,inkThreshold);
}

@override
String toString() {
    return 'LookPreview(look: $look, image: $image, adjustment: $adjustment, inkThreshold: $inkThreshold)';
}


}

/// @nodoc
abstract mixin class _$LookPreviewCopyWith<$Res> implements $LookPreviewCopyWith<$Res> {
  factory _$LookPreviewCopyWith(_LookPreview value, $Res Function(_LookPreview) _then) = __$LookPreviewCopyWithImpl;
@override @useResult
$Res call({
 PageLook look, Uint8List image, LookAdjustment? adjustment, int? inkThreshold
});




}
/// @nodoc
class __$LookPreviewCopyWithImpl<$Res>
    implements _$LookPreviewCopyWith<$Res> {
  __$LookPreviewCopyWithImpl(this._self, this._then);

  final _LookPreview _self;
  final $Res Function(_LookPreview) _then;

/// Create a copy of LookPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? look = null,Object? image = null,Object? adjustment = freezed,Object? inkThreshold = freezed,}) {
  return _then(_LookPreview(
look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as Uint8List,adjustment: freezed == adjustment ? _self.adjustment : adjustment // ignore: cast_nullable_to_non_nullable
as LookAdjustment?,inkThreshold: freezed == inkThreshold ? _self.inkThreshold : inkThreshold // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
