// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trim_editor_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TrimEditorState {

 ScanPage get page; Uint8List get image; PageTrim get frame; PageTrim get initial; TrimProblem? get problem; int get pageCount; TrimShape get shape; TrimPart? get selected;
/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrimEditorStateCopyWith<TrimEditorState> get copyWith => _$TrimEditorStateCopyWithImpl<TrimEditorState>(this as TrimEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrimEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrimEditorState&&(identical(other.page, _this.page) || other.page == _this.page)&&const DeepCollectionEquality().equals(other.image, _this.image)&&(identical(other.frame, _this.frame) || other.frame == _this.frame)&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.problem, _this.problem) || other.problem == _this.problem)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.shape, _this.shape) || other.shape == _this.shape)&&(identical(other.selected, _this.selected) || other.selected == _this.selected));
}


@override
int get hashCode {
  final _this = this as TrimEditorState;
  return Object.hash(runtimeType,_this.page,const DeepCollectionEquality().hash(_this.image),_this.frame,_this.initial,_this.problem,_this.pageCount,_this.shape,_this.selected);
}

@override
String toString() {
  final _this = this as TrimEditorState;
  return 'TrimEditorState(page: ${_this.page}, image: ${_this.image}, frame: ${_this.frame}, initial: ${_this.initial}, problem: ${_this.problem}, pageCount: ${_this.pageCount}, shape: ${_this.shape}, selected: ${_this.selected})';
}


}

/// @nodoc
abstract mixin class $TrimEditorStateCopyWith<$Res>  {
  factory $TrimEditorStateCopyWith(TrimEditorState value, $Res Function(TrimEditorState) _then) = _$TrimEditorStateCopyWithImpl;
@useResult
$Res call({
 ScanPage page, Uint8List image, PageTrim frame, PageTrim initial, TrimProblem? problem, int pageCount, TrimShape shape, TrimPart? selected
});


$ScanPageCopyWith<$Res> get page;$PageTrimCopyWith<$Res> get frame;$PageTrimCopyWith<$Res> get initial;

}
/// @nodoc
class _$TrimEditorStateCopyWithImpl<$Res>
    implements $TrimEditorStateCopyWith<$Res> {
  _$TrimEditorStateCopyWithImpl(this._self, this._then);

  final TrimEditorState _self;
  final $Res Function(TrimEditorState) _then;

/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? image = null,Object? frame = null,Object? initial = null,Object? problem = freezed,Object? pageCount = null,Object? shape = null,Object? selected = freezed,}) {
  return _then(TrimEditorState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as ScanPage,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as Uint8List,frame: null == frame ? _self.frame : frame // ignore: cast_nullable_to_non_nullable
as PageTrim,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as PageTrim,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as TrimProblem?,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,shape: null == shape ? _self.shape : shape // ignore: cast_nullable_to_non_nullable
as TrimShape,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as TrimPart?,
  ));
}
/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanPageCopyWith<$Res> get page {
  
  return $ScanPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageTrimCopyWith<$Res> get frame {
  
  return $PageTrimCopyWith<$Res>(_self.frame, (value) {
    return _then(_self.copyWith(frame: value));
  });
}/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageTrimCopyWith<$Res> get initial {
  
  return $PageTrimCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}
}


