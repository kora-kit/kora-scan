// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_options.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportOptions {

 ExportFormat get format; ExportPaper? get paper; String? get fileName; int? get targetBytes; bool get textLayer; bool get markings; List<String>? get pageIds; ImageFileFormat get imageFormat; bool get wordPictures; String? get password; String? get watermark; bool get exportWhatIsReady;
/// Create a copy of ExportOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportOptionsCopyWith<ExportOptions> get copyWith => _$ExportOptionsCopyWithImpl<ExportOptions>(this as ExportOptions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportOptions&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.paper, _this.paper) || other.paper == _this.paper)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.targetBytes, _this.targetBytes) || other.targetBytes == _this.targetBytes)&&(identical(other.textLayer, _this.textLayer) || other.textLayer == _this.textLayer)&&(identical(other.markings, _this.markings) || other.markings == _this.markings)&&const DeepCollectionEquality().equals(other.pageIds, _this.pageIds)&&(identical(other.imageFormat, _this.imageFormat) || other.imageFormat == _this.imageFormat)&&(identical(other.wordPictures, _this.wordPictures) || other.wordPictures == _this.wordPictures)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.watermark, _this.watermark) || other.watermark == _this.watermark)&&(identical(other.exportWhatIsReady, _this.exportWhatIsReady) || other.exportWhatIsReady == _this.exportWhatIsReady));
}


@override
int get hashCode {
  final _this = this as ExportOptions;
  return Object.hash(runtimeType,_this.format,_this.paper,_this.fileName,_this.targetBytes,_this.textLayer,_this.markings,const DeepCollectionEquality().hash(_this.pageIds),_this.imageFormat,_this.wordPictures,_this.password,_this.watermark,_this.exportWhatIsReady);
}

@override
String toString() {
  final _this = this as ExportOptions;
  return 'ExportOptions(format: ${_this.format}, paper: ${_this.paper}, fileName: ${_this.fileName}, targetBytes: ${_this.targetBytes}, textLayer: ${_this.textLayer}, markings: ${_this.markings}, pageIds: ${_this.pageIds}, imageFormat: ${_this.imageFormat}, wordPictures: ${_this.wordPictures}, password: ${_this.password}, watermark: ${_this.watermark}, exportWhatIsReady: ${_this.exportWhatIsReady})';
}


}

