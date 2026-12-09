// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'corner_editor_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CornerEditorState {

 ScanPage get page; bool get back; Uint8List get original; PageCorners? get detected; PageCorners get corners; CornerProblem? get problem; PageCorners get initial; int get pageCount; int get quarterTurns; Corner? get selected; List<PageCorners> get undo; List<PageCorners> get redo;
/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CornerEditorStateCopyWith<CornerEditorState> get copyWith => _$CornerEditorStateCopyWithImpl<CornerEditorState>(this as CornerEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CornerEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CornerEditorState&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.back, _this.back) || other.back == _this.back)&&const DeepCollectionEquality().equals(other.original, _this.original)&&(identical(other.detected, _this.detected) || other.detected == _this.detected)&&(identical(other.corners, _this.corners) || other.corners == _this.corners)&&(identical(other.problem, _this.problem) || other.problem == _this.problem)&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.quarterTurns, _this.quarterTurns) || other.quarterTurns == _this.quarterTurns)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&const DeepCollectionEquality().equals(other.undo, _this.undo)&&const DeepCollectionEquality().equals(other.redo, _this.redo));
}


@override
int get hashCode {
  final _this = this as CornerEditorState;
  return Object.hash(runtimeType,_this.page,_this.back,const DeepCollectionEquality().hash(_this.original),_this.detected,_this.corners,_this.problem,_this.initial,_this.pageCount,_this.quarterTurns,_this.selected,const DeepCollectionEquality().hash(_this.undo),const DeepCollectionEquality().hash(_this.redo));
}

@override
String toString() {
  final _this = this as CornerEditorState;
  return 'CornerEditorState(page: ${_this.page}, back: ${_this.back}, original: ${_this.original}, detected: ${_this.detected}, corners: ${_this.corners}, problem: ${_this.problem}, initial: ${_this.initial}, pageCount: ${_this.pageCount}, quarterTurns: ${_this.quarterTurns}, selected: ${_this.selected}, undo: ${_this.undo}, redo: ${_this.redo})';
}


}

/// @nodoc
abstract mixin class $CornerEditorStateCopyWith<$Res>  {
  factory $CornerEditorStateCopyWith(CornerEditorState value, $Res Function(CornerEditorState) _then) = _$CornerEditorStateCopyWithImpl;
@useResult
$Res call({
 ScanPage page, bool back, Uint8List original, PageCorners? detected, PageCorners corners, CornerProblem? problem, PageCorners initial, int pageCount, int quarterTurns, Corner? selected, List<PageCorners> undo, List<PageCorners> redo
});


$ScanPageCopyWith<$Res> get page;$PageCornersCopyWith<$Res>? get detected;$PageCornersCopyWith<$Res> get corners;$PageCornersCopyWith<$Res> get initial;

}
/// @nodoc
class _$CornerEditorStateCopyWithImpl<$Res>
    implements $CornerEditorStateCopyWith<$Res> {
  _$CornerEditorStateCopyWithImpl(this._self, this._then);

  final CornerEditorState _self;
  final $Res Function(CornerEditorState) _then;

/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? back = null,Object? original = null,Object? detected = freezed,Object? corners = null,Object? problem = freezed,Object? initial = null,Object? pageCount = null,Object? quarterTurns = null,Object? selected = freezed,Object? undo = null,Object? redo = null,}) {
  return _then(CornerEditorState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as ScanPage,back: null == back ? _self.back : back // ignore: cast_nullable_to_non_nullable
as bool,original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Uint8List,detected: freezed == detected ? _self.detected : detected // ignore: cast_nullable_to_non_nullable
as PageCorners?,corners: null == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as CornerProblem?,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as PageCorners,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,quarterTurns: null == quarterTurns ? _self.quarterTurns : quarterTurns // ignore: cast_nullable_to_non_nullable
as int,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Corner?,undo: null == undo ? _self.undo : undo // ignore: cast_nullable_to_non_nullable
as List<PageCorners>,redo: null == redo ? _self.redo : redo // ignore: cast_nullable_to_non_nullable
as List<PageCorners>,
  ));
}
/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanPageCopyWith<$Res> get page {
  
  return $ScanPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of CornerEditorState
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
}/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get corners {
  
  return $PageCornersCopyWith<$Res>(_self.corners, (value) {
    return _then(_self.copyWith(corners: value));
  });
}/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get initial {
  
  return $PageCornersCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}
}


