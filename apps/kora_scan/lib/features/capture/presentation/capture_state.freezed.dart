// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'capture_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TrayItem {

 CapturedPage get page;
/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrayItemCopyWith<TrayItem> get copyWith => _$TrayItemCopyWithImpl<TrayItem>(this as TrayItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrayItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrayItem&&(identical(other.page, _this.page) || other.page == _this.page));
}


@override
int get hashCode {
  final _this = this as TrayItem;
  return Object.hash(runtimeType,_this.page);
}

@override
String toString() {
  final _this = this as TrayItem;
  return 'TrayItem(page: ${_this.page})';
}


}

/// @nodoc
abstract mixin class $TrayItemCopyWith<$Res>  {
  factory $TrayItemCopyWith(TrayItem value, $Res Function(TrayItem) _then) = _$TrayItemCopyWithImpl;
@useResult
$Res call({
 CapturedPage page
});


$CapturedPageCopyWith<$Res> get page;

}
/// @nodoc
class _$TrayItemCopyWithImpl<$Res>
    implements $TrayItemCopyWith<$Res> {
  _$TrayItemCopyWithImpl(this._self, this._then);

  final TrayItem _self;
  final $Res Function(TrayItem) _then;

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,}) {
  return _then(_self.copyWith(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as CapturedPage,
  ));
}
/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res> get page {
  
  return $CapturedPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}
}


