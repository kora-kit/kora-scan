// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'captured_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CapturedPage {

 String get fileId; String? get folderId; PageCorners? get detected; int get width; int get height; DateTime get capturedAt;
/// Create a copy of CapturedPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<CapturedPage> get copyWith => _$CapturedPageCopyWithImpl<CapturedPage>(this as CapturedPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CapturedPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CapturedPage&&(identical(other.fileId, _this.fileId) || other.fileId == _this.fileId)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.detected, _this.detected) || other.detected == _this.detected)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.capturedAt, _this.capturedAt) || other.capturedAt == _this.capturedAt));
}


@override
int get hashCode {
  final _this = this as CapturedPage;
  return Object.hash(runtimeType,_this.fileId,_this.folderId,_this.detected,_this.width,_this.height,_this.capturedAt);
}

@override
String toString() {
  final _this = this as CapturedPage;
  return 'CapturedPage(fileId: ${_this.fileId}, folderId: ${_this.folderId}, detected: ${_this.detected}, width: ${_this.width}, height: ${_this.height}, capturedAt: ${_this.capturedAt})';
}


}

/// @nodoc
abstract mixin class $CapturedPageCopyWith<$Res>  {
  factory $CapturedPageCopyWith(CapturedPage value, $Res Function(CapturedPage) _then) = _$CapturedPageCopyWithImpl;
@useResult
$Res call({
 String fileId, String? folderId, PageCorners? detected, int width, int height, DateTime capturedAt
});


$PageCornersCopyWith<$Res>? get detected;

}
/// @nodoc
class _$CapturedPageCopyWithImpl<$Res>
    implements $CapturedPageCopyWith<$Res> {
  _$CapturedPageCopyWithImpl(this._self, this._then);

  final CapturedPage _self;
  final $Res Function(CapturedPage) _then;

/// Create a copy of CapturedPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileId = null,Object? folderId = freezed,Object? detected = freezed,Object? width = null,Object? height = null,Object? capturedAt = null,}) {
  return _then(CapturedPage(
fileId: null == fileId ? _self.fileId : fileId // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,detected: freezed == detected ? _self.detected : detected // ignore: cast_nullable_to_non_nullable
as PageCorners?,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of CapturedPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res>? get detected {
    if (_self.detected == null) {
    return null;
  }

  return $PageCornersCopyWith<$Res>(_self.detected!, (value) {
    return _then(_self.copyWith(detected: value));
  });
}
}


/// Adds pattern-matching-related methods to [CapturedPage].
extension CapturedPagePatterns on CapturedPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CapturedPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CapturedPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CapturedPage value)  $default,){
final _that = this;
switch (_that) {
case _CapturedPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CapturedPage value)?  $default,){
final _that = this;
switch (_that) {
case _CapturedPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileId,  String? folderId,  PageCorners? detected,  int width,  int height,  DateTime capturedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CapturedPage() when $default != null:
return $default(_that.fileId,_that.folderId,_that.detected,_that.width,_that.height,_that.capturedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileId,  String? folderId,  PageCorners? detected,  int width,  int height,  DateTime capturedAt)  $default,) {final _that = this;
switch (_that) {
case _CapturedPage():
return $default(_that.fileId,_that.folderId,_that.detected,_that.width,_that.height,_that.capturedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileId,  String? folderId,  PageCorners? detected,  int width,  int height,  DateTime capturedAt)?  $default,) {final _that = this;
switch (_that) {
case _CapturedPage() when $default != null:
return $default(_that.fileId,_that.folderId,_that.detected,_that.width,_that.height,_that.capturedAt);case _:
  return null;

}
}

}

/// @nodoc


class _CapturedPage implements CapturedPage {
  const _CapturedPage({required this.fileId, required this.folderId, required this.detected, required this.width, required this.height, required this.capturedAt});
  

@override final  String fileId;
@override final  String? folderId;
@override final  PageCorners? detected;
@override final  int width;
@override final  int height;
@override final  DateTime capturedAt;

/// Create a copy of CapturedPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CapturedPageCopyWith<_CapturedPage> get copyWith => __$CapturedPageCopyWithImpl<_CapturedPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CapturedPage&&(identical(other.fileId, fileId) || other.fileId == fileId)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.detected, detected) || other.detected == detected)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.capturedAt, capturedAt) || other.capturedAt == capturedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fileId,folderId,detected,width,height,capturedAt);
}

@override
String toString() {
    return 'CapturedPage(fileId: $fileId, folderId: $folderId, detected: $detected, width: $width, height: $height, capturedAt: $capturedAt)';
}


}

/// @nodoc
abstract mixin class _$CapturedPageCopyWith<$Res> implements $CapturedPageCopyWith<$Res> {
  factory _$CapturedPageCopyWith(_CapturedPage value, $Res Function(_CapturedPage) _then) = __$CapturedPageCopyWithImpl;
@override @useResult
$Res call({
 String fileId, String? folderId, PageCorners? detected, int width, int height, DateTime capturedAt
});


@override $PageCornersCopyWith<$Res>? get detected;

}
/// @nodoc
class __$CapturedPageCopyWithImpl<$Res>
    implements _$CapturedPageCopyWith<$Res> {
  __$CapturedPageCopyWithImpl(this._self, this._then);

  final _CapturedPage _self;
  final $Res Function(_CapturedPage) _then;

/// Create a copy of CapturedPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileId = null,Object? folderId = freezed,Object? detected = freezed,Object? width = null,Object? height = null,Object? capturedAt = null,}) {
  return _then(_CapturedPage(
fileId: null == fileId ? _self.fileId : fileId // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,detected: freezed == detected ? _self.detected : detected // ignore: cast_nullable_to_non_nullable
as PageCorners?,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of CapturedPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res>? get detected {
    if (_self.detected == null) {
    return null;
  }

  return $PageCornersCopyWith<$Res>(_self.detected!, (value) {
    return _then(_self.copyWith(detected: value));
  });
}
}

// dart format on
