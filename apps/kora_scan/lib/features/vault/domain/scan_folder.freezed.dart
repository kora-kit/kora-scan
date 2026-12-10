// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_folder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScanFolder {

 String get id; String get name; DateTime get createdAt; String? get parentId; int get depth; int get documentCount;
/// Create a copy of ScanFolder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanFolderCopyWith<ScanFolder> get copyWith => _$ScanFolderCopyWithImpl<ScanFolder>(this as ScanFolder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScanFolder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanFolder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.depth, _this.depth) || other.depth == _this.depth)&&(identical(other.documentCount, _this.documentCount) || other.documentCount == _this.documentCount));
}


@override
int get hashCode {
  final _this = this as ScanFolder;
  return Object.hash(runtimeType,_this.id,_this.name,_this.createdAt,_this.parentId,_this.depth,_this.documentCount);
}

@override
String toString() {
  final _this = this as ScanFolder;
  return 'ScanFolder(id: ${_this.id}, name: ${_this.name}, createdAt: ${_this.createdAt}, parentId: ${_this.parentId}, depth: ${_this.depth}, documentCount: ${_this.documentCount})';
}


}

/// @nodoc
abstract mixin class $ScanFolderCopyWith<$Res>  {
  factory $ScanFolderCopyWith(ScanFolder value, $Res Function(ScanFolder) _then) = _$ScanFolderCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime createdAt, String? parentId, int depth, int documentCount
});




}
/// @nodoc
class _$ScanFolderCopyWithImpl<$Res>
    implements $ScanFolderCopyWith<$Res> {
  _$ScanFolderCopyWithImpl(this._self, this._then);

  final ScanFolder _self;
  final $Res Function(ScanFolder) _then;

/// Create a copy of ScanFolder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? parentId = freezed,Object? depth = null,Object? documentCount = null,}) {
  return _then(ScanFolder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,depth: null == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as int,documentCount: null == documentCount ? _self.documentCount : documentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanFolder].
extension ScanFolderPatterns on ScanFolder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanFolder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanFolder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanFolder value)  $default,){
final _that = this;
switch (_that) {
case _ScanFolder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanFolder value)?  $default,){
final _that = this;
switch (_that) {
case _ScanFolder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime createdAt,  String? parentId,  int depth,  int documentCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanFolder() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.parentId,_that.depth,_that.documentCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime createdAt,  String? parentId,  int depth,  int documentCount)  $default,) {final _that = this;
switch (_that) {
case _ScanFolder():
return $default(_that.id,_that.name,_that.createdAt,_that.parentId,_that.depth,_that.documentCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime createdAt,  String? parentId,  int depth,  int documentCount)?  $default,) {final _that = this;
switch (_that) {
case _ScanFolder() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.parentId,_that.depth,_that.documentCount);case _:
  return null;

}
}

}

/// @nodoc


class _ScanFolder implements ScanFolder {
  const _ScanFolder({required this.id, required this.name, required this.createdAt, this.parentId, this.depth = 1, this.documentCount = 0});
  

@override final  String id;
@override final  String name;
@override final  DateTime createdAt;
@override final  String? parentId;
@override@JsonKey() final  int depth;
@override@JsonKey() final  int documentCount;

/// Create a copy of ScanFolder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanFolderCopyWith<_ScanFolder> get copyWith => __$ScanFolderCopyWithImpl<_ScanFolder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanFolder&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.depth, depth) || other.depth == depth)&&(identical(other.documentCount, documentCount) || other.documentCount == documentCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,createdAt,parentId,depth,documentCount);
}

@override
String toString() {
    return 'ScanFolder(id: $id, name: $name, createdAt: $createdAt, parentId: $parentId, depth: $depth, documentCount: $documentCount)';
}


}

/// @nodoc
abstract mixin class _$ScanFolderCopyWith<$Res> implements $ScanFolderCopyWith<$Res> {
  factory _$ScanFolderCopyWith(_ScanFolder value, $Res Function(_ScanFolder) _then) = __$ScanFolderCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime createdAt, String? parentId, int depth, int documentCount
});




}
/// @nodoc
class __$ScanFolderCopyWithImpl<$Res>
    implements _$ScanFolderCopyWith<$Res> {
  __$ScanFolderCopyWithImpl(this._self, this._then);

  final _ScanFolder _self;
  final $Res Function(_ScanFolder) _then;

/// Create a copy of ScanFolder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? parentId = freezed,Object? depth = null,Object? documentCount = null,}) {
  return _then(_ScanFolder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,depth: null == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as int,documentCount: null == documentCount ? _self.documentCount : documentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