/// Adds pattern-matching-related methods to [TrimEditorState].
extension TrimEditorStatePatterns on TrimEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrimEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrimEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrimEditorState value)  $default,){
final _that = this;
switch (_that) {
case _TrimEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrimEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _TrimEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScanPage page,  Uint8List image,  PageTrim frame,  PageTrim initial,  TrimProblem? problem,  int pageCount,  TrimShape shape,  TrimPart? selected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrimEditorState() when $default != null:
return $default(_that.page,_that.image,_that.frame,_that.initial,_that.problem,_that.pageCount,_that.shape,_that.selected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScanPage page,  Uint8List image,  PageTrim frame,  PageTrim initial,  TrimProblem? problem,  int pageCount,  TrimShape shape,  TrimPart? selected)  $default,) {final _that = this;
switch (_that) {
case _TrimEditorState():
return $default(_that.page,_that.image,_that.frame,_that.initial,_that.problem,_that.pageCount,_that.shape,_that.selected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScanPage page,  Uint8List image,  PageTrim frame,  PageTrim initial,  TrimProblem? problem,  int pageCount,  TrimShape shape,  TrimPart? selected)?  $default,) {final _that = this;
switch (_that) {
case _TrimEditorState() when $default != null:
return $default(_that.page,_that.image,_that.frame,_that.initial,_that.problem,_that.pageCount,_that.shape,_that.selected);case _:
  return null;

}
}

}

/// @nodoc


class _TrimEditorState extends TrimEditorState {
  const _TrimEditorState({required this.page, required this.image, required this.frame, required this.initial, required this.problem, this.pageCount = 1, this.shape = TrimShape.free, this.selected}): super._();
  

@override final  ScanPage page;
@override final  Uint8List image;
@override final  PageTrim frame;
@override final  PageTrim initial;
@override final  TrimProblem? problem;
@override@JsonKey() final  int pageCount;
@override@JsonKey() final  TrimShape shape;
@override final  TrimPart? selected;

/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrimEditorStateCopyWith<_TrimEditorState> get copyWith => __$TrimEditorStateCopyWithImpl<_TrimEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrimEditorState&&(identical(other.page, page) || other.page == page)&&const DeepCollectionEquality().equals(other.image, image)&&(identical(other.frame, frame) || other.frame == frame)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.shape, shape) || other.shape == shape)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,const DeepCollectionEquality().hash(image),frame,initial,problem,pageCount,shape,selected);
}

@override
String toString() {
    return 'TrimEditorState(page: $page, image: $image, frame: $frame, initial: $initial, problem: $problem, pageCount: $pageCount, shape: $shape, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$TrimEditorStateCopyWith<$Res> implements $TrimEditorStateCopyWith<$Res> {
  factory _$TrimEditorStateCopyWith(_TrimEditorState value, $Res Function(_TrimEditorState) _then) = __$TrimEditorStateCopyWithImpl;
@override @useResult
$Res call({
 ScanPage page, Uint8List image, PageTrim frame, PageTrim initial, TrimProblem? problem, int pageCount, TrimShape shape, TrimPart? selected
});


@override $ScanPageCopyWith<$Res> get page;@override $PageTrimCopyWith<$Res> get frame;@override $PageTrimCopyWith<$Res> get initial;

}
/// @nodoc
class __$TrimEditorStateCopyWithImpl<$Res>
    implements _$TrimEditorStateCopyWith<$Res> {
  __$TrimEditorStateCopyWithImpl(this._self, this._then);

  final _TrimEditorState _self;
  final $Res Function(_TrimEditorState) _then;

/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? image = null,Object? frame = null,Object? initial = null,Object? problem = freezed,Object? pageCount = null,Object? shape = null,Object? selected = freezed,}) {
  return _then(_TrimEditorState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as ScanPage,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as Uint8List,frame: null == frame ? _self.frame : frame // ignore: cast_nullable_to_non_nullable
as PageTrim,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as PageTrim,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as TrimProblem?,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,shape: null == shape ? _self.shape : shape // ignore: cast_nullable_to_non_nullable
as TrimShape,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as TrimPart?,
  ));
}

/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanPageCopyWith<$Res> get page {
  
  return $ScanPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageTrimCopyWith<$Res> get frame {
  
  return $PageTrimCopyWith<$Res>(_self.frame, (value) {
    return _then(_self.copyWith(frame: value));
  });
}/// Create a copy of TrimEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageTrimCopyWith<$Res> get initial {
  
  return $PageTrimCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}
}

// dart format on