/// @nodoc
abstract mixin class $ExportOptionsCopyWith<$Res>  {
  factory $ExportOptionsCopyWith(ExportOptions value, $Res Function(ExportOptions) _then) = _$ExportOptionsCopyWithImpl;
@useResult
$Res call({
 ExportFormat format, ExportPaper? paper, String? fileName, int? targetBytes, bool textLayer, bool markings, List<String>? pageIds, ImageFileFormat imageFormat, bool wordPictures, String? password, String? watermark, bool exportWhatIsReady
});




}
/// @nodoc
class _$ExportOptionsCopyWithImpl<$Res>
    implements $ExportOptionsCopyWith<$Res> {
  _$ExportOptionsCopyWithImpl(this._self, this._then);

  final ExportOptions _self;
  final $Res Function(ExportOptions) _then;

/// Create a copy of ExportOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? paper = freezed,Object? fileName = freezed,Object? targetBytes = freezed,Object? textLayer = null,Object? markings = null,Object? pageIds = freezed,Object? imageFormat = null,Object? wordPictures = null,Object? password = freezed,Object? watermark = freezed,Object? exportWhatIsReady = null,}) {
  return _then(ExportOptions(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as ExportPaper?,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,targetBytes: freezed == targetBytes ? _self.targetBytes : targetBytes // ignore: cast_nullable_to_non_nullable
as int?,textLayer: null == textLayer ? _self.textLayer : textLayer // ignore: cast_nullable_to_non_nullable
as bool,markings: null == markings ? _self.markings : markings // ignore: cast_nullable_to_non_nullable
as bool,pageIds: freezed == pageIds ? _self.pageIds : pageIds // ignore: cast_nullable_to_non_nullable
as List<String>?,imageFormat: null == imageFormat ? _self.imageFormat : imageFormat // ignore: cast_nullable_to_non_nullable
as ImageFileFormat,wordPictures: null == wordPictures ? _self.wordPictures : wordPictures // ignore: cast_nullable_to_non_nullable
as bool,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,watermark: freezed == watermark ? _self.watermark : watermark // ignore: cast_nullable_to_non_nullable
as String?,exportWhatIsReady: null == exportWhatIsReady ? _self.exportWhatIsReady : exportWhatIsReady // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportOptions].
extension ExportOptionsPatterns on ExportOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportOptions value)  $default,){
final _that = this;
switch (_that) {
case _ExportOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportOptions value)?  $default,){
final _that = this;
switch (_that) {
case _ExportOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportFormat format,  ExportPaper? paper,  String? fileName,  int? targetBytes,  bool textLayer,  bool markings,  List<String>? pageIds,  ImageFileFormat imageFormat,  bool wordPictures,  String? password,  String? watermark,  bool exportWhatIsReady)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportOptions() when $default != null:
return $default(_that.format,_that.paper,_that.fileName,_that.targetBytes,_that.textLayer,_that.markings,_that.pageIds,_that.imageFormat,_that.wordPictures,_that.password,_that.watermark,_that.exportWhatIsReady);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportFormat format,  ExportPaper? paper,  String? fileName,  int? targetBytes,  bool textLayer,  bool markings,  List<String>? pageIds,  ImageFileFormat imageFormat,  bool wordPictures,  String? password,  String? watermark,  bool exportWhatIsReady)  $default,) {final _that = this;
switch (_that) {
case _ExportOptions():
return $default(_that.format,_that.paper,_that.fileName,_that.targetBytes,_that.textLayer,_that.markings,_that.pageIds,_that.imageFormat,_that.wordPictures,_that.password,_that.watermark,_that.exportWhatIsReady);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportFormat format,  ExportPaper? paper,  String? fileName,  int? targetBytes,  bool textLayer,  bool markings,  List<String>? pageIds,  ImageFileFormat imageFormat,  bool wordPictures,  String? password,  String? watermark,  bool exportWhatIsReady)?  $default,) {final _that = this;
switch (_that) {
case _ExportOptions() when $default != null:
return $default(_that.format,_that.paper,_that.fileName,_that.targetBytes,_that.textLayer,_that.markings,_that.pageIds,_that.imageFormat,_that.wordPictures,_that.password,_that.watermark,_that.exportWhatIsReady);case _:
  return null;

}
}

}

/// @nodoc


class _ExportOptions implements ExportOptions {
  const _ExportOptions({this.format = ExportFormat.pdf, this.paper, this.fileName, this.targetBytes, this.textLayer = true, this.markings = true,  List<String>? pageIds, this.imageFormat = ImageFileFormat.jpeg, this.wordPictures = false, this.password, this.watermark, this.exportWhatIsReady = false}): _pageIds = pageIds;
  

@override@JsonKey() final  ExportFormat format;
@override final  ExportPaper? paper;
@override final  String? fileName;
@override final  int? targetBytes;
@override@JsonKey() final  bool textLayer;
@override@JsonKey() final  bool markings;
 final  List<String>? _pageIds;
@override List<String>? get pageIds {
  final value = _pageIds;
  if (value == null) return null;
  if (_pageIds is EqualUnmodifiableListView) return _pageIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  ImageFileFormat imageFormat;
@override@JsonKey() final  bool wordPictures;
@override final  String? password;
@override final  String? watermark;
@override@JsonKey() final  bool exportWhatIsReady;

/// Create a copy of ExportOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportOptionsCopyWith<_ExportOptions> get copyWith => __$ExportOptionsCopyWithImpl<_ExportOptions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportOptions&&(identical(other.format, format) || other.format == format)&&(identical(other.paper, paper) || other.paper == paper)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.targetBytes, targetBytes) || other.targetBytes == targetBytes)&&(identical(other.textLayer, textLayer) || other.textLayer == textLayer)&&(identical(other.markings, markings) || other.markings == markings)&&const DeepCollectionEquality().equals(other.pageIds, _pageIds)&&(identical(other.imageFormat, imageFormat) || other.imageFormat == imageFormat)&&(identical(other.wordPictures, wordPictures) || other.wordPictures == wordPictures)&&(identical(other.password, password) || other.password == password)&&(identical(other.watermark, watermark) || other.watermark == watermark)&&(identical(other.exportWhatIsReady, exportWhatIsReady) || other.exportWhatIsReady == exportWhatIsReady));
}


@override
int get hashCode {
    return Object.hash(runtimeType,format,paper,fileName,targetBytes,textLayer,markings,const DeepCollectionEquality().hash(_pageIds),imageFormat,wordPictures,password,watermark,exportWhatIsReady);
}

@override
String toString() {
    return 'ExportOptions(format: $format, paper: $paper, fileName: $fileName, targetBytes: $targetBytes, textLayer: $textLayer, markings: $markings, pageIds: $pageIds, imageFormat: $imageFormat, wordPictures: $wordPictures, password: $password, watermark: $watermark, exportWhatIsReady: $exportWhatIsReady)';
}


}

