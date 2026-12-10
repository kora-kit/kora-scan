// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_facts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentFacts {

 DateTime get createdAt; DateTime get changedAt; bool get importedPdf; int get storedBytes; List<String> get languages; List<String> get supportedLanguages; String? get recogniserVersion; int get markings;
/// Create a copy of DocumentFacts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentFactsCopyWith<DocumentFacts> get copyWith => _$DocumentFactsCopyWithImpl<DocumentFacts>(this as DocumentFacts, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DocumentFacts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentFacts&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.changedAt, _this.changedAt) || other.changedAt == _this.changedAt)&&(identical(other.importedPdf, _this.importedPdf) || other.importedPdf == _this.importedPdf)&&(identical(other.storedBytes, _this.storedBytes) || other.storedBytes == _this.storedBytes)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&const DeepCollectionEquality().equals(other.supportedLanguages, _this.supportedLanguages)&&(identical(other.recogniserVersion, _this.recogniserVersion) || other.recogniserVersion == _this.recogniserVersion)&&(identical(other.markings, _this.markings) || other.markings == _this.markings));
}


@override
int get hashCode {
  final _this = this as DocumentFacts;
  return Object.hash(runtimeType,_this.createdAt,_this.changedAt,_this.importedPdf,_this.storedBytes,const DeepCollectionEquality().hash(_this.languages),const DeepCollectionEquality().hash(_this.supportedLanguages),_this.recogniserVersion,_this.markings);
}

@override
String toString() {
  final _this = this as DocumentFacts;
  return 'DocumentFacts(createdAt: ${_this.createdAt}, changedAt: ${_this.changedAt}, importedPdf: ${_this.importedPdf}, storedBytes: ${_this.storedBytes}, languages: ${_this.languages}, supportedLanguages: ${_this.supportedLanguages}, recogniserVersion: ${_this.recogniserVersion}, markings: ${_this.markings})';
}


}

