// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'finder_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FinderState {

 FinderStage get stage; PhotoAccess get access; FinderWindow get window; bool get searching; bool get started; bool get finished; int get checked; int get total; int get skipped; List<FoundPhoto> get results; Set<String> get selected; bool get together; bool get importing; int get imported; FinderFailure? get failure; DocumentFailure? get importFailure;
/// Create a copy of FinderState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinderStateCopyWith<FinderState> get copyWith => _$FinderStateCopyWithImpl<FinderState>(this as FinderState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FinderState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinderState&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.access, _this.access) || other.access == _this.access)&&(identical(other.window, _this.window) || other.window == _this.window)&&(identical(other.searching, _this.searching) || other.searching == _this.searching)&&(identical(other.started, _this.started) || other.started == _this.started)&&(identical(other.finished, _this.finished) || other.finished == _this.finished)&&(identical(other.checked, _this.checked) || other.checked == _this.checked)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped)&&const DeepCollectionEquality().equals(other.results, _this.results)&&const DeepCollectionEquality().equals(other.selected, _this.selected)&&(identical(other.together, _this.together) || other.together == _this.together)&&(identical(other.importing, _this.importing) || other.importing == _this.importing)&&(identical(other.imported, _this.imported) || other.imported == _this.imported)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.importFailure, _this.importFailure) || other.importFailure == _this.importFailure));
}


@override
int get hashCode {
  final _this = this as FinderState;
  return Object.hash(runtimeType,_this.stage,_this.access,_this.window,_this.searching,_this.started,_this.finished,_this.checked,_this.total,_this.skipped,const DeepCollectionEquality().hash(_this.results),const DeepCollectionEquality().hash(_this.selected),_this.together,_this.importing,_this.imported,_this.failure,_this.importFailure);
}

@override
String toString() {
  final _this = this as FinderState;
  return 'FinderState(stage: ${_this.stage}, access: ${_this.access}, window: ${_this.window}, searching: ${_this.searching}, started: ${_this.started}, finished: ${_this.finished}, checked: ${_this.checked}, total: ${_this.total}, skipped: ${_this.skipped}, results: ${_this.results}, selected: ${_this.selected}, together: ${_this.together}, importing: ${_this.importing}, imported: ${_this.imported}, failure: ${_this.failure}, importFailure: ${_this.importFailure})';
}


}

