// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'markup_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MarkupState {

 bool get ready; SignPage? get page; List<MarkColour> get colours; List<Marking> get markings; MarkTool get tool; String get penColour; String get highlightColour; int get widthIndex; String? get selected; bool get hidden; bool get canUndo; MarkupFailure? get failure;
/// Create a copy of MarkupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkupStateCopyWith<MarkupState> get copyWith => _$MarkupStateCopyWithImpl<MarkupState>(this as MarkupState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MarkupState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkupState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.page, _this.page) || other.page == _this.page)&&const DeepCollectionEquality().equals(other.colours, _this.colours)&&const DeepCollectionEquality().equals(other.markings, _this.markings)&&(identical(other.tool, _this.tool) || other.tool == _this.tool)&&(identical(other.penColour, _this.penColour) || other.penColour == _this.penColour)&&(identical(other.highlightColour, _this.highlightColour) || other.highlightColour == _this.highlightColour)&&(identical(other.widthIndex, _this.widthIndex) || other.widthIndex == _this.widthIndex)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden)&&(identical(other.canUndo, _this.canUndo) || other.canUndo == _this.canUndo)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as MarkupState;
  return Object.hash(runtimeType,_this.ready,_this.page,const DeepCollectionEquality().hash(_this.colours),const DeepCollectionEquality().hash(_this.markings),_this.tool,_this.penColour,_this.highlightColour,_this.widthIndex,_this.selected,_this.hidden,_this.canUndo,_this.failure);
}