/// Adds pattern-matching-related methods to [TrayItem].
extension TrayItemPatterns on TrayItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PendingItem value)?  pending,TResult Function( MadeItem value)?  made,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PendingItem() when pending != null:
return pending(_that);case MadeItem() when made != null:
return made(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PendingItem value)  pending,required TResult Function( MadeItem value)  made,}){
final _that = this;
switch (_that) {
case PendingItem():
return pending(_that);case MadeItem():
return made(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PendingItem value)?  pending,TResult? Function( MadeItem value)?  made,}){
final _that = this;
switch (_that) {
case PendingItem() when pending != null:
return pending(_that);case MadeItem() when made != null:
return made(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( CapturedPage page,  bool facing)?  pending,TResult Function( CapturedPage page,  String documentId)?  made,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PendingItem() when pending != null:
return pending(_that.page,_that.facing);case MadeItem() when made != null:
return made(_that.page,_that.documentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( CapturedPage page,  bool facing)  pending,required TResult Function( CapturedPage page,  String documentId)  made,}) {final _that = this;
switch (_that) {
case PendingItem():
return pending(_that.page,_that.facing);case MadeItem():
return made(_that.page,_that.documentId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( CapturedPage page,  bool facing)?  pending,TResult? Function( CapturedPage page,  String documentId)?  made,}) {final _that = this;
switch (_that) {
case PendingItem() when pending != null:
return pending(_that.page,_that.facing);case MadeItem() when made != null:
return made(_that.page,_that.documentId);case _:
  return null;

}
}

}

/// @nodoc


class PendingItem extends TrayItem {
  const PendingItem(this.page, {this.facing = false}): super._();
  

@override final  CapturedPage page;
@JsonKey() final  bool facing;

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingItemCopyWith<PendingItem> get copyWith => _$PendingItemCopyWithImpl<PendingItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingItem&&(identical(other.page, page) || other.page == page)&&(identical(other.facing, facing) || other.facing == facing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,facing);
}

@override
String toString() {
    return 'TrayItem.pending(page: $page, facing: $facing)';
}


}

/// @nodoc
abstract mixin class $PendingItemCopyWith<$Res> implements $TrayItemCopyWith<$Res> {
  factory $PendingItemCopyWith(PendingItem value, $Res Function(PendingItem) _then) = _$PendingItemCopyWithImpl;
@override @useResult
$Res call({
 CapturedPage page, bool facing
});


@override $CapturedPageCopyWith<$Res> get page;

}
/// @nodoc
class _$PendingItemCopyWithImpl<$Res>
    implements $PendingItemCopyWith<$Res> {
  _$PendingItemCopyWithImpl(this._self, this._then);

  final PendingItem _self;
  final $Res Function(PendingItem) _then;

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? facing = null,}) {
  return _then(PendingItem(
null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as CapturedPage,facing: null == facing ? _self.facing : facing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res> get page {
  
  return $CapturedPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}
}

/// @nodoc


class MadeItem extends TrayItem {
  const MadeItem(this.page, this.documentId): super._();
  

@override final  CapturedPage page;
 final  String documentId;

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MadeItemCopyWith<MadeItem> get copyWith => _$MadeItemCopyWithImpl<MadeItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MadeItem&&(identical(other.page, page) || other.page == page)&&(identical(other.documentId, documentId) || other.documentId == documentId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,documentId);
}

@override
String toString() {
    return 'TrayItem.made(page: $page, documentId: $documentId)';
}


}

/// @nodoc
abstract mixin class $MadeItemCopyWith<$Res> implements $TrayItemCopyWith<$Res> {
  factory $MadeItemCopyWith(MadeItem value, $Res Function(MadeItem) _then) = _$MadeItemCopyWithImpl;
@override @useResult
$Res call({
 CapturedPage page, String documentId
});


@override $CapturedPageCopyWith<$Res> get page;

}
/// @nodoc
class _$MadeItemCopyWithImpl<$Res>
    implements $MadeItemCopyWith<$Res> {
  _$MadeItemCopyWithImpl(this._self, this._then);

  final MadeItem _self;
  final $Res Function(MadeItem) _then;

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? documentId = null,}) {
  return _then(MadeItem(
null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as CapturedPage,null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of TrayItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res> get page {
  
  return $CapturedPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}
}

/// @nodoc
mixin _$CaptureState {

 CapturePhase get phase; List<TrayItem> get items; CapturedPage? get cardFront; int? get retaking; bool get storing; CaptureFailure? get failure; String? get folderId; String? get documentId; String? get opened; List<String>? get openedAll; int? get leftWithDocuments; TorchStatus get torch; bool get lit; ZoomRange get zoomRange; double get zoom; Offset? get focus; bool get focusHeld; CaptureNote? get note; ({int index, TrayItem item,})? get removed; int get covered; List<PageCode> get codes; bool get autoPaused; int get shutters; ({String? documentId, CapturedPage page, int serial,})? get shot;
/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureStateCopyWith<CaptureState> get copyWith => _$CaptureStateCopyWithImpl<CaptureState>(this as CaptureState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CaptureState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.cardFront, _this.cardFront) || other.cardFront == _this.cardFront)&&(identical(other.retaking, _this.retaking) || other.retaking == _this.retaking)&&(identical(other.storing, _this.storing) || other.storing == _this.storing)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.documentId, _this.documentId) || other.documentId == _this.documentId)&&(identical(other.opened, _this.opened) || other.opened == _this.opened)&&const DeepCollectionEquality().equals(other.openedAll, _this.openedAll)&&(identical(other.leftWithDocuments, _this.leftWithDocuments) || other.leftWithDocuments == _this.leftWithDocuments)&&(identical(other.torch, _this.torch) || other.torch == _this.torch)&&(identical(other.lit, _this.lit) || other.lit == _this.lit)&&(identical(other.zoomRange, _this.zoomRange) || other.zoomRange == _this.zoomRange)&&(identical(other.zoom, _this.zoom) || other.zoom == _this.zoom)&&(identical(other.focus, _this.focus) || other.focus == _this.focus)&&(identical(other.focusHeld, _this.focusHeld) || other.focusHeld == _this.focusHeld)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.removed, _this.removed) || other.removed == _this.removed)&&(identical(other.covered, _this.covered) || other.covered == _this.covered)&&const DeepCollectionEquality().equals(other.codes, _this.codes)&&(identical(other.autoPaused, _this.autoPaused) || other.autoPaused == _this.autoPaused)&&(identical(other.shutters, _this.shutters) || other.shutters == _this.shutters)&&(identical(other.shot, _this.shot) || other.shot == _this.shot));
}


@override
int get hashCode {
  final _this = this as CaptureState;
  return Object.hashAll([runtimeType,_this.phase,const DeepCollectionEquality().hash(_this.items),_this.cardFront,_this.retaking,_this.storing,_this.failure,_this.folderId,_this.documentId,_this.opened,const DeepCollectionEquality().hash(_this.openedAll),_this.leftWithDocuments,_this.torch,_this.lit,_this.zoomRange,_this.zoom,_this.focus,_this.focusHeld,_this.note,_this.removed,_this.covered,const DeepCollectionEquality().hash(_this.codes),_this.autoPaused,_this.shutters,_this.shot]);
}