/// @nodoc
abstract mixin class $FinderStateCopyWith<$Res>  {
  factory $FinderStateCopyWith(FinderState value, $Res Function(FinderState) _then) = _$FinderStateCopyWithImpl;
@useResult
$Res call({
 FinderStage stage, PhotoAccess access, FinderWindow window, bool searching, bool started, bool finished, int checked, int total, int skipped, List<FoundPhoto> results, Set<String> selected, bool together, bool importing, int imported, FinderFailure? failure, DocumentFailure? importFailure
});




}
/// @nodoc
class _$FinderStateCopyWithImpl<$Res>
    implements $FinderStateCopyWith<$Res> {
  _$FinderStateCopyWithImpl(this._self, this._then);

  final FinderState _self;
  final $Res Function(FinderState) _then;

/// Create a copy of FinderState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stage = null,Object? access = null,Object? window = null,Object? searching = null,Object? started = null,Object? finished = null,Object? checked = null,Object? total = null,Object? skipped = null,Object? results = null,Object? selected = null,Object? together = null,Object? importing = null,Object? imported = null,Object? failure = freezed,Object? importFailure = freezed,}) {
  return _then(FinderState(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as FinderStage,access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as PhotoAccess,window: null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as FinderWindow,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<FoundPhoto>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Set<String>,together: null == together ? _self.together : together // ignore: cast_nullable_to_non_nullable
as bool,importing: null == importing ? _self.importing : importing // ignore: cast_nullable_to_non_nullable
as bool,imported: null == imported ? _self.imported : imported // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FinderFailure?,importFailure: freezed == importFailure ? _self.importFailure : importFailure // ignore: cast_nullable_to_non_nullable
as DocumentFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [FinderState].
extension FinderStatePatterns on FinderState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinderState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinderState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinderState value)  $default,){
final _that = this;
switch (_that) {
case _FinderState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinderState value)?  $default,){
final _that = this;
switch (_that) {
case _FinderState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FinderStage stage,  PhotoAccess access,  FinderWindow window,  bool searching,  bool started,  bool finished,  int checked,  int total,  int skipped,  List<FoundPhoto> results,  Set<String> selected,  bool together,  bool importing,  int imported,  FinderFailure? failure,  DocumentFailure? importFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinderState() when $default != null:
return $default(_that.stage,_that.access,_that.window,_that.searching,_that.started,_that.finished,_that.checked,_that.total,_that.skipped,_that.results,_that.selected,_that.together,_that.importing,_that.imported,_that.failure,_that.importFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FinderStage stage,  PhotoAccess access,  FinderWindow window,  bool searching,  bool started,  bool finished,  int checked,  int total,  int skipped,  List<FoundPhoto> results,  Set<String> selected,  bool together,  bool importing,  int imported,  FinderFailure? failure,  DocumentFailure? importFailure)  $default,) {final _that = this;
switch (_that) {
case _FinderState():
return $default(_that.stage,_that.access,_that.window,_that.searching,_that.started,_that.finished,_that.checked,_that.total,_that.skipped,_that.results,_that.selected,_that.together,_that.importing,_that.imported,_that.failure,_that.importFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FinderStage stage,  PhotoAccess access,  FinderWindow window,  bool searching,  bool started,  bool finished,  int checked,  int total,  int skipped,  List<FoundPhoto> results,  Set<String> selected,  bool together,  bool importing,  int imported,  FinderFailure? failure,  DocumentFailure? importFailure)?  $default,) {final _that = this;
switch (_that) {
case _FinderState() when $default != null:
return $default(_that.stage,_that.access,_that.window,_that.searching,_that.started,_that.finished,_that.checked,_that.total,_that.skipped,_that.results,_that.selected,_that.together,_that.importing,_that.imported,_that.failure,_that.importFailure);case _:
  return null;

}
}

}

/// @nodoc


class _FinderState extends FinderState {
  const _FinderState({this.stage = FinderStage.loading, this.access = PhotoAccess.denied, this.window = FinderWindow.year, this.searching = false, this.started = false, this.finished = false, this.checked = 0, this.total = 0, this.skipped = 0,  List<FoundPhoto> results = const <FoundPhoto>[],  Set<String> selected = const <String>{}, this.together = false, this.importing = false, this.imported = 0, this.failure, this.importFailure}): _results = results,_selected = selected,super._();
  

@override@JsonKey() final  FinderStage stage;
@override@JsonKey() final  PhotoAccess access;
@override@JsonKey() final  FinderWindow window;
@override@JsonKey() final  bool searching;
@override@JsonKey() final  bool started;
@override@JsonKey() final  bool finished;
@override@JsonKey() final  int checked;
@override@JsonKey() final  int total;
@override@JsonKey() final  int skipped;
 final  List<FoundPhoto> _results;
@override@JsonKey() List<FoundPhoto> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

 final  Set<String> _selected;
@override@JsonKey() Set<String> get selected {
  if (_selected is EqualUnmodifiableSetView) return _selected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selected);
}

@override@JsonKey() final  bool together;
@override@JsonKey() final  bool importing;
@override@JsonKey() final  int imported;
@override final  FinderFailure? failure;
@override final  DocumentFailure? importFailure;

/// Create a copy of FinderState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinderStateCopyWith<_FinderState> get copyWith => __$FinderStateCopyWithImpl<_FinderState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinderState&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.access, access) || other.access == access)&&(identical(other.window, window) || other.window == window)&&(identical(other.searching, searching) || other.searching == searching)&&(identical(other.started, started) || other.started == started)&&(identical(other.finished, finished) || other.finished == finished)&&(identical(other.checked, checked) || other.checked == checked)&&(identical(other.total, total) || other.total == total)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&const DeepCollectionEquality().equals(other.results, _results)&&const DeepCollectionEquality().equals(other.selected, _selected)&&(identical(other.together, together) || other.together == together)&&(identical(other.importing, importing) || other.importing == importing)&&(identical(other.imported, imported) || other.imported == imported)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.importFailure, importFailure) || other.importFailure == importFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stage,access,window,searching,started,finished,checked,total,skipped,const DeepCollectionEquality().hash(_results),const DeepCollectionEquality().hash(_selected),together,importing,imported,failure,importFailure);
}

@override
String toString() {
    return 'FinderState(stage: $stage, access: $access, window: $window, searching: $searching, started: $started, finished: $finished, checked: $checked, total: $total, skipped: $skipped, results: $results, selected: $selected, together: $together, importing: $importing, imported: $imported, failure: $failure, importFailure: $importFailure)';
}


}

/// @nodoc
abstract mixin class _$FinderStateCopyWith<$Res> implements $FinderStateCopyWith<$Res> {
  factory _$FinderStateCopyWith(_FinderState value, $Res Function(_FinderState) _then) = __$FinderStateCopyWithImpl;
@override @useResult
$Res call({
 FinderStage stage, PhotoAccess access, FinderWindow window, bool searching, bool started, bool finished, int checked, int total, int skipped, List<FoundPhoto> results, Set<String> selected, bool together, bool importing, int imported, FinderFailure? failure, DocumentFailure? importFailure
});




}
/// @nodoc
class __$FinderStateCopyWithImpl<$Res>
    implements _$FinderStateCopyWith<$Res> {
  __$FinderStateCopyWithImpl(this._self, this._then);

  final _FinderState _self;
  final $Res Function(_FinderState) _then;

/// Create a copy of FinderState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? access = null,Object? window = null,Object? searching = null,Object? started = null,Object? finished = null,Object? checked = null,Object? total = null,Object? skipped = null,Object? results = null,Object? selected = null,Object? together = null,Object? importing = null,Object? imported = null,Object? failure = freezed,Object? importFailure = freezed,}) {
  return _then(_FinderState(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as FinderStage,access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as PhotoAccess,window: null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as FinderWindow,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<FoundPhoto>,selected: null == selected ? _self._selected : selected // ignore: cast_nullable_to_non_nullable
as Set<String>,together: null == together ? _self.together : together // ignore: cast_nullable_to_non_nullable
as bool,importing: null == importing ? _self.importing : importing // ignore: cast_nullable_to_non_nullable
as bool,imported: null == imported ? _self.imported : imported // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FinderFailure?,importFailure: freezed == importFailure ? _self.importFailure : importFailure // ignore: cast_nullable_to_non_nullable
as DocumentFailure?,
  ));
}


}

// dart format on
