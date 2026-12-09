// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'look_editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LookEditorState {

 ScanPage get page; List<ScanPage> get pages; PageLook get look; Adjustment get adjustment; LookPreview get shown; Map<PageLook, Uint8List> get thumbnails; Set<PageLook> get missing; bool get everyPage; DocumentFailure? get failure;
/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookEditorStateCopyWith<LookEditorState> get copyWith => _$LookEditorStateCopyWithImpl<LookEditorState>(this as LookEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LookEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookEditorState&&(identical(other.page, _this.page) || other.page == _this.page)&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&(identical(other.look, _this.look) || other.look == _this.look)&&(identical(other.adjustment, _this.adjustment) || other.adjustment == _this.adjustment)&&(identical(other.shown, _this.shown) || other.shown == _this.shown)&&const DeepCollectionEquality().equals(other.thumbnails, _this.thumbnails)&&const DeepCollectionEquality().equals(other.missing, _this.missing)&&(identical(other.everyPage, _this.everyPage) || other.everyPage == _this.everyPage)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as LookEditorState;
  return Object.hash(runtimeType,_this.page,const DeepCollectionEquality().hash(_this.pages),_this.look,_this.adjustment,_this.shown,const DeepCollectionEquality().hash(_this.thumbnails),const DeepCollectionEquality().hash(_this.missing),_this.everyPage,_this.failure);
}

@override
String toString() {
  final _this = this as LookEditorState;
  return 'LookEditorState(page: ${_this.page}, pages: ${_this.pages}, look: ${_this.look}, adjustment: ${_this.adjustment}, shown: ${_this.shown}, thumbnails: ${_this.thumbnails}, missing: ${_this.missing}, everyPage: ${_this.everyPage}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $LookEditorStateCopyWith<$Res>  {
  factory $LookEditorStateCopyWith(LookEditorState value, $Res Function(LookEditorState) _then) = _$LookEditorStateCopyWithImpl;
@useResult
$Res call({
 ScanPage page, List<ScanPage> pages, PageLook look, Adjustment adjustment, LookPreview shown, Map<PageLook, Uint8List> thumbnails, Set<PageLook> missing, bool everyPage, DocumentFailure? failure
});


$ScanPageCopyWith<$Res> get page;$LookPreviewCopyWith<$Res> get shown;

}
/// @nodoc
class _$LookEditorStateCopyWithImpl<$Res>
    implements $LookEditorStateCopyWith<$Res> {
  _$LookEditorStateCopyWithImpl(this._self, this._then);

  final LookEditorState _self;
  final $Res Function(LookEditorState) _then;

/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? pages = null,Object? look = null,Object? adjustment = null,Object? shown = null,Object? thumbnails = null,Object? missing = null,Object? everyPage = null,Object? failure = freezed,}) {
  return _then(LookEditorState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as ScanPage,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<ScanPage>,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,adjustment: null == adjustment ? _self.adjustment : adjustment // ignore: cast_nullable_to_non_nullable
as Adjustment,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as LookPreview,thumbnails: null == thumbnails ? _self.thumbnails : thumbnails // ignore: cast_nullable_to_non_nullable
as Map<PageLook, Uint8List>,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as Set<PageLook>,everyPage: null == everyPage ? _self.everyPage : everyPage // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DocumentFailure?,
  ));
}
/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanPageCopyWith<$Res> get page {
  
  return $ScanPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookPreviewCopyWith<$Res> get shown {
  
  return $LookPreviewCopyWith<$Res>(_self.shown, (value) {
    return _then(_self.copyWith(shown: value));
  });
}
}