@override
String toString() {
  final _this = this as CaptureState;
  return 'CaptureState(phase: ${_this.phase}, items: ${_this.items}, cardFront: ${_this.cardFront}, retaking: ${_this.retaking}, storing: ${_this.storing}, failure: ${_this.failure}, folderId: ${_this.folderId}, documentId: ${_this.documentId}, opened: ${_this.opened}, openedAll: ${_this.openedAll}, leftWithDocuments: ${_this.leftWithDocuments}, torch: ${_this.torch}, lit: ${_this.lit}, zoomRange: ${_this.zoomRange}, zoom: ${_this.zoom}, focus: ${_this.focus}, focusHeld: ${_this.focusHeld}, note: ${_this.note}, removed: ${_this.removed}, covered: ${_this.covered}, codes: ${_this.codes}, autoPaused: ${_this.autoPaused}, shutters: ${_this.shutters}, shot: ${_this.shot})';
}


}

/// @nodoc
abstract mixin class $CaptureStateCopyWith<$Res>  {
  factory $CaptureStateCopyWith(CaptureState value, $Res Function(CaptureState) _then) = _$CaptureStateCopyWithImpl;
@useResult
$Res call({
 CapturePhase phase, List<TrayItem> items, CapturedPage? cardFront, int? retaking, bool storing, CaptureFailure? failure, String? folderId, String? documentId, String? opened, List<String>? openedAll, int? leftWithDocuments, TorchStatus torch, bool lit, ZoomRange zoomRange, double zoom, Offset? focus, bool focusHeld, CaptureNote? note, ({int index, TrayItem item,})? removed, int covered, List<PageCode> codes, bool autoPaused, int shutters, ({String? documentId, CapturedPage page, int serial,})? shot
});


$CapturedPageCopyWith<$Res>? get cardFront;

}
/// @nodoc
class _$CaptureStateCopyWithImpl<$Res>
    implements $CaptureStateCopyWith<$Res> {
  _$CaptureStateCopyWithImpl(this._self, this._then);

  final CaptureState _self;
  final $Res Function(CaptureState) _then;

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? items = null,Object? cardFront = freezed,Object? retaking = freezed,Object? storing = null,Object? failure = freezed,Object? folderId = freezed,Object? documentId = freezed,Object? opened = freezed,Object? openedAll = freezed,Object? leftWithDocuments = freezed,Object? torch = null,Object? lit = null,Object? zoomRange = null,Object? zoom = null,Object? focus = freezed,Object? focusHeld = null,Object? note = freezed,Object? removed = freezed,Object? covered = null,Object? codes = null,Object? autoPaused = null,Object? shutters = null,Object? shot = freezed,}) {
  return _then(CaptureState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CapturePhase,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<TrayItem>,cardFront: freezed == cardFront ? _self.cardFront : cardFront // ignore: cast_nullable_to_non_nullable
as CapturedPage?,retaking: freezed == retaking ? _self.retaking : retaking // ignore: cast_nullable_to_non_nullable
as int?,storing: null == storing ? _self.storing : storing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CaptureFailure?,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String?,opened: freezed == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as String?,openedAll: freezed == openedAll ? _self.openedAll : openedAll // ignore: cast_nullable_to_non_nullable
as List<String>?,leftWithDocuments: freezed == leftWithDocuments ? _self.leftWithDocuments : leftWithDocuments // ignore: cast_nullable_to_non_nullable
as int?,torch: null == torch ? _self.torch : torch // ignore: cast_nullable_to_non_nullable
as TorchStatus,lit: null == lit ? _self.lit : lit // ignore: cast_nullable_to_non_nullable
as bool,zoomRange: null == zoomRange ? _self.zoomRange : zoomRange // ignore: cast_nullable_to_non_nullable
as ZoomRange,zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as double,focus: freezed == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as Offset?,focusHeld: null == focusHeld ? _self.focusHeld : focusHeld // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as CaptureNote?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as ({int index, TrayItem item,})?,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as int,codes: null == codes ? _self.codes : codes // ignore: cast_nullable_to_non_nullable
as List<PageCode>,autoPaused: null == autoPaused ? _self.autoPaused : autoPaused // ignore: cast_nullable_to_non_nullable
as bool,shutters: null == shutters ? _self.shutters : shutters // ignore: cast_nullable_to_non_nullable
as int,shot: freezed == shot ? _self.shot : shot // ignore: cast_nullable_to_non_nullable
as ({String? documentId, CapturedPage page, int serial,})?,
  ));
}
/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res>? get cardFront {
    if (_self.cardFront == null) {
    return null;
  }

  return $CapturedPageCopyWith<$Res>(_self.cardFront!, (value) {
    return _then(_self.copyWith(cardFront: value));
  });
}
}