/// @nodoc
abstract mixin class _$ExportOptionsCopyWith<$Res> implements $ExportOptionsCopyWith<$Res> {
  factory _$ExportOptionsCopyWith(_ExportOptions value, $Res Function(_ExportOptions) _then) = __$ExportOptionsCopyWithImpl;
@override @useResult
$Res call({
 ExportFormat format, ExportPaper? paper, String? fileName, int? targetBytes, bool textLayer, bool markings, List<String>? pageIds, ImageFileFormat imageFormat, bool wordPictures, String? password, String? watermark, bool exportWhatIsReady
});




}
/// @nodoc
class __$ExportOptionsCopyWithImpl<$Res>
    implements _$ExportOptionsCopyWith<$Res> {
  __$ExportOptionsCopyWithImpl(this._self, this._then);

  final _ExportOptions _self;
  final $Res Function(_ExportOptions) _then;

/// Create a copy of ExportOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? paper = freezed,Object? fileName = freezed,Object? targetBytes = freezed,Object? textLayer = null,Object? markings = null,Object? pageIds = freezed,Object? imageFormat = null,Object? wordPictures = null,Object? password = freezed,Object? watermark = freezed,Object? exportWhatIsReady = null,}) {
  return _then(_ExportOptions(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as ExportPaper?,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,targetBytes: freezed == targetBytes ? _self.targetBytes : targetBytes // ignore: cast_nullable_to_non_nullable
as int?,textLayer: null == textLayer ? _self.textLayer : textLayer // ignore: cast_nullable_to_non_nullable
as bool,markings: null == markings ? _self.markings : markings // ignore: cast_nullable_to_non_nullable
as bool,pageIds: freezed == pageIds ? _self._pageIds : pageIds // ignore: cast_nullable_to_non_nullable
as List<String>?,imageFormat: null == imageFormat ? _self.imageFormat : imageFormat // ignore: cast_nullable_to_non_nullable
as ImageFileFormat,wordPictures: null == wordPictures ? _self.wordPictures : wordPictures // ignore: cast_nullable_to_non_nullable
as bool,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,watermark: freezed == watermark ? _self.watermark : watermark // ignore: cast_nullable_to_non_nullable
as String?,exportWhatIsReady: null == exportWhatIsReady ? _self.exportWhatIsReady : exportWhatIsReady // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ExportSeed {

 List<String> get documentIds; ExportFormat get format; ExportPaper? get paper; List<String>? get pageIds;
/// Create a copy of ExportSeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportSeedCopyWith<ExportSeed> get copyWith => _$ExportSeedCopyWithImpl<ExportSeed>(this as ExportSeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportSeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportSeed&&const DeepCollectionEquality().equals(other.documentIds, _this.documentIds)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.paper, _this.paper) || other.paper == _this.paper)&&const DeepCollectionEquality().equals(other.pageIds, _this.pageIds));
}


@override
int get hashCode {
  final _this = this as ExportSeed;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.documentIds),_this.format,_this.paper,const DeepCollectionEquality().hash(_this.pageIds));
}

@override
String toString() {
  final _this = this as ExportSeed;
  return 'ExportSeed(documentIds: ${_this.documentIds}, format: ${_this.format}, paper: ${_this.paper}, pageIds: ${_this.pageIds})';
}


}

