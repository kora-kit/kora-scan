// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'page_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PageCard {

 PageSize get paper; CardBack? get back;
/// Create a copy of PageCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PageCardCopyWith<PageCard> get copyWith => _$PageCardCopyWithImpl<PageCard>(this as PageCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PageCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PageCard&&(identical(other.paper, _this.paper) || other.paper == _this.paper)&&(identical(other.back, _this.back) || other.back == _this.back));
}


@override
int get hashCode {
  final _this = this as PageCard;
  return Object.hash(runtimeType,_this.paper,_this.back);
}

@override
String toString() {
  final _this = this as PageCard;
  return 'PageCard(paper: ${_this.paper}, back: ${_this.back})';
}


}

/// @nodoc
abstract mixin class $PageCardCopyWith<$Res>  {
  factory $PageCardCopyWith(PageCard value, $Res Function(PageCard) _then) = _$PageCardCopyWithImpl;
@useResult
$Res call({
 PageSize paper, CardBack? back
});


$CardBackCopyWith<$Res>? get back;

}
/// @nodoc
class _$PageCardCopyWithImpl<$Res>
    implements $PageCardCopyWith<$Res> {
  _$PageCardCopyWithImpl(this._self, this._then);

  final PageCard _self;
  final $Res Function(PageCard) _then;

/// Create a copy of PageCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? paper = null,Object? back = freezed,}) {
  return _then(PageCard(
paper: null == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as PageSize,back: freezed == back ? _self.back : back // ignore: cast_nullable_to_non_nullable
as CardBack?,
  ));
}
/// Create a copy of PageCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardBackCopyWith<$Res>? get back {
    if (_self.back == null) {
    return null;
  }

  return $CardBackCopyWith<$Res>(_self.back!, (value) {
    return _then(_self.copyWith(back: value));
  });
}
}


/// Adds pattern-matching-related methods to [PageCard].
extension PageCardPatterns on PageCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PageCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PageCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PageCard value)  $default,){
final _that = this;
switch (_that) {
case _PageCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PageCard value)?  $default,){
final _that = this;
switch (_that) {
case _PageCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PageSize paper,  CardBack? back)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PageCard() when $default != null:
return $default(_that.paper,_that.back);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PageSize paper,  CardBack? back)  $default,) {final _that = this;
switch (_that) {
case _PageCard():
return $default(_that.paper,_that.back);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PageSize paper,  CardBack? back)?  $default,) {final _that = this;
switch (_that) {
case _PageCard() when $default != null:
return $default(_that.paper,_that.back);case _:
  return null;

}
}

}

/// @nodoc


class _PageCard implements PageCard {
  const _PageCard({required this.paper, this.back});
  

@override final  PageSize paper;
@override final  CardBack? back;

/// Create a copy of PageCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PageCardCopyWith<_PageCard> get copyWith => __$PageCardCopyWithImpl<_PageCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PageCard&&(identical(other.paper, paper) || other.paper == paper)&&(identical(other.back, back) || other.back == back));
}


@override
int get hashCode {
    return Object.hash(runtimeType,paper,back);
}

@override
String toString() {
    return 'PageCard(paper: $paper, back: $back)';
}


}

/// @nodoc
abstract mixin class _$PageCardCopyWith<$Res> implements $PageCardCopyWith<$Res> {
  factory _$PageCardCopyWith(_PageCard value, $Res Function(_PageCard) _then) = __$PageCardCopyWithImpl;
@override @useResult
$Res call({
 PageSize paper, CardBack? back
});


@override $CardBackCopyWith<$Res>? get back;

}
/// @nodoc
class __$PageCardCopyWithImpl<$Res>
    implements _$PageCardCopyWith<$Res> {
  __$PageCardCopyWithImpl(this._self, this._then);

  final _PageCard _self;
  final $Res Function(_PageCard) _then;

/// Create a copy of PageCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? paper = null,Object? back = freezed,}) {
  return _then(_PageCard(
paper: null == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as PageSize,back: freezed == back ? _self.back : back // ignore: cast_nullable_to_non_nullable
as CardBack?,
  ));
}

/// Create a copy of PageCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardBackCopyWith<$Res>? get back {
    if (_self.back == null) {
    return null;
  }

  return $CardBackCopyWith<$Res>(_self.back!, (value) {
    return _then(_self.copyWith(back: value));
  });
}
}