/// Adds pattern-matching-related methods to [CaptureState].
extension CaptureStatePatterns on CaptureState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaptureState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaptureState value)  $default,){
final _that = this;
switch (_that) {
case _CaptureState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaptureState value)?  $default,){
final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CapturePhase phase,  List<TrayItem> items,  CapturedPage? cardFront,  int? retaking,  bool storing,  CaptureFailure? failure,  String? folderId,  String? documentId,  String? opened,  List<String>? openedAll,  int? leftWithDocuments,  TorchStatus torch,  bool lit,  ZoomRange zoomRange,  double zoom,  Offset? focus,  bool focusHeld,  CaptureNote? note,  ({int index, TrayItem item,})? removed,  int covered,  List<PageCode> codes,  bool autoPaused,  int shutters,  ({String? documentId, CapturedPage page, int serial,})? shot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
return $default(_that.phase,_that.items,_that.cardFront,_that.retaking,_that.storing,_that.failure,_that.folderId,_that.documentId,_that.opened,_that.openedAll,_that.leftWithDocuments,_that.torch,_that.lit,_that.zoomRange,_that.zoom,_that.focus,_that.focusHeld,_that.note,_that.removed,_that.covered,_that.codes,_that.autoPaused,_that.shutters,_that.shot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CapturePhase phase,  List<TrayItem> items,  CapturedPage? cardFront,  int? retaking,  bool storing,  CaptureFailure? failure,  String? folderId,  String? documentId,  String? opened,  List<String>? openedAll,  int? leftWithDocuments,  TorchStatus torch,  bool lit,  ZoomRange zoomRange,  double zoom,  Offset? focus,  bool focusHeld,  CaptureNote? note,  ({int index, TrayItem item,})? removed,  int covered,  List<PageCode> codes,  bool autoPaused,  int shutters,  ({String? documentId, CapturedPage page, int serial,})? shot)  $default,) {final _that = this;
switch (_that) {
case _CaptureState():
return $default(_that.phase,_that.items,_that.cardFront,_that.retaking,_that.storing,_that.failure,_that.folderId,_that.documentId,_that.opened,_that.openedAll,_that.leftWithDocuments,_that.torch,_that.lit,_that.zoomRange,_that.zoom,_that.focus,_that.focusHeld,_that.note,_that.removed,_that.covered,_that.codes,_that.autoPaused,_that.shutters,_that.shot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CapturePhase phase,  List<TrayItem> items,  CapturedPage? cardFront,  int? retaking,  bool storing,  CaptureFailure? failure,  String? folderId,  String? documentId,  String? opened,  List<String>? openedAll,  int? leftWithDocuments,  TorchStatus torch,  bool lit,  ZoomRange zoomRange,  double zoom,  Offset? focus,  bool focusHeld,  CaptureNote? note,  ({int index, TrayItem item,})? removed,  int covered,  List<PageCode> codes,  bool autoPaused,  int shutters,  ({String? documentId, CapturedPage page, int serial,})? shot)?  $default,) {final _that = this;
switch (_that) {
case _CaptureState() when $default != null:
return $default(_that.phase,_that.items,_that.cardFront,_that.retaking,_that.storing,_that.failure,_that.folderId,_that.documentId,_that.opened,_that.openedAll,_that.leftWithDocuments,_that.torch,_that.lit,_that.zoomRange,_that.zoom,_that.focus,_that.focusHeld,_that.note,_that.removed,_that.covered,_that.codes,_that.autoPaused,_that.shutters,_that.shot);case _:
  return null;

}
}

}

