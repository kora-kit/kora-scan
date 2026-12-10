// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentDetail {

 ScanDocument get document; List<ScanPage> get pages;
/// Create a copy of DocumentDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentDetailCopyWith<DocumentDetail> get copyWith => _$DocumentDetailCopyWithImpl<DocumentDetail>(this as DocumentDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DocumentDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentDetail&&(identical(other.document, _this.document) || other.document == _this.document)&&const DeepCollectionEquality().equals(other.pages, _this.pages));
}


@override
int get hashCode {
  final _this = this as DocumentDetail;
  return Object.hash(runtimeType,_this.document,const DeepCollectionEquality().hash(_this.pages));
}

@override
String toString() {
  final _this = this as DocumentDetail;
  return 'DocumentDetail(document: ${_this.document}, pages: ${_this.pages})';
}


}

/// @nodoc
abstract mixin class $DocumentDetailCopyWith<$Res>  {
  factory $DocumentDetailCopyWith(DocumentDetail value, $Res Function(DocumentDetail) _then) = _$DocumentDetailCopyWithImpl;
@useResult
$Res call({
 ScanDocument document, List<ScanPage> pages
});


$ScanDocumentCopyWith<$Res> get document;

}
/// @nodoc
class _$DocumentDetailCopyWithImpl<$Res>
    implements $DocumentDetailCopyWith<$Res> {
  _$DocumentDetailCopyWithImpl(this._self, this._then);

  final DocumentDetail _self;
  final $Res Function(DocumentDetail) _then;

/// Create a copy of DocumentDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? document = null,Object? pages = null,}) {
  return _then(DocumentDetail(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as ScanDocument,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<ScanPage>,
  ));
}
/// Create a copy of DocumentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanDocumentCopyWith<$Res> get document {
  
  return $ScanDocumentCopyWith<$Res>(_self.document, (value) {
    return _then(_self.copyWith(document: value));
  });
}
}


/// Adds pattern-matching-related methods to [DocumentDetail].
extension DocumentDetailPatterns on DocumentDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentDetail value)  $default,){
final _that = this;
switch (_that) {
case _DocumentDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentDetail value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScanDocument document,  List<ScanPage> pages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentDetail() when $default != null:
return $default(_that.document,_that.pages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScanDocument document,  List<ScanPage> pages)  $default,) {final _that = this;
switch (_that) {
case _DocumentDetail():
return $default(_that.document,_that.pages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScanDocument document,  List<ScanPage> pages)?  $default,) {final _that = this;
switch (_that) {
case _DocumentDetail() when $default != null:
return $default(_that.document,_that.pages);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentDetail implements DocumentDetail {
  const _DocumentDetail({required this.document, required  List<ScanPage> pages}): _pages = pages;
  

@override final  ScanDocument document;
 final  List<ScanPage> _pages;
@override List<ScanPage> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}


/// Create a copy of DocumentDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentDetailCopyWith<_DocumentDetail> get copyWith => __$DocumentDetailCopyWithImpl<_DocumentDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentDetail&&(identical(other.document, document) || other.document == document)&&const DeepCollectionEquality().equals(other.pages, _pages));
}


@override
int get hashCode {
    return Object.hash(runtimeType,document,const DeepCollectionEquality().hash(_pages));
}

@override
String toString() {
    return 'DocumentDetail(document: $document, pages: $pages)';
}


}

/// @nodoc
abstract mixin class _$DocumentDetailCopyWith<$Res> implements $DocumentDetailCopyWith<$Res> {
  factory _$DocumentDetailCopyWith(_DocumentDetail value, $Res Function(_DocumentDetail) _then) = __$DocumentDetailCopyWithImpl;
@override @useResult
$Res call({
 ScanDocument document, List<ScanPage> pages
});


@override $ScanDocumentCopyWith<$Res> get document;

}
/// @nodoc
class __$DocumentDetailCopyWithImpl<$Res>
    implements _$DocumentDetailCopyWith<$Res> {
  __$DocumentDetailCopyWithImpl(this._self, this._then);

  final _DocumentDetail _self;
  final $Res Function(_DocumentDetail) _then;

/// Create a copy of DocumentDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? document = null,Object? pages = null,}) {
  return _then(_DocumentDetail(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as ScanDocument,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<ScanPage>,
  ));
}

/// Create a copy of DocumentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanDocumentCopyWith<$Res> get document {
  
  return $ScanDocumentCopyWith<$Res>(_self.document, (value) {
    return _then(_self.copyWith(document: value));
  });
}
}

// dart format on
