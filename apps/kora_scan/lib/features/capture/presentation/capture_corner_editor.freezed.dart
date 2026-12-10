// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'capture_corner_editor.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CaptureCornerState {

 CapturedPage get page; Uint8List get photo; PageCorners get corners; PageCorners get initial; CornerProblem? get problem; Corner? get selected; bool get searching; bool get noEdges;
/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureCornerStateCopyWith<CaptureCornerState> get copyWith => _$CaptureCornerStateCopyWithImpl<CaptureCornerState>(this as CaptureCornerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CaptureCornerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureCornerState&&(identical(other.page, _this.page) || other.page == _this.page)&&const DeepCollectionEquality().equals(other.photo, _this.photo)&&(identical(other.corners, _this.corners) || other.corners == _this.corners)&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.problem, _this.problem) || other.problem == _this.problem)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.searching, _this.searching) || other.searching == _this.searching)&&(identical(other.noEdges, _this.noEdges) || other.noEdges == _this.noEdges));
}


@override
int get hashCode {
  final _this = this as CaptureCornerState;
  return Object.hash(runtimeType,_this.page,const DeepCollectionEquality().hash(_this.photo),_this.corners,_this.initial,_this.problem,_this.selected,_this.searching,_this.noEdges);
}

@override
String toString() {
  final _this = this as CaptureCornerState;
  return 'CaptureCornerState(page: ${_this.page}, photo: ${_this.photo}, corners: ${_this.corners}, initial: ${_this.initial}, problem: ${_this.problem}, selected: ${_this.selected}, searching: ${_this.searching}, noEdges: ${_this.noEdges})';
}


}

/// @nodoc
abstract mixin class $CaptureCornerStateCopyWith<$Res>  {
  factory $CaptureCornerStateCopyWith(CaptureCornerState value, $Res Function(CaptureCornerState) _then) = _$CaptureCornerStateCopyWithImpl;
@useResult
$Res call({
 CapturedPage page, Uint8List photo, PageCorners corners, PageCorners initial, CornerProblem? problem, Corner? selected, bool searching, bool noEdges
});


$CapturedPageCopyWith<$Res> get page;$PageCornersCopyWith<$Res> get corners;$PageCornersCopyWith<$Res> get initial;

}
/// @nodoc
class _$CaptureCornerStateCopyWithImpl<$Res>
    implements $CaptureCornerStateCopyWith<$Res> {
  _$CaptureCornerStateCopyWithImpl(this._self, this._then);

  final CaptureCornerState _self;
  final $Res Function(CaptureCornerState) _then;

/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? photo = null,Object? corners = null,Object? initial = null,Object? problem = freezed,Object? selected = freezed,Object? searching = null,Object? noEdges = null,}) {
  return _then(CaptureCornerState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as CapturedPage,photo: null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as Uint8List,corners: null == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as PageCorners,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as CornerProblem?,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Corner?,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,noEdges: null == noEdges ? _self.noEdges : noEdges // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res> get page {
  
  return $CapturedPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get corners {
  
  return $PageCornersCopyWith<$Res>(_self.corners, (value) {
    return _then(_self.copyWith(corners: value));
  });
}/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get initial {
  
  return $PageCornersCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}
}


/// Adds pattern-matching-related methods to [CaptureCornerState].
extension CaptureCornerStatePatterns on CaptureCornerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaptureCornerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaptureCornerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaptureCornerState value)  $default,){
final _that = this;
switch (_that) {
case _CaptureCornerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaptureCornerState value)?  $default,){
final _that = this;
switch (_that) {
case _CaptureCornerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CapturedPage page,  Uint8List photo,  PageCorners corners,  PageCorners initial,  CornerProblem? problem,  Corner? selected,  bool searching,  bool noEdges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaptureCornerState() when $default != null:
return $default(_that.page,_that.photo,_that.corners,_that.initial,_that.problem,_that.selected,_that.searching,_that.noEdges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CapturedPage page,  Uint8List photo,  PageCorners corners,  PageCorners initial,  CornerProblem? problem,  Corner? selected,  bool searching,  bool noEdges)  $default,) {final _that = this;
switch (_that) {
case _CaptureCornerState():
return $default(_that.page,_that.photo,_that.corners,_that.initial,_that.problem,_that.selected,_that.searching,_that.noEdges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CapturedPage page,  Uint8List photo,  PageCorners corners,  PageCorners initial,  CornerProblem? problem,  Corner? selected,  bool searching,  bool noEdges)?  $default,) {final _that = this;
switch (_that) {
case _CaptureCornerState() when $default != null:
return $default(_that.page,_that.photo,_that.corners,_that.initial,_that.problem,_that.selected,_that.searching,_that.noEdges);case _:
  return null;

}
}

}

/// @nodoc


class _CaptureCornerState extends CaptureCornerState {
  const _CaptureCornerState({required this.page, required this.photo, required this.corners, required this.initial, required this.problem, this.selected, this.searching = false, this.noEdges = false}): super._();
  

@override final  CapturedPage page;
@override final  Uint8List photo;
@override final  PageCorners corners;
@override final  PageCorners initial;
@override final  CornerProblem? problem;
@override final  Corner? selected;
@override@JsonKey() final  bool searching;
@override@JsonKey() final  bool noEdges;

/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaptureCornerStateCopyWith<_CaptureCornerState> get copyWith => __$CaptureCornerStateCopyWithImpl<_CaptureCornerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaptureCornerState&&(identical(other.page, page) || other.page == page)&&const DeepCollectionEquality().equals(other.photo, photo)&&(identical(other.corners, corners) || other.corners == corners)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.searching, searching) || other.searching == searching)&&(identical(other.noEdges, noEdges) || other.noEdges == noEdges));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,const DeepCollectionEquality().hash(photo),corners,initial,problem,selected,searching,noEdges);
}

