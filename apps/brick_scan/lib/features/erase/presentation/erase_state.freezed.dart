// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'erase_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EraseState {

 bool get ready; SignPage? get page; SignPage? get erased; List<EraseStroke> get strokes; EraseTool get tool; int get brushIndex; int? get box; bool get canUndo; bool get working; bool get showBefore; bool get saved; EraseFailure? get failure;
/// Create a copy of EraseState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EraseStateCopyWith<EraseState> get copyWith => _$EraseStateCopyWithImpl<EraseState>(this as EraseState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EraseState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EraseState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.erased, _this.erased) || other.erased == _this.erased)&&const DeepCollectionEquality().equals(other.strokes, _this.strokes)&&(identical(other.tool, _this.tool) || other.tool == _this.tool)&&(identical(other.brushIndex, _this.brushIndex) || other.brushIndex == _this.brushIndex)&&(identical(other.box, _this.box) || other.box == _this.box)&&(identical(other.canUndo, _this.canUndo) || other.canUndo == _this.canUndo)&&(identical(other.working, _this.working) || other.working == _this.working)&&(identical(other.showBefore, _this.showBefore) || other.showBefore == _this.showBefore)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as EraseState;
  return Object.hash(runtimeType,_this.ready,_this.page,_this.erased,const DeepCollectionEquality().hash(_this.strokes),_this.tool,_this.brushIndex,_this.box,_this.canUndo,_this.working,_this.showBefore,_this.saved,_this.failure);
}