/// @nodoc


class _CaptureState extends CaptureState {
  const _CaptureState({this.phase = CapturePhase.starting,  List<TrayItem> items = const [], this.cardFront, this.retaking, this.storing = false, this.failure, this.folderId, this.documentId, this.opened,  List<String>? openedAll, this.leftWithDocuments, this.torch = TorchStatus.unknown, this.lit = false, this.zoomRange = ZoomRange.fixed, this.zoom = 1, this.focus, this.focusHeld = false, this.note, this.removed, this.covered = 0,  List<PageCode> codes = const [], this.autoPaused = false, this.shutters = 0, this.shot}): _items = items,_openedAll = openedAll,_codes = codes,super._();
  

@override@JsonKey() final  CapturePhase phase;
 final  List<TrayItem> _items;
@override@JsonKey() List<TrayItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  CapturedPage? cardFront;
@override final  int? retaking;
@override@JsonKey() final  bool storing;
@override final  CaptureFailure? failure;
@override final  String? folderId;
@override final  String? documentId;
@override final  String? opened;
 final  List<String>? _openedAll;
@override List<String>? get openedAll {
  final value = _openedAll;
  if (value == null) return null;
  if (_openedAll is EqualUnmodifiableListView) return _openedAll;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? leftWithDocuments;
@override@JsonKey() final  TorchStatus torch;
@override@JsonKey() final  bool lit;
@override@JsonKey() final  ZoomRange zoomRange;
@override@JsonKey() final  double zoom;
@override final  Offset? focus;
@override@JsonKey() final  bool focusHeld;
@override final  CaptureNote? note;
@override final  ({int index, TrayItem item,})? removed;
@override@JsonKey() final  int covered;
 final  List<PageCode> _codes;
@override@JsonKey() List<PageCode> get codes {
  if (_codes is EqualUnmodifiableListView) return _codes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_codes);
}

@override@JsonKey() final  bool autoPaused;
@override@JsonKey() final  int shutters;
@override final  ({String? documentId, CapturedPage page, int serial,})? shot;

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaptureStateCopyWith<_CaptureState> get copyWith => __$CaptureStateCopyWithImpl<_CaptureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaptureState&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.cardFront, cardFront) || other.cardFront == cardFront)&&(identical(other.retaking, retaking) || other.retaking == retaking)&&(identical(other.storing, storing) || other.storing == storing)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.documentId, documentId) || other.documentId == documentId)&&(identical(other.opened, opened) || other.opened == opened)&&const DeepCollectionEquality().equals(other.openedAll, _openedAll)&&(identical(other.leftWithDocuments, leftWithDocuments) || other.leftWithDocuments == leftWithDocuments)&&(identical(other.torch, torch) || other.torch == torch)&&(identical(other.lit, lit) || other.lit == lit)&&(identical(other.zoomRange, zoomRange) || other.zoomRange == zoomRange)&&(identical(other.zoom, zoom) || other.zoom == zoom)&&(identical(other.focus, focus) || other.focus == focus)&&(identical(other.focusHeld, focusHeld) || other.focusHeld == focusHeld)&&(identical(other.note, note) || other.note == note)&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.covered, covered) || other.covered == covered)&&const DeepCollectionEquality().equals(other.codes, _codes)&&(identical(other.autoPaused, autoPaused) || other.autoPaused == autoPaused)&&(identical(other.shutters, shutters) || other.shutters == shutters)&&(identical(other.shot, shot) || other.shot == shot));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,phase,const DeepCollectionEquality().hash(_items),cardFront,retaking,storing,failure,folderId,documentId,opened,const DeepCollectionEquality().hash(_openedAll),leftWithDocuments,torch,lit,zoomRange,zoom,focus,focusHeld,note,removed,covered,const DeepCollectionEquality().hash(_codes),autoPaused,shutters,shot]);
}

@override
String toString() {
    return 'CaptureState(phase: $phase, items: $items, cardFront: $cardFront, retaking: $retaking, storing: $storing, failure: $failure, folderId: $folderId, documentId: $documentId, opened: $opened, openedAll: $openedAll, leftWithDocuments: $leftWithDocuments, torch: $torch, lit: $lit, zoomRange: $zoomRange, zoom: $zoom, focus: $focus, focusHeld: $focusHeld, note: $note, removed: $removed, covered: $covered, codes: $codes, autoPaused: $autoPaused, shutters: $shutters, shot: $shot)';
}


}

