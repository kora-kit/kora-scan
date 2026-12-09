// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScanPage {

 String get id; int get position; int get width; int get height; PageCorners? get corners; PageLook get look; int get quarterTurns; bool get fromPdf; bool get erased; bool get flattened; PageSize? get pageSize; PageCard? get card;
/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanPageCopyWith<ScanPage> get copyWith => _$ScanPageCopyWithImpl<ScanPage>(this as ScanPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScanPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanPage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.corners, _this.corners) || other.corners == _this.corners)&&(identical(other.look, _this.look) || other.look == _this.look)&&(identical(other.quarterTurns, _this.quarterTurns) || other.quarterTurns == _this.quarterTurns)&&(identical(other.fromPdf, _this.fromPdf) || other.fromPdf == _this.fromPdf)&&(identical(other.erased, _this.erased) || other.erased == _this.erased)&&(identical(other.flattened, _this.flattened) || other.flattened == _this.flattened)&&(identical(other.pageSize, _this.pageSize) || other.pageSize == _this.pageSize)&&(identical(other.card, _this.card) || other.card == _this.card));
}


@override
int get hashCode {
  final _this = this as ScanPage;
  return Object.hash(runtimeType,_this.id,_this.position,_this.width,_this.height,_this.corners,_this.look,_this.quarterTurns,_this.fromPdf,_this.erased,_this.flattened,_this.pageSize,_this.card);
}

@override
String toString() {
  final _this = this as ScanPage;
  return 'ScanPage(id: ${_this.id}, position: ${_this.position}, width: ${_this.width}, height: ${_this.height}, corners: ${_this.corners}, look: ${_this.look}, quarterTurns: ${_this.quarterTurns}, fromPdf: ${_this.fromPdf}, erased: ${_this.erased}, flattened: ${_this.flattened}, pageSize: ${_this.pageSize}, card: ${_this.card})';
}


}

/// @nodoc
abstract mixin class $ScanPageCopyWith<$Res>  {
  factory $ScanPageCopyWith(ScanPage value, $Res Function(ScanPage) _then) = _$ScanPageCopyWithImpl;
@useResult
$Res call({
 String id, int position, int width, int height, PageCorners? corners, PageLook look, int quarterTurns, bool fromPdf, bool erased, bool flattened, PageSize? pageSize, PageCard? card
});


$PageCornersCopyWith<$Res>? get corners;$PageCardCopyWith<$Res>? get card;

}
/// @nodoc
class _$ScanPageCopyWithImpl<$Res>
    implements $ScanPageCopyWith<$Res> {
  _$ScanPageCopyWithImpl(this._self, this._then);

  final ScanPage _self;
  final $Res Function(ScanPage) _then;

/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,Object? width = null,Object? height = null,Object? corners = freezed,Object? look = null,Object? quarterTurns = null,Object? fromPdf = null,Object? erased = null,Object? flattened = null,Object? pageSize = freezed,Object? card = freezed,}) {
  return _then(ScanPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,corners: freezed == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners?,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,quarterTurns: null == quarterTurns ? _self.quarterTurns : quarterTurns // ignore: cast_nullable_to_non_nullable
as int,fromPdf: null == fromPdf ? _self.fromPdf : fromPdf // ignore: cast_nullable_to_non_nullable
as bool,erased: null == erased ? _self.erased : erased // ignore: cast_nullable_to_non_nullable
as bool,flattened: null == flattened ? _self.flattened : flattened // ignore: cast_nullable_to_non_nullable
as bool,pageSize: freezed == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as PageSize?,card: freezed == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as PageCard?,
  ));
}
/// Create a copy of ScanPage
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
}/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCardCopyWith<$Res>? get card {
    if (_self.card == null) {
    return null;
  }

  return $PageCardCopyWith<$Res>(_self.card!, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScanPage].
extension ScanPagePatterns on ScanPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanPage value)  $default,){
final _that = this;
switch (_that) {
case _ScanPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanPage value)?  $default,){
final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int position,  int width,  int height,  PageCorners? corners,  PageLook look,  int quarterTurns,  bool fromPdf,  bool erased,  bool flattened,  PageSize? pageSize,  PageCard? card)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
return $default(_that.id,_that.position,_that.width,_that.height,_that.corners,_that.look,_that.quarterTurns,_that.fromPdf,_that.erased,_that.flattened,_that.pageSize,_that.card);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int position,  int width,  int height,  PageCorners? corners,  PageLook look,  int quarterTurns,  bool fromPdf,  bool erased,  bool flattened,  PageSize? pageSize,  PageCard? card)  $default,) {final _that = this;
switch (_that) {
case _ScanPage():
return $default(_that.id,_that.position,_that.width,_that.height,_that.corners,_that.look,_that.quarterTurns,_that.fromPdf,_that.erased,_that.flattened,_that.pageSize,_that.card);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int position,  int width,  int height,  PageCorners? corners,  PageLook look,  int quarterTurns,  bool fromPdf,  bool erased,  bool flattened,  PageSize? pageSize,  PageCard? card)?  $default,) {final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
return $default(_that.id,_that.position,_that.width,_that.height,_that.corners,_that.look,_that.quarterTurns,_that.fromPdf,_that.erased,_that.flattened,_that.pageSize,_that.card);case _:
  return null;

}
}

}

