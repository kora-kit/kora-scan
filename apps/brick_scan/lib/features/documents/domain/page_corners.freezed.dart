// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'page_corners.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PageCorners {

 Offset get topLeft; Offset get topRight; Offset get bottomRight; Offset get bottomLeft;
/// Create a copy of PageCorners
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PageCornersCopyWith<PageCorners> get copyWith => _$PageCornersCopyWithImpl<PageCorners>(this as PageCorners, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PageCorners;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PageCorners&&(identical(other.topLeft, _this.topLeft) || other.topLeft == _this.topLeft)&&(identical(other.topRight, _this.topRight) || other.topRight == _this.topRight)&&(identical(other.bottomRight, _this.bottomRight) || other.bottomRight == _this.bottomRight)&&(identical(other.bottomLeft, _this.bottomLeft) || other.bottomLeft == _this.bottomLeft));
}


@override
int get hashCode {
  final _this = this as PageCorners;
  return Object.hash(runtimeType,_this.topLeft,_this.topRight,_this.bottomRight,_this.bottomLeft);
}

@override
String toString() {
  final _this = this as PageCorners;
  return 'PageCorners(topLeft: ${_this.topLeft}, topRight: ${_this.topRight}, bottomRight: ${_this.bottomRight}, bottomLeft: ${_this.bottomLeft})';
}


}

/// @nodoc
abstract mixin class $PageCornersCopyWith<$Res>  {
  factory $PageCornersCopyWith(PageCorners value, $Res Function(PageCorners) _then) = _$PageCornersCopyWithImpl;
@useResult
$Res call({
 Offset topLeft, Offset topRight, Offset bottomRight, Offset bottomLeft
});




}
/// @nodoc
class _$PageCornersCopyWithImpl<$Res>
    implements $PageCornersCopyWith<$Res> {
  _$PageCornersCopyWithImpl(this._self, this._then);

  final PageCorners _self;
  final $Res Function(PageCorners) _then;

/// Create a copy of PageCorners
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? topLeft = null,Object? topRight = null,Object? bottomRight = null,Object? bottomLeft = null,}) {
  return _then(PageCorners(
topLeft: null == topLeft ? _self.topLeft : topLeft // ignore: cast_nullable_to_non_nullable
as Offset,topRight: null == topRight ? _self.topRight : topRight // ignore: cast_nullable_to_non_nullable
as Offset,bottomRight: null == bottomRight ? _self.bottomRight : bottomRight // ignore: cast_nullable_to_non_nullable
as Offset,bottomLeft: null == bottomLeft ? _self.bottomLeft : bottomLeft // ignore: cast_nullable_to_non_nullable
as Offset,
  ));
}

}


/// Adds pattern-matching-related methods to [PageCorners].
extension PageCornersPatterns on PageCorners {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PageCorners value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PageCorners() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PageCorners value)  $default,){
final _that = this;
switch (_that) {
case _PageCorners():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PageCorners value)?  $default,){
final _that = this;
switch (_that) {
case _PageCorners() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Offset topLeft,  Offset topRight,  Offset bottomRight,  Offset bottomLeft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PageCorners() when $default != null:
return $default(_that.topLeft,_that.topRight,_that.bottomRight,_that.bottomLeft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Offset topLeft,  Offset topRight,  Offset bottomRight,  Offset bottomLeft)  $default,) {final _that = this;
switch (_that) {
case _PageCorners():
return $default(_that.topLeft,_that.topRight,_that.bottomRight,_that.bottomLeft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Offset topLeft,  Offset topRight,  Offset bottomRight,  Offset bottomLeft)?  $default,) {final _that = this;
switch (_that) {
case _PageCorners() when $default != null:
return $default(_that.topLeft,_that.topRight,_that.bottomRight,_that.bottomLeft);case _:
  return null;

}
}

}

/// @nodoc


class _PageCorners extends PageCorners {
  const _PageCorners({required this.topLeft, required this.topRight, required this.bottomRight, required this.bottomLeft}): super._();
  

@override final  Offset topLeft;
@override final  Offset topRight;
@override final  Offset bottomRight;
@override final  Offset bottomLeft;

/// Create a copy of PageCorners
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PageCornersCopyWith<_PageCorners> get copyWith => __$PageCornersCopyWithImpl<_PageCorners>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PageCorners&&(identical(other.topLeft, topLeft) || other.topLeft == topLeft)&&(identical(other.topRight, topRight) || other.topRight == topRight)&&(identical(other.bottomRight, bottomRight) || other.bottomRight == bottomRight)&&(identical(other.bottomLeft, bottomLeft) || other.bottomLeft == bottomLeft));
}


@override
int get hashCode {
    return Object.hash(runtimeType,topLeft,topRight,bottomRight,bottomLeft);
}

@override
String toString() {
    return 'PageCorners(topLeft: $topLeft, topRight: $topRight, bottomRight: $bottomRight, bottomLeft: $bottomLeft)';
}


}

/// @nodoc
abstract mixin class _$PageCornersCopyWith<$Res> implements $PageCornersCopyWith<$Res> {
  factory _$PageCornersCopyWith(_PageCorners value, $Res Function(_PageCorners) _then) = __$PageCornersCopyWithImpl;
@override @useResult
$Res call({
 Offset topLeft, Offset topRight, Offset bottomRight, Offset bottomLeft
});




}
/// @nodoc
class __$PageCornersCopyWithImpl<$Res>
    implements _$PageCornersCopyWith<$Res> {
  __$PageCornersCopyWithImpl(this._self, this._then);

  final _PageCorners _self;
  final $Res Function(_PageCorners) _then;

/// Create a copy of PageCorners
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? topLeft = null,Object? topRight = null,Object? bottomRight = null,Object? bottomLeft = null,}) {
  return _then(_PageCorners(
topLeft: null == topLeft ? _self.topLeft : topLeft // ignore: cast_nullable_to_non_nullable
as Offset,topRight: null == topRight ? _self.topRight : topRight // ignore: cast_nullable_to_non_nullable
as Offset,bottomRight: null == bottomRight ? _self.bottomRight : bottomRight // ignore: cast_nullable_to_non_nullable
as Offset,bottomLeft: null == bottomLeft ? _self.bottomLeft : bottomLeft // ignore: cast_nullable_to_non_nullable
as Offset,
  ));
}


}

// dart format on