/// @nodoc
abstract mixin class $ExportSeedCopyWith<$Res>  {
  factory $ExportSeedCopyWith(ExportSeed value, $Res Function(ExportSeed) _then) = _$ExportSeedCopyWithImpl;
@useResult
$Res call({
 List<String> documentIds, ExportFormat format, ExportPaper? paper, List<String>? pageIds
});




}
/// @nodoc
class _$ExportSeedCopyWithImpl<$Res>
    implements $ExportSeedCopyWith<$Res> {
  _$ExportSeedCopyWithImpl(this._self, this._then);

  final ExportSeed _self;
  final $Res Function(ExportSeed) _then;

/// Create a copy of ExportSeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documentIds = null,Object? format = null,Object? paper = freezed,Object? pageIds = freezed,}) {
  return _then(ExportSeed(
documentIds: null == documentIds ? _self.documentIds : documentIds // ignore: cast_nullable_to_non_nullable
as List<String>,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as ExportPaper?,pageIds: freezed == pageIds ? _self.pageIds : pageIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportSeed].
extension ExportSeedPatterns on ExportSeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportSeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportSeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportSeed value)  $default,){
final _that = this;
switch (_that) {
case _ExportSeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportSeed value)?  $default,){
final _that = this;
switch (_that) {
case _ExportSeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> documentIds,  ExportFormat format,  ExportPaper? paper,  List<String>? pageIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportSeed() when $default != null:
return $default(_that.documentIds,_that.format,_that.paper,_that.pageIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> documentIds,  ExportFormat format,  ExportPaper? paper,  List<String>? pageIds)  $default,) {final _that = this;
switch (_that) {
case _ExportSeed():
return $default(_that.documentIds,_that.format,_that.paper,_that.pageIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> documentIds,  ExportFormat format,  ExportPaper? paper,  List<String>? pageIds)?  $default,) {final _that = this;
switch (_that) {
case _ExportSeed() when $default != null:
return $default(_that.documentIds,_that.format,_that.paper,_that.pageIds);case _:
  return null;

}
}

}

/// @nodoc


class _ExportSeed implements ExportSeed {
  const _ExportSeed({required  List<String> documentIds, this.format = ExportFormat.pdf, this.paper,  List<String>? pageIds}): _documentIds = documentIds,_pageIds = pageIds;
  

 final  List<String> _documentIds;
@override List<String> get documentIds {
  if (_documentIds is EqualUnmodifiableListView) return _documentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documentIds);
}

@override@JsonKey() final  ExportFormat format;
@override final  ExportPaper? paper;
 final  List<String>? _pageIds;
@override List<String>? get pageIds {
  final value = _pageIds;
  if (value == null) return null;
  if (_pageIds is EqualUnmodifiableListView) return _pageIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ExportSeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportSeedCopyWith<_ExportSeed> get copyWith => __$ExportSeedCopyWithImpl<_ExportSeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportSeed&&const DeepCollectionEquality().equals(other.documentIds, _documentIds)&&(identical(other.format, format) || other.format == format)&&(identical(other.paper, paper) || other.paper == paper)&&const DeepCollectionEquality().equals(other.pageIds, _pageIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_documentIds),format,paper,const DeepCollectionEquality().hash(_pageIds));
}

@override
String toString() {
    return 'ExportSeed(documentIds: $documentIds, format: $format, paper: $paper, pageIds: $pageIds)';
}


}

/// @nodoc
abstract mixin class _$ExportSeedCopyWith<$Res> implements $ExportSeedCopyWith<$Res> {
  factory _$ExportSeedCopyWith(_ExportSeed value, $Res Function(_ExportSeed) _then) = __$ExportSeedCopyWithImpl;
@override @useResult
$Res call({
 List<String> documentIds, ExportFormat format, ExportPaper? paper, List<String>? pageIds
});




}
/// @nodoc
class __$ExportSeedCopyWithImpl<$Res>
    implements _$ExportSeedCopyWith<$Res> {
  __$ExportSeedCopyWithImpl(this._self, this._then);

  final _ExportSeed _self;
  final $Res Function(_ExportSeed) _then;

/// Create a copy of ExportSeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documentIds = null,Object? format = null,Object? paper = freezed,Object? pageIds = freezed,}) {
  return _then(_ExportSeed(
documentIds: null == documentIds ? _self._documentIds : documentIds // ignore: cast_nullable_to_non_nullable
as List<String>,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as ExportPaper?,pageIds: freezed == pageIds ? _self._pageIds : pageIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