@override
String toString() {
  final _this = this as EraseState;
  return 'EraseState(ready: ${_this.ready}, page: ${_this.page}, erased: ${_this.erased}, strokes: ${_this.strokes}, tool: ${_this.tool}, brushIndex: ${_this.brushIndex}, box: ${_this.box}, canUndo: ${_this.canUndo}, working: ${_this.working}, showBefore: ${_this.showBefore}, saved: ${_this.saved}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $EraseStateCopyWith<$Res>  {
  factory $EraseStateCopyWith(EraseState value, $Res Function(EraseState) _then) = _$EraseStateCopyWithImpl;
@useResult
$Res call({
 bool ready, SignPage? page, SignPage? erased, List<EraseStroke> strokes, EraseTool tool, int brushIndex, int? box, bool canUndo, bool working, bool showBefore, bool saved, EraseFailure? failure
});




}
/// @nodoc
class _$EraseStateCopyWithImpl<$Res>
    implements $EraseStateCopyWith<$Res> {
  _$EraseStateCopyWithImpl(this._self, this._then);

  final EraseState _self;
  final $Res Function(EraseState) _then;

/// Create a copy of EraseState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? page = freezed,Object? erased = freezed,Object? strokes = null,Object? tool = null,Object? brushIndex = null,Object? box = freezed,Object? canUndo = null,Object? working = null,Object? showBefore = null,Object? saved = null,Object? failure = freezed,}) {
  return _then(EraseState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as SignPage?,erased: freezed == erased ? _self.erased : erased // ignore: cast_nullable_to_non_nullable
as SignPage?,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<EraseStroke>,tool: null == tool ? _self.tool : tool // ignore: cast_nullable_to_non_nullable
as EraseTool,brushIndex: null == brushIndex ? _self.brushIndex : brushIndex // ignore: cast_nullable_to_non_nullable
as int,box: freezed == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as int?,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,showBefore: null == showBefore ? _self.showBefore : showBefore // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as EraseFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [EraseState].
extension EraseStatePatterns on EraseState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EraseState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EraseState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EraseState value)  $default,){
final _that = this;
switch (_that) {
case _EraseState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EraseState value)?  $default,){
final _that = this;
switch (_that) {
case _EraseState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  SignPage? page,  SignPage? erased,  List<EraseStroke> strokes,  EraseTool tool,  int brushIndex,  int? box,  bool canUndo,  bool working,  bool showBefore,  bool saved,  EraseFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EraseState() when $default != null:
return $default(_that.ready,_that.page,_that.erased,_that.strokes,_that.tool,_that.brushIndex,_that.box,_that.canUndo,_that.working,_that.showBefore,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  SignPage? page,  SignPage? erased,  List<EraseStroke> strokes,  EraseTool tool,  int brushIndex,  int? box,  bool canUndo,  bool working,  bool showBefore,  bool saved,  EraseFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _EraseState():
return $default(_that.ready,_that.page,_that.erased,_that.strokes,_that.tool,_that.brushIndex,_that.box,_that.canUndo,_that.working,_that.showBefore,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  SignPage? page,  SignPage? erased,  List<EraseStroke> strokes,  EraseTool tool,  int brushIndex,  int? box,  bool canUndo,  bool working,  bool showBefore,  bool saved,  EraseFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _EraseState() when $default != null:
return $default(_that.ready,_that.page,_that.erased,_that.strokes,_that.tool,_that.brushIndex,_that.box,_that.canUndo,_that.working,_that.showBefore,_that.saved,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _EraseState extends EraseState {
  const _EraseState({this.ready = false, this.page, this.erased,  List<EraseStroke> strokes = const <EraseStroke>[], this.tool = EraseTool.paint, this.brushIndex = 1, this.box, this.canUndo = false, this.working = false, this.showBefore = false, this.saved = false, this.failure}): _strokes = strokes,super._();
  

@override@JsonKey() final  bool ready;
@override final  SignPage? page;
@override final  SignPage? erased;
 final  List<EraseStroke> _strokes;
@override@JsonKey() List<EraseStroke> get strokes {
  if (_strokes is EqualUnmodifiableListView) return _strokes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strokes);
}

@override@JsonKey() final  EraseTool tool;
@override@JsonKey() final  int brushIndex;
@override final  int? box;
@override@JsonKey() final  bool canUndo;
@override@JsonKey() final  bool working;
@override@JsonKey() final  bool showBefore;
@override@JsonKey() final  bool saved;
@override final  EraseFailure? failure;

/// Create a copy of EraseState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EraseStateCopyWith<_EraseState> get copyWith => __$EraseStateCopyWithImpl<_EraseState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EraseState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.page, page) || other.page == page)&&(identical(other.erased, erased) || other.erased == erased)&&const DeepCollectionEquality().equals(other.strokes, _strokes)&&(identical(other.tool, tool) || other.tool == tool)&&(identical(other.brushIndex, brushIndex) || other.brushIndex == brushIndex)&&(identical(other.box, box) || other.box == box)&&(identical(other.canUndo, canUndo) || other.canUndo == canUndo)&&(identical(other.working, working) || other.working == working)&&(identical(other.showBefore, showBefore) || other.showBefore == showBefore)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,page,erased,const DeepCollectionEquality().hash(_strokes),tool,brushIndex,box,canUndo,working,showBefore,saved,failure);
}

@override
String toString() {
    return 'EraseState(ready: $ready, page: $page, erased: $erased, strokes: $strokes, tool: $tool, brushIndex: $brushIndex, box: $box, canUndo: $canUndo, working: $working, showBefore: $showBefore, saved: $saved, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$EraseStateCopyWith<$Res> implements $EraseStateCopyWith<$Res> {
  factory _$EraseStateCopyWith(_EraseState value, $Res Function(_EraseState) _then) = __$EraseStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, SignPage? page, SignPage? erased, List<EraseStroke> strokes, EraseTool tool, int brushIndex, int? box, bool canUndo, bool working, bool showBefore, bool saved, EraseFailure? failure
});




}
/// @nodoc
class __$EraseStateCopyWithImpl<$Res>
    implements _$EraseStateCopyWith<$Res> {
  __$EraseStateCopyWithImpl(this._self, this._then);

  final _EraseState _self;
  final $Res Function(_EraseState) _then;

/// Create a copy of EraseState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? page = freezed,Object? erased = freezed,Object? strokes = null,Object? tool = null,Object? brushIndex = null,Object? box = freezed,Object? canUndo = null,Object? working = null,Object? showBefore = null,Object? saved = null,Object? failure = freezed,}) {
  return _then(_EraseState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as SignPage?,erased: freezed == erased ? _self.erased : erased // ignore: cast_nullable_to_non_nullable
as SignPage?,strokes: null == strokes ? _self._strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<EraseStroke>,tool: null == tool ? _self.tool : tool // ignore: cast_nullable_to_non_nullable
as EraseTool,brushIndex: null == brushIndex ? _self.brushIndex : brushIndex // ignore: cast_nullable_to_non_nullable
as int,box: freezed == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as int?,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,showBefore: null == showBefore ? _self.showBefore : showBefore // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as EraseFailure?,
  ));
}


}

// dart format on