/// @nodoc
mixin _$CardBack {

 int get width; int get height; PageCorners? get corners;
/// Create a copy of CardBack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardBackCopyWith<CardBack> get copyWith => _$CardBackCopyWithImpl<CardBack>(this as CardBack, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CardBack;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardBack&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.corners, _this.corners) || other.corners == _this.corners));
}


@override
int get hashCode {
  final _this = this as CardBack;
  return Object.hash(runtimeType,_this.width,_this.height,_this.corners);
}

@override
String toString() {
  final _this = this as CardBack;
  return 'CardBack(width: ${_this.width}, height: ${_this.height}, corners: ${_this.corners})';
}


}

/// @nodoc
abstract mixin class $CardBackCopyWith<$Res>  {
  factory $CardBackCopyWith(CardBack value, $Res Function(CardBack) _then) = _$CardBackCopyWithImpl;
@useResult
$Res call({
 int width, int height, PageCorners? corners
});


$PageCornersCopyWith<$Res>? get corners;

}
/// @nodoc
class _$CardBackCopyWithImpl<$Res>
    implements $CardBackCopyWith<$Res> {
  _$CardBackCopyWithImpl(this._self, this._then);

  final CardBack _self;
  final $Res Function(CardBack) _then;

/// Create a copy of CardBack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? corners = freezed,}) {
  return _then(CardBack(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,corners: freezed == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners?,
  ));
}
/// Create a copy of CardBack
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res>? get corners {
    if (_self.corners == null) {
    return null;
  }

  return $PageCornersCopyWith<$Res>(_self.corners!, (value) {
    return _then(_self.copyWith(corners: value));
  });
}
}


/// Adds pattern-matching-related methods to [CardBack].
extension CardBackPatterns on CardBack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CardBack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CardBack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CardBack value)  $default,){
final _that = this;
switch (_that) {
case _CardBack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CardBack value)?  $default,){
final _that = this;
switch (_that) {
case _CardBack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int width,  int height,  PageCorners? corners)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CardBack() when $default != null:
return $default(_that.width,_that.height,_that.corners);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int width,  int height,  PageCorners? corners)  $default,) {final _that = this;
switch (_that) {
case _CardBack():
return $default(_that.width,_that.height,_that.corners);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int width,  int height,  PageCorners? corners)?  $default,) {final _that = this;
switch (_that) {
case _CardBack() when $default != null:
return $default(_that.width,_that.height,_that.corners);case _:
  return null;

}
}

}

/// @nodoc


class _CardBack implements CardBack {
  const _CardBack({required this.width, required this.height, required this.corners});
  

@override final  int width;
@override final  int height;
@override final  PageCorners? corners;

/// Create a copy of CardBack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardBackCopyWith<_CardBack> get copyWith => __$CardBackCopyWithImpl<_CardBack>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardBack&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.corners, corners) || other.corners == corners));
}


@override
int get hashCode {
    return Object.hash(runtimeType,width,height,corners);
}

@override
String toString() {
    return 'CardBack(width: $width, height: $height, corners: $corners)';
}


}

/// @nodoc
abstract mixin class _$CardBackCopyWith<$Res> implements $CardBackCopyWith<$Res> {
  factory _$CardBackCopyWith(_CardBack value, $Res Function(_CardBack) _then) = __$CardBackCopyWithImpl;
@override @useResult
$Res call({
 int width, int height, PageCorners? corners
});


@override $PageCornersCopyWith<$Res>? get corners;

}
/// @nodoc
class __$CardBackCopyWithImpl<$Res>
    implements _$CardBackCopyWith<$Res> {
  __$CardBackCopyWithImpl(this._self, this._then);

  final _CardBack _self;
  final $Res Function(_CardBack) _then;

/// Create a copy of CardBack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? corners = freezed,}) {
  return _then(_CardBack(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,corners: freezed == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners?,
  ));
}

/// Create a copy of CardBack
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res>? get corners {
    if (_self.corners == null) {
    return null;
  }

  return $PageCornersCopyWith<$Res>(_self.corners!, (value) {
    return _then(_self.copyWith(corners: value));
  });
}
}

// dart format on