/// @nodoc


class _ScanPage implements ScanPage {
  const _ScanPage({required this.id, required this.position, required this.width, required this.height, required this.corners, required this.look, required this.quarterTurns, this.fromPdf = false, this.erased = false, this.flattened = false, this.pageSize, this.card});
  

@override final  String id;
@override final  int position;
@override final  int width;
@override final  int height;
@override final  PageCorners? corners;
@override final  PageLook look;
@override final  int quarterTurns;
@override@JsonKey() final  bool fromPdf;
@override@JsonKey() final  bool erased;
@override@JsonKey() final  bool flattened;
@override final  PageSize? pageSize;
@override final  PageCard? card;

/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanPageCopyWith<_ScanPage> get copyWith => __$ScanPageCopyWithImpl<_ScanPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanPage&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.corners, corners) || other.corners == corners)&&(identical(other.look, look) || other.look == look)&&(identical(other.quarterTurns, quarterTurns) || other.quarterTurns == quarterTurns)&&(identical(other.fromPdf, fromPdf) || other.fromPdf == fromPdf)&&(identical(other.erased, erased) || other.erased == erased)&&(identical(other.flattened, flattened) || other.flattened == flattened)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.card, card) || other.card == card));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,position,width,height,corners,look,quarterTurns,fromPdf,erased,flattened,pageSize,card);
}

@override
String toString() {
    return 'ScanPage(id: $id, position: $position, width: $width, height: $height, corners: $corners, look: $look, quarterTurns: $quarterTurns, fromPdf: $fromPdf, erased: $erased, flattened: $flattened, pageSize: $pageSize, card: $card)';
}


}

/// @nodoc
abstract mixin class _$ScanPageCopyWith<$Res> implements $ScanPageCopyWith<$Res> {
  factory _$ScanPageCopyWith(_ScanPage value, $Res Function(_ScanPage) _then) = __$ScanPageCopyWithImpl;
@override @useResult
$Res call({
 String id, int position, int width, int height, PageCorners? corners, PageLook look, int quarterTurns, bool fromPdf, bool erased, bool flattened, PageSize? pageSize, PageCard? card
});


@override $PageCornersCopyWith<$Res>? get corners;@override $PageCardCopyWith<$Res>? get card;

}
/// @nodoc
class __$ScanPageCopyWithImpl<$Res>
    implements _$ScanPageCopyWith<$Res> {
  __$ScanPageCopyWithImpl(this._self, this._then);

  final _ScanPage _self;
  final $Res Function(_ScanPage) _then;

/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? width = null,Object? height = null,Object? corners = freezed,Object? look = null,Object? quarterTurns = null,Object? fromPdf = null,Object? erased = null,Object? flattened = null,Object? pageSize = freezed,Object? card = freezed,}) {
  return _then(_ScanPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,corners: freezed == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners?,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,quarterTurns: null == quarterTurns ? _self.quarterTurns : quarterTurns // ignore: cast_nullable_to_non_nullable
as int,fromPdf: null == fromPdf ? _self.fromPdf : fromPdf // ignore: cast_nullable_to_non_nullable
as bool,erased: null == erased ? _self.erased : erased // ignore: cast_nullable_to_non_nullable
as bool,flattened: null == flattened ? _self.flattened : flattened // ignore: cast_nullable_to_non_nullable
as bool,pageSize: freezed == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as PageSize?,card: freezed == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as PageCard?,
  ));
}

/// Create a copy of ScanPage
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
}/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCardCopyWith<$Res>? get card {
    if (_self.card == null) {
    return null;
  }

  return $PageCardCopyWith<$Res>(_self.card!, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
