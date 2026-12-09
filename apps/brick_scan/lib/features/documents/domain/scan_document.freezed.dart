// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScanDocument {

 String get id; String? get folderId; String get title; int get pageCount; DateTime get changedAt; DateTime? get createdAt; DateTime? get pinnedAt; bool get titleIsDefault;
/// Create a copy of ScanDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanDocumentCopyWith<ScanDocument> get copyWith => _$ScanDocumentCopyWithImpl<ScanDocument>(this as ScanDocument, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScanDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.changedAt, _this.changedAt) || other.changedAt == _this.changedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.pinnedAt, _this.pinnedAt) || other.pinnedAt == _this.pinnedAt)&&(identical(other.titleIsDefault, _this.titleIsDefault) || other.titleIsDefault == _this.titleIsDefault));
}


@override
int get hashCode {
  final _this = this as ScanDocument;
  return Object.hash(runtimeType,_this.id,_this.folderId,_this.title,_this.pageCount,_this.changedAt,_this.createdAt,_this.pinnedAt,_this.titleIsDefault);
}

@override
String toString() {
  final _this = this as ScanDocument;
  return 'ScanDocument(id: ${_this.id}, folderId: ${_this.folderId}, title: ${_this.title}, pageCount: ${_this.pageCount}, changedAt: ${_this.changedAt}, createdAt: ${_this.createdAt}, pinnedAt: ${_this.pinnedAt}, titleIsDefault: ${_this.titleIsDefault})';
}


}

/// @nodoc
abstract mixin class $ScanDocumentCopyWith<$Res>  {
  factory $ScanDocumentCopyWith(ScanDocument value, $Res Function(ScanDocument) _then) = _$ScanDocumentCopyWithImpl;
@useResult
$Res call({
 String id, String? folderId, String title, int pageCount, DateTime changedAt, DateTime? createdAt, DateTime? pinnedAt, bool titleIsDefault
});




}
/// @nodoc
class _$ScanDocumentCopyWithImpl<$Res>
    implements $ScanDocumentCopyWith<$Res> {
  _$ScanDocumentCopyWithImpl(this._self, this._then);

  final ScanDocument _self;
  final $Res Function(ScanDocument) _then;

/// Create a copy of ScanDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? folderId = freezed,Object? title = null,Object? pageCount = null,Object? changedAt = null,Object? createdAt = freezed,Object? pinnedAt = freezed,Object? titleIsDefault = null,}) {
  return _then(ScanDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pinnedAt: freezed == pinnedAt ? _self.pinnedAt : pinnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,titleIsDefault: null == titleIsDefault ? _self.titleIsDefault : titleIsDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanDocument].
extension ScanDocumentPatterns on ScanDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanDocument value)  $default,){
final _that = this;
switch (_that) {
case _ScanDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanDocument value)?  $default,){
final _that = this;
switch (_that) {
case _ScanDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? folderId,  String title,  int pageCount,  DateTime changedAt,  DateTime? createdAt,  DateTime? pinnedAt,  bool titleIsDefault)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanDocument() when $default != null:
return $default(_that.id,_that.folderId,_that.title,_that.pageCount,_that.changedAt,_that.createdAt,_that.pinnedAt,_that.titleIsDefault);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? folderId,  String title,  int pageCount,  DateTime changedAt,  DateTime? createdAt,  DateTime? pinnedAt,  bool titleIsDefault)  $default,) {final _that = this;
switch (_that) {
case _ScanDocument():
return $default(_that.id,_that.folderId,_that.title,_that.pageCount,_that.changedAt,_that.createdAt,_that.pinnedAt,_that.titleIsDefault);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? folderId,  String title,  int pageCount,  DateTime changedAt,  DateTime? createdAt,  DateTime? pinnedAt,  bool titleIsDefault)?  $default,) {final _that = this;
switch (_that) {
case _ScanDocument() when $default != null:
return $default(_that.id,_that.folderId,_that.title,_that.pageCount,_that.changedAt,_that.createdAt,_that.pinnedAt,_that.titleIsDefault);case _:
  return null;

}
}

}

/// @nodoc


class _ScanDocument implements ScanDocument {
  const _ScanDocument({required this.id, required this.folderId, required this.title, required this.pageCount, required this.changedAt, this.createdAt, this.pinnedAt, this.titleIsDefault = false});
  

@override final  String id;
@override final  String? folderId;
@override final  String title;
@override final  int pageCount;
@override final  DateTime changedAt;
@override final  DateTime? createdAt;
@override final  DateTime? pinnedAt;
@override@JsonKey() final  bool titleIsDefault;

/// Create a copy of ScanDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanDocumentCopyWith<_ScanDocument> get copyWith => __$ScanDocumentCopyWithImpl<_ScanDocument>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.title, title) || other.title == title)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.changedAt, changedAt) || other.changedAt == changedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.pinnedAt, pinnedAt) || other.pinnedAt == pinnedAt)&&(identical(other.titleIsDefault, titleIsDefault) || other.titleIsDefault == titleIsDefault));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,folderId,title,pageCount,changedAt,createdAt,pinnedAt,titleIsDefault);
}

@override
String toString() {
    return 'ScanDocument(id: $id, folderId: $folderId, title: $title, pageCount: $pageCount, changedAt: $changedAt, createdAt: $createdAt, pinnedAt: $pinnedAt, titleIsDefault: $titleIsDefault)';
}


}

/// @nodoc
abstract mixin class _$ScanDocumentCopyWith<$Res> implements $ScanDocumentCopyWith<$Res> {
  factory _$ScanDocumentCopyWith(_ScanDocument value, $Res Function(_ScanDocument) _then) = __$ScanDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, String? folderId, String title, int pageCount, DateTime changedAt, DateTime? createdAt, DateTime? pinnedAt, bool titleIsDefault
});




}
/// @nodoc
class __$ScanDocumentCopyWithImpl<$Res>
    implements _$ScanDocumentCopyWith<$Res> {
  __$ScanDocumentCopyWithImpl(this._self, this._then);

  final _ScanDocument _self;
  final $Res Function(_ScanDocument) _then;

/// Create a copy of ScanDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? folderId = freezed,Object? title = null,Object? pageCount = null,Object? changedAt = null,Object? createdAt = freezed,Object? pinnedAt = freezed,Object? titleIsDefault = null,}) {
  return _then(_ScanDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pinnedAt: freezed == pinnedAt ? _self.pinnedAt : pinnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,titleIsDefault: null == titleIsDefault ? _self.titleIsDefault : titleIsDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