@override
String toString() {
  final _this = this as MarkupState;
  return 'MarkupState(ready: ${_this.ready}, page: ${_this.page}, colours: ${_this.colours}, markings: ${_this.markings}, tool: ${_this.tool}, penColour: ${_this.penColour}, highlightColour: ${_this.highlightColour}, widthIndex: ${_this.widthIndex}, selected: ${_this.selected}, hidden: ${_this.hidden}, canUndo: ${_this.canUndo}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $MarkupStateCopyWith<$Res>  {
  factory $MarkupStateCopyWith(MarkupState value, $Res Function(MarkupState) _then) = _$MarkupStateCopyWithImpl;
@useResult
$Res call({
 bool ready, SignPage? page, List<MarkColour> colours, List<Marking> markings, MarkTool tool, String penColour, String highlightColour, int widthIndex, String? selected, bool hidden, bool canUndo, MarkupFailure? failure
});




}
/// @nodoc
class _$MarkupStateCopyWithImpl<$Res>
    implements $MarkupStateCopyWith<$Res> {
  _$MarkupStateCopyWithImpl(this._self, this._then);

  final MarkupState _self;
  final $Res Function(MarkupState) _then;

/// Create a copy of MarkupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? page = freezed,Object? colours = null,Object? markings = null,Object? tool = null,Object? penColour = null,Object? highlightColour = null,Object? widthIndex = null,Object? selected = freezed,Object? hidden = null,Object? canUndo = null,Object? failure = freezed,}) {
  return _then(MarkupState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as SignPage?,colours: null == colours ? _self.colours : colours // ignore: cast_nullable_to_non_nullable
as List<MarkColour>,markings: null == markings ? _self.markings : markings // ignore: cast_nullable_to_non_nullable
as List<Marking>,tool: null == tool ? _self.tool : tool // ignore: cast_nullable_to_non_nullable
as MarkTool,penColour: null == penColour ? _self.penColour : penColour // ignore: cast_nullable_to_non_nullable
as String,highlightColour: null == highlightColour ? _self.highlightColour : highlightColour // ignore: cast_nullable_to_non_nullable
as String,widthIndex: null == widthIndex ? _self.widthIndex : widthIndex // ignore: cast_nullable_to_non_nullable
as int,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as String?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as MarkupFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkupState].
extension MarkupStatePatterns on MarkupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarkupState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarkupState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarkupState value)  $default,){
final _that = this;
switch (_that) {
case _MarkupState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarkupState value)?  $default,){
final _that = this;
switch (_that) {
case _MarkupState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  SignPage? page,  List<MarkColour> colours,  List<Marking> markings,  MarkTool tool,  String penColour,  String highlightColour,  int widthIndex,  String? selected,  bool hidden,  bool canUndo,  MarkupFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarkupState() when $default != null:
return $default(_that.ready,_that.page,_that.colours,_that.markings,_that.tool,_that.penColour,_that.highlightColour,_that.widthIndex,_that.selected,_that.hidden,_that.canUndo,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  SignPage? page,  List<MarkColour> colours,  List<Marking> markings,  MarkTool tool,  String penColour,  String highlightColour,  int widthIndex,  String? selected,  bool hidden,  bool canUndo,  MarkupFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _MarkupState():
return $default(_that.ready,_that.page,_that.colours,_that.markings,_that.tool,_that.penColour,_that.highlightColour,_that.widthIndex,_that.selected,_that.hidden,_that.canUndo,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  SignPage? page,  List<MarkColour> colours,  List<Marking> markings,  MarkTool tool,  String penColour,  String highlightColour,  int widthIndex,  String? selected,  bool hidden,  bool canUndo,  MarkupFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _MarkupState() when $default != null:
return $default(_that.ready,_that.page,_that.colours,_that.markings,_that.tool,_that.penColour,_that.highlightColour,_that.widthIndex,_that.selected,_that.hidden,_that.canUndo,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _MarkupState extends MarkupState {
  const _MarkupState({this.ready = false, this.page,  List<MarkColour> colours = const <MarkColour>[],  List<Marking> markings = const <Marking>[], this.tool = MarkTool.highlight, this.penColour = '', this.highlightColour = '', this.widthIndex = 1, this.selected, this.hidden = false, this.canUndo = false, this.failure}): _colours = colours,_markings = markings,super._();
  

@override@JsonKey() final  bool ready;
@override final  SignPage? page;
 final  List<MarkColour> _colours;
@override@JsonKey() List<MarkColour> get colours {
  if (_colours is EqualUnmodifiableListView) return _colours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colours);
}

 final  List<Marking> _markings;
@override@JsonKey() List<Marking> get markings {
  if (_markings is EqualUnmodifiableListView) return _markings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_markings);
}

@override@JsonKey() final  MarkTool tool;
@override@JsonKey() final  String penColour;
@override@JsonKey() final  String highlightColour;
@override@JsonKey() final  int widthIndex;
@override final  String? selected;
@override@JsonKey() final  bool hidden;
@override@JsonKey() final  bool canUndo;
@override final  MarkupFailure? failure;

/// Create a copy of MarkupState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkupStateCopyWith<_MarkupState> get copyWith => __$MarkupStateCopyWithImpl<_MarkupState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkupState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.page, page) || other.page == page)&&const DeepCollectionEquality().equals(other.colours, _colours)&&const DeepCollectionEquality().equals(other.markings, _markings)&&(identical(other.tool, tool) || other.tool == tool)&&(identical(other.penColour, penColour) || other.penColour == penColour)&&(identical(other.highlightColour, highlightColour) || other.highlightColour == highlightColour)&&(identical(other.widthIndex, widthIndex) || other.widthIndex == widthIndex)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.canUndo, canUndo) || other.canUndo == canUndo)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,page,const DeepCollectionEquality().hash(_colours),const DeepCollectionEquality().hash(_markings),tool,penColour,highlightColour,widthIndex,selected,hidden,canUndo,failure);
}

@override
String toString() {
    return 'MarkupState(ready: $ready, page: $page, colours: $colours, markings: $markings, tool: $tool, penColour: $penColour, highlightColour: $highlightColour, widthIndex: $widthIndex, selected: $selected, hidden: $hidden, canUndo: $canUndo, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$MarkupStateCopyWith<$Res> implements $MarkupStateCopyWith<$Res> {
  factory _$MarkupStateCopyWith(_MarkupState value, $Res Function(_MarkupState) _then) = __$MarkupStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, SignPage? page, List<MarkColour> colours, List<Marking> markings, MarkTool tool, String penColour, String highlightColour, int widthIndex, String? selected, bool hidden, bool canUndo, MarkupFailure? failure
});




}
/// @nodoc
class __$MarkupStateCopyWithImpl<$Res>
    implements _$MarkupStateCopyWith<$Res> {
  __$MarkupStateCopyWithImpl(this._self, this._then);

  final _MarkupState _self;
  final $Res Function(_MarkupState) _then;

/// Create a copy of MarkupState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? page = freezed,Object? colours = null,Object? markings = null,Object? tool = null,Object? penColour = null,Object? highlightColour = null,Object? widthIndex = null,Object? selected = freezed,Object? hidden = null,Object? canUndo = null,Object? failure = freezed,}) {
  return _then(_MarkupState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as SignPage?,colours: null == colours ? _self._colours : colours // ignore: cast_nullable_to_non_nullable
as List<MarkColour>,markings: null == markings ? _self._markings : markings // ignore: cast_nullable_to_non_nullable
as List<Marking>,tool: null == tool ? _self.tool : tool // ignore: cast_nullable_to_non_nullable
as MarkTool,penColour: null == penColour ? _self.penColour : penColour // ignore: cast_nullable_to_non_nullable
as String,highlightColour: null == highlightColour ? _self.highlightColour : highlightColour // ignore: cast_nullable_to_non_nullable
as String,widthIndex: null == widthIndex ? _self.widthIndex : widthIndex // ignore: cast_nullable_to_non_nullable
as int,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as String?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as MarkupFailure?,
  ));
}


}

// dart format on