/// @nodoc
abstract mixin class _$CaptureStateCopyWith<$Res> implements $CaptureStateCopyWith<$Res> {
  factory _$CaptureStateCopyWith(_CaptureState value, $Res Function(_CaptureState) _then) = __$CaptureStateCopyWithImpl;
@override @useResult
$Res call({
 CapturePhase phase, List<TrayItem> items, CapturedPage? cardFront, int? retaking, bool storing, CaptureFailure? failure, String? folderId, String? documentId, String? opened, List<String>? openedAll, int? leftWithDocuments, TorchStatus torch, bool lit, ZoomRange zoomRange, double zoom, Offset? focus, bool focusHeld, CaptureNote? note, ({int index, TrayItem item,})? removed, int covered, List<PageCode> codes, bool autoPaused, int shutters, ({String? documentId, CapturedPage page, int serial,})? shot
});


@override $CapturedPageCopyWith<$Res>? get cardFront;

}
/// @nodoc
class __$CaptureStateCopyWithImpl<$Res>
    implements _$CaptureStateCopyWith<$Res> {
  __$CaptureStateCopyWithImpl(this._self, this._then);

  final _CaptureState _self;
  final $Res Function(_CaptureState) _then;

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? items = null,Object? cardFront = freezed,Object? retaking = freezed,Object? storing = null,Object? failure = freezed,Object? folderId = freezed,Object? documentId = freezed,Object? opened = freezed,Object? openedAll = freezed,Object? leftWithDocuments = freezed,Object? torch = null,Object? lit = null,Object? zoomRange = null,Object? zoom = null,Object? focus = freezed,Object? focusHeld = null,Object? note = freezed,Object? removed = freezed,Object? covered = null,Object? codes = null,Object? autoPaused = null,Object? shutters = null,Object? shot = freezed,}) {
  return _then(_CaptureState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CapturePhase,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<TrayItem>,cardFront: freezed == cardFront ? _self.cardFront : cardFront // ignore: cast_nullable_to_non_nullable
as CapturedPage?,retaking: freezed == retaking ? _self.retaking : retaking // ignore: cast_nullable_to_non_nullable
as int?,storing: null == storing ? _self.storing : storing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CaptureFailure?,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String?,opened: freezed == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as String?,openedAll: freezed == openedAll ? _self._openedAll : openedAll // ignore: cast_nullable_to_non_nullable
as List<String>?,leftWithDocuments: freezed == leftWithDocuments ? _self.leftWithDocuments : leftWithDocuments // ignore: cast_nullable_to_non_nullable
as int?,torch: null == torch ? _self.torch : torch // ignore: cast_nullable_to_non_nullable
as TorchStatus,lit: null == lit ? _self.lit : lit // ignore: cast_nullable_to_non_nullable
as bool,zoomRange: null == zoomRange ? _self.zoomRange : zoomRange // ignore: cast_nullable_to_non_nullable
as ZoomRange,zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as double,focus: freezed == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as Offset?,focusHeld: null == focusHeld ? _self.focusHeld : focusHeld // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as CaptureNote?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as ({int index, TrayItem item,})?,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as int,codes: null == codes ? _self._codes : codes // ignore: cast_nullable_to_non_nullable
as List<PageCode>,autoPaused: null == autoPaused ? _self.autoPaused : autoPaused // ignore: cast_nullable_to_non_nullable
as bool,shutters: null == shutters ? _self.shutters : shutters // ignore: cast_nullable_to_non_nullable
as int,shot: freezed == shot ? _self.shot : shot // ignore: cast_nullable_to_non_nullable
as ({String? documentId, CapturedPage page, int serial,})?,
  ));
}

/// Create a copy of CaptureState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res>? get cardFront {
    if (_self.cardFront == null) {
    return null;
  }

  return $CapturedPageCopyWith<$Res>(_self.cardFront!, (value) {
    return _then(_self.copyWith(cardFront: value));
  });
}
}

// dart format on