@override
String toString() {
    return 'CaptureCornerState(page: $page, photo: $photo, corners: $corners, initial: $initial, problem: $problem, selected: $selected, searching: $searching, noEdges: $noEdges)';
}


}

/// @nodoc
abstract mixin class _$CaptureCornerStateCopyWith<$Res> implements $CaptureCornerStateCopyWith<$Res> {
  factory _$CaptureCornerStateCopyWith(_CaptureCornerState value, $Res Function(_CaptureCornerState) _then) = __$CaptureCornerStateCopyWithImpl;
@override @useResult
$Res call({
 CapturedPage page, Uint8List photo, PageCorners corners, PageCorners initial, CornerProblem? problem, Corner? selected, bool searching, bool noEdges
});


@override $CapturedPageCopyWith<$Res> get page;@override $PageCornersCopyWith<$Res> get corners;@override $PageCornersCopyWith<$Res> get initial;

}
/// @nodoc
class __$CaptureCornerStateCopyWithImpl<$Res>
    implements _$CaptureCornerStateCopyWith<$Res> {
  __$CaptureCornerStateCopyWithImpl(this._self, this._then);

  final _CaptureCornerState _self;
  final $Res Function(_CaptureCornerState) _then;

/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? photo = null,Object? corners = null,Object? initial = null,Object? problem = freezed,Object? selected = freezed,Object? searching = null,Object? noEdges = null,}) {
  return _then(_CaptureCornerState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as CapturedPage,photo: null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as Uint8List,corners: null == corners ? _self.corners : corners // ignore: cast_nullable_to_non_nullable
as PageCorners,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as PageCorners,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as CornerProblem?,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Corner?,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,noEdges: null == noEdges ? _self.noEdges : noEdges // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CapturedPageCopyWith<$Res> get page {
  
  return $CapturedPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of CaptureCornerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageCornersCopyWith<$Res> get corners {
  
  return $PageCornersCopyWith<$Res>(_self.corners, (value) {
    return _then(_self.copyWith(corners: value));
  });
}/// Create a copy of CaptureCornerState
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