/// @nodoc
abstract mixin class $DocumentFactsCopyWith<$Res>  {
  factory $DocumentFactsCopyWith(DocumentFacts value, $Res Function(DocumentFacts) _then) = _$DocumentFactsCopyWithImpl;
@useResult
$Res call({
 DateTime createdAt, DateTime changedAt, bool importedPdf, int storedBytes, List<String> languages, List<String> supportedLanguages, String? recogniserVersion, int markings
});




}
/// @nodoc
class _$DocumentFactsCopyWithImpl<$Res>
    implements $DocumentFactsCopyWith<$Res> {
  _$DocumentFactsCopyWithImpl(this._self, this._then);

  final DocumentFacts _self;
  final $Res Function(DocumentFacts) _then;

/// Create a copy of DocumentFacts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdAt = null,Object? changedAt = null,Object? importedPdf = null,Object? storedBytes = null,Object? languages = null,Object? supportedLanguages = null,Object? recogniserVersion = freezed,Object? markings = null,}) {
  return _then(DocumentFacts(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime,importedPdf: null == importedPdf ? _self.importedPdf : importedPdf // ignore: cast_nullable_to_non_nullable
as bool,storedBytes: null == storedBytes ? _self.storedBytes : storedBytes // ignore: cast_nullable_to_non_nullable
as int,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,supportedLanguages: null == supportedLanguages ? _self.supportedLanguages : supportedLanguages // ignore: cast_nullable_to_non_nullable
as List<String>,recogniserVersion: freezed == recogniserVersion ? _self.recogniserVersion : recogniserVersion // ignore: cast_nullable_to_non_nullable
as String?,markings: null == markings ? _self.markings : markings // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentFacts].
extension DocumentFactsPatterns on DocumentFacts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentFacts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentFacts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentFacts value)  $default,){
final _that = this;
switch (_that) {
case _DocumentFacts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentFacts value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentFacts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime createdAt,  DateTime changedAt,  bool importedPdf,  int storedBytes,  List<String> languages,  List<String> supportedLanguages,  String? recogniserVersion,  int markings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentFacts() when $default != null:
return $default(_that.createdAt,_that.changedAt,_that.importedPdf,_that.storedBytes,_that.languages,_that.supportedLanguages,_that.recogniserVersion,_that.markings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime createdAt,  DateTime changedAt,  bool importedPdf,  int storedBytes,  List<String> languages,  List<String> supportedLanguages,  String? recogniserVersion,  int markings)  $default,) {final _that = this;
switch (_that) {
case _DocumentFacts():
return $default(_that.createdAt,_that.changedAt,_that.importedPdf,_that.storedBytes,_that.languages,_that.supportedLanguages,_that.recogniserVersion,_that.markings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime createdAt,  DateTime changedAt,  bool importedPdf,  int storedBytes,  List<String> languages,  List<String> supportedLanguages,  String? recogniserVersion,  int markings)?  $default,) {final _that = this;
switch (_that) {
case _DocumentFacts() when $default != null:
return $default(_that.createdAt,_that.changedAt,_that.importedPdf,_that.storedBytes,_that.languages,_that.supportedLanguages,_that.recogniserVersion,_that.markings);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentFacts implements DocumentFacts {
  const _DocumentFacts({required this.createdAt, required this.changedAt, required this.importedPdf, required this.storedBytes, required  List<String> languages, required  List<String> supportedLanguages, required this.recogniserVersion, required this.markings}): _languages = languages,_supportedLanguages = supportedLanguages;
  

@override final  DateTime createdAt;
@override final  DateTime changedAt;
@override final  bool importedPdf;
@override final  int storedBytes;
 final  List<String> _languages;
@override List<String> get languages {
  if (_languages is EqualUnmodifiableListView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_languages);
}

 final  List<String> _supportedLanguages;
@override List<String> get supportedLanguages {
  if (_supportedLanguages is EqualUnmodifiableListView) return _supportedLanguages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportedLanguages);
}

@override final  String? recogniserVersion;
@override final  int markings;

/// Create a copy of DocumentFacts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentFactsCopyWith<_DocumentFacts> get copyWith => __$DocumentFactsCopyWithImpl<_DocumentFacts>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentFacts&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.changedAt, changedAt) || other.changedAt == changedAt)&&(identical(other.importedPdf, importedPdf) || other.importedPdf == importedPdf)&&(identical(other.storedBytes, storedBytes) || other.storedBytes == storedBytes)&&const DeepCollectionEquality().equals(other.languages, _languages)&&const DeepCollectionEquality().equals(other.supportedLanguages, _supportedLanguages)&&(identical(other.recogniserVersion, recogniserVersion) || other.recogniserVersion == recogniserVersion)&&(identical(other.markings, markings) || other.markings == markings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,createdAt,changedAt,importedPdf,storedBytes,const DeepCollectionEquality().hash(_languages),const DeepCollectionEquality().hash(_supportedLanguages),recogniserVersion,markings);
}

@override
String toString() {
    return 'DocumentFacts(createdAt: $createdAt, changedAt: $changedAt, importedPdf: $importedPdf, storedBytes: $storedBytes, languages: $languages, supportedLanguages: $supportedLanguages, recogniserVersion: $recogniserVersion, markings: $markings)';
}


}

/// @nodoc
abstract mixin class _$DocumentFactsCopyWith<$Res> implements $DocumentFactsCopyWith<$Res> {
  factory _$DocumentFactsCopyWith(_DocumentFacts value, $Res Function(_DocumentFacts) _then) = __$DocumentFactsCopyWithImpl;
@override @useResult
$Res call({
 DateTime createdAt, DateTime changedAt, bool importedPdf, int storedBytes, List<String> languages, List<String> supportedLanguages, String? recogniserVersion, int markings
});




}
/// @nodoc
class __$DocumentFactsCopyWithImpl<$Res>
    implements _$DocumentFactsCopyWith<$Res> {
  __$DocumentFactsCopyWithImpl(this._self, this._then);

  final _DocumentFacts _self;
  final $Res Function(_DocumentFacts) _then;

/// Create a copy of DocumentFacts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdAt = null,Object? changedAt = null,Object? importedPdf = null,Object? storedBytes = null,Object? languages = null,Object? supportedLanguages = null,Object? recogniserVersion = freezed,Object? markings = null,}) {
  return _then(_DocumentFacts(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime,importedPdf: null == importedPdf ? _self.importedPdf : importedPdf // ignore: cast_nullable_to_non_nullable
as bool,storedBytes: null == storedBytes ? _self.storedBytes : storedBytes // ignore: cast_nullable_to_non_nullable
as int,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,supportedLanguages: null == supportedLanguages ? _self._supportedLanguages : supportedLanguages // ignore: cast_nullable_to_non_nullable
as List<String>,recogniserVersion: freezed == recogniserVersion ? _self.recogniserVersion : recogniserVersion // ignore: cast_nullable_to_non_nullable
as String?,markings: null == markings ? _self.markings : markings // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