/// Adds pattern-matching-related methods to [LookEditorState].
extension LookEditorStatePatterns on LookEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookEditorState value)  $default,){
final _that = this;
switch (_that) {
case _LookEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _LookEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScanPage page,  List<ScanPage> pages,  PageLook look,  Adjustment adjustment,  LookPreview shown,  Map<PageLook, Uint8List> thumbnails,  Set<PageLook> missing,  bool everyPage,  DocumentFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookEditorState() when $default != null:
return $default(_that.page,_that.pages,_that.look,_that.adjustment,_that.shown,_that.thumbnails,_that.missing,_that.everyPage,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScanPage page,  List<ScanPage> pages,  PageLook look,  Adjustment adjustment,  LookPreview shown,  Map<PageLook, Uint8List> thumbnails,  Set<PageLook> missing,  bool everyPage,  DocumentFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _LookEditorState():
return $default(_that.page,_that.pages,_that.look,_that.adjustment,_that.shown,_that.thumbnails,_that.missing,_that.everyPage,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScanPage page,  List<ScanPage> pages,  PageLook look,  Adjustment adjustment,  LookPreview shown,  Map<PageLook, Uint8List> thumbnails,  Set<PageLook> missing,  bool everyPage,  DocumentFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _LookEditorState() when $default != null:
return $default(_that.page,_that.pages,_that.look,_that.adjustment,_that.shown,_that.thumbnails,_that.missing,_that.everyPage,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _LookEditorState extends LookEditorState {
  const _LookEditorState({required this.page, required  List<ScanPage> pages, required this.look, required this.adjustment, required this.shown,  Map<PageLook, Uint8List> thumbnails = const <PageLook, Uint8List>{},  Set<PageLook> missing = const <PageLook>{}, this.everyPage = false, this.failure}): _pages = pages,_thumbnails = thumbnails,_missing = missing,super._();
  

@override final  ScanPage page;
 final  List<ScanPage> _pages;
@override List<ScanPage> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

@override final  PageLook look;
@override final  Adjustment adjustment;
@override final  LookPreview shown;
 final  Map<PageLook, Uint8List> _thumbnails;
@override@JsonKey() Map<PageLook, Uint8List> get thumbnails {
  if (_thumbnails is EqualUnmodifiableMapView) return _thumbnails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_thumbnails);
}

 final  Set<PageLook> _missing;
@override@JsonKey() Set<PageLook> get missing {
  if (_missing is EqualUnmodifiableSetView) return _missing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_missing);
}

@override@JsonKey() final  bool everyPage;
@override final  DocumentFailure? failure;

/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookEditorStateCopyWith<_LookEditorState> get copyWith => __$LookEditorStateCopyWithImpl<_LookEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookEditorState&&(identical(other.page, page) || other.page == page)&&const DeepCollectionEquality().equals(other.pages, _pages)&&(identical(other.look, look) || other.look == look)&&(identical(other.adjustment, adjustment) || other.adjustment == adjustment)&&(identical(other.shown, shown) || other.shown == shown)&&const DeepCollectionEquality().equals(other.thumbnails, _thumbnails)&&const DeepCollectionEquality().equals(other.missing, _missing)&&(identical(other.everyPage, everyPage) || other.everyPage == everyPage)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,const DeepCollectionEquality().hash(_pages),look,adjustment,shown,const DeepCollectionEquality().hash(_thumbnails),const DeepCollectionEquality().hash(_missing),everyPage,failure);
}

@override
String toString() {
    return 'LookEditorState(page: $page, pages: $pages, look: $look, adjustment: $adjustment, shown: $shown, thumbnails: $thumbnails, missing: $missing, everyPage: $everyPage, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$LookEditorStateCopyWith<$Res> implements $LookEditorStateCopyWith<$Res> {
  factory _$LookEditorStateCopyWith(_LookEditorState value, $Res Function(_LookEditorState) _then) = __$LookEditorStateCopyWithImpl;
@override @useResult
$Res call({
 ScanPage page, List<ScanPage> pages, PageLook look, Adjustment adjustment, LookPreview shown, Map<PageLook, Uint8List> thumbnails, Set<PageLook> missing, bool everyPage, DocumentFailure? failure
});


@override $ScanPageCopyWith<$Res> get page;@override $LookPreviewCopyWith<$Res> get shown;

}
/// @nodoc
class __$LookEditorStateCopyWithImpl<$Res>
    implements _$LookEditorStateCopyWith<$Res> {
  __$LookEditorStateCopyWithImpl(this._self, this._then);

  final _LookEditorState _self;
  final $Res Function(_LookEditorState) _then;

/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? pages = null,Object? look = null,Object? adjustment = null,Object? shown = null,Object? thumbnails = null,Object? missing = null,Object? everyPage = null,Object? failure = freezed,}) {
  return _then(_LookEditorState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as ScanPage,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<ScanPage>,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,adjustment: null == adjustment ? _self.adjustment : adjustment // ignore: cast_nullable_to_non_nullable
as Adjustment,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as LookPreview,thumbnails: null == thumbnails ? _self._thumbnails : thumbnails // ignore: cast_nullable_to_non_nullable
as Map<PageLook, Uint8List>,missing: null == missing ? _self._missing : missing // ignore: cast_nullable_to_non_nullable
as Set<PageLook>,everyPage: null == everyPage ? _self.everyPage : everyPage // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DocumentFailure?,
  ));
}

/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanPageCopyWith<$Res> get page {
  
  return $ScanPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of LookEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookPreviewCopyWith<$Res> get shown {
  
  return $LookPreviewCopyWith<$Res>(_self.shown, (value) {
    return _then(_self.copyWith(shown: value));
  });
}
}

// dart format on