/// Adds pattern-matching-related methods to [CornerEditorState].
extension CornerEditorStatePatterns on CornerEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CornerEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CornerEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CornerEditorState value)  $default,){
final _that = this;
switch (_that) {
case _CornerEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CornerEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _CornerEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScanPage page,  bool back,  Uint8List original,  PageCorners? detected,  PageCorners corners,  CornerProblem? problem,  PageCorners initial,  int pageCount,  int quarterTurns,  Corner? selected,  List<PageCorners> undo,  List<PageCorners> redo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CornerEditorState() when $default != null:
return $default(_that.page,_that.back,_that.original,_that.detected,_that.corners,_that.problem,_that.initial,_that.pageCount,_that.quarterTurns,_that.selected,_that.undo,_that.redo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScanPage page,  bool back,  Uint8List original,  PageCorners? detected,  PageCorners corners,  CornerProblem? problem,  PageCorners initial,  int pageCount,  int quarterTurns,  Corner? selected,  List<PageCorners> undo,  List<PageCorners> redo)  $default,) {final _that = this;
switch (_that) {
case _CornerEditorState():
return $default(_that.page,_that.back,_that.original,_that.detected,_that.corners,_that.problem,_that.initial,_that.pageCount,_that.quarterTurns,_that.selected,_that.undo,_that.redo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScanPage page,  bool back,  Uint8List original,  PageCorners? detected,  PageCorners corners,  CornerProblem? problem,  PageCorners initial,  int pageCount,  int quarterTurns,  Corner? selected,  List<PageCorners> undo,  List<PageCorners> redo)?  $default,) {final _that = this;
switch (_that) {
case _CornerEditorState() when $default != null:
return $default(_that.page,_that.back,_that.original,_that.detected,_that.corners,_that.problem,_that.initial,_that.pageCount,_that.quarterTurns,_that.selected,_that.undo,_that.redo);case _:
  return null;

}
}

}

/// @nodoc


class _CornerEditorState extends CornerEditorState {
  const _CornerEditorState({required this.page, required this.back, required this.original, required this.detected, required this.corners, required this.problem, required this.initial, this.pageCount = 1, this.quarterTurns = 0, this.selected,  List<PageCorners> undo = const <PageCorners>[],  List<PageCorners> redo = const <PageCorners>[]}): _undo = undo,_redo = redo,super._();
  

@override final  ScanPage page;
@override final  bool back;
@override final  Uint8List original;
@override final  PageCorners? detected;
@override final  PageCorners corners;
@override final  CornerProblem? problem;
@override final  PageCorners initial;
@override@JsonKey() final  int pageCount;
@override@JsonKey() final  int quarterTurns;
@override final  Corner? selected;
 final  List<PageCorners> _undo;
@override@JsonKey() List<PageCorners> get undo {
  if (_undo is EqualUnmodifiableListView) return _undo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_undo);
}

 final  List<PageCorners> _redo;
@override@JsonKey() List<PageCorners> get redo {
  if (_redo is EqualUnmodifiableListView) return _redo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redo);
}


/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CornerEditorStateCopyWith<_CornerEditorState> get copyWith => __$CornerEditorStateCopyWithImpl<_CornerEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CornerEditorState&&(identical(other.page, page) || other.page == page)&&(identical(other.back, back) || other.back == back)&&const DeepCollectionEquality().equals(other.original, original)&&(identical(other.detected, detected) || other.detected == detected)&&(identical(other.corners, corners) || other.corners == corners)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.quarterTurns, quarterTurns) || other.quarterTurns == quarterTurns)&&(identical(other.selected, selected) || other.selected == selected)&&const DeepCollectionEquality().equals(other.undo, _undo)&&const DeepCollectionEquality().equals(other.redo, _redo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,back,const DeepCollectionEquality().hash(original),detected,corners,problem,initial,pageCount,quarterTurns,selected,const DeepCollectionEquality().hash(_undo),const DeepCollectionEquality().hash(_redo));
}

@override
String toString() {
    return 'CornerEditorState(page: $page, back: $back, original: $original, detected: $detected, corners: $corners, problem: $problem, initial: $initial, pageCount: $pageCount, quarterTurns: $quarterTurns, selected: $selected, undo: $undo, redo: $redo)';
}


}

/// @nodoc
abstract mixin class _$CornerEditorStateCopyWith<$Res> implements $CornerEditorStateCopyWith<$Res> {
  factory _$CornerEditorStateCopyWith(_CornerEditorState value, $Res Function(_CornerEditorState) _then) = __$CornerEditorStateCopyWithImpl;
@override @useResult
$Res call({
 ScanPage page, bool back, Uint8List original, PageCorners? detected, PageCorners corners, CornerProblem? problem, PageCorners initial, int pageCount, int quarterTurns, Corner? selected, List<PageCorners> undo, List<PageCorners> redo
});


@override $ScanPageCopyWith<$Res> get page;@override $PageCornersCopyWith<$Res>? get detected;@override $PageCornersCopyWith<$Res> get corners;@override $PageCornersCopyWith<$Res> get initial;

}
/// @nodoc
class __$CornerEditorStateCopyWithImpl<$Res>
    implements _$CornerEditorStateCopyWith<$Res> {
  __$CornerEditorStateCopyWithImpl(this._self, this._then);

  final _CornerEditorState _self;
  final $Res Function(_CornerEditorState) _then;

/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? back = null,Object? original = null,Object? detected = freezed,Object? corners = null,Object? problem = freezed,Object? initial = null,Object? pageCount = null,Object? quarterTurns = null,Object? selected = freezed,Object? undo = null,Object? redo = null,}) {
  return _then(_CornerEditorState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as ScanPage,back: null == back ? _self.back : back // ignore: cast_nullable_to_non_nullable
as bool,original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Uint8List,detected: freezed == detected ? _self.detected : detected // ignore: cast_nullable_to_non_nullable
as PageCorners?,corners: null == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as CornerProblem?,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as PageCorners,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,quarterTurns: null == quarterTurns ? _self.quarterTurns : quarterTurns // ignore: cast_nullable_to_non_nullable
as int,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Corner?,undo: null == undo ? _self._undo : undo // ignore: cast_nullable_to_non_nullable
as List<PageCorners>,redo: null == redo ? _self._redo : redo // ignore: cast_nullable_to_non_nullable
as List<PageCorners>,
  ));
}

/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanPageCopyWith<$Res> get page {
  
  return $ScanPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of CornerEditorState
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
}/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get corners {
  
  return $PageCornersCopyWith<$Res>(_self.corners, (value) {
    return _then(_self.copyWith(corners: value));
  });
}/// Create a copy of CornerEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get initial {
  
  return $PageCornersCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}
}

// dart format on
