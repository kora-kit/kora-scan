// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScanPage {

 String get id; int get position; PageLook get look; int get quarterTurns;
/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanPageCopyWith<ScanPage> get copyWith => _$ScanPageCopyWithImpl<ScanPage>(this as ScanPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScanPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanPage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.look, _this.look) || other.look == _this.look)&&(identical(other.quarterTurns, _this.quarterTurns) || other.quarterTurns == _this.quarterTurns));
}


@override
int get hashCode {
  final _this = this as ScanPage;
  return Object.hash(runtimeType,_this.id,_this.position,_this.look,_this.quarterTurns);
}

@override
String toString() {
  final _this = this as ScanPage;
  return 'ScanPage(id: ${_this.id}, position: ${_this.position}, look: ${_this.look}, quarterTurns: ${_this.quarterTurns})';
}


}

/// @nodoc
abstract mixin class $ScanPageCopyWith<$Res>  {
  factory $ScanPageCopyWith(ScanPage value, $Res Function(ScanPage) _then) = _$ScanPageCopyWithImpl;
@useResult
$Res call({
 String id, int position, PageLook look, int quarterTurns
});




}
/// @nodoc
class _$ScanPageCopyWithImpl<$Res>
    implements $ScanPageCopyWith<$Res> {
  _$ScanPageCopyWithImpl(this._self, this._then);

  final ScanPage _self;
  final $Res Function(ScanPage) _then;

/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,Object? look = null,Object? quarterTurns = null,}) {
  return _then(ScanPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,quarterTurns: null == quarterTurns ? _self.quarterTurns : quarterTurns // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanPage].
extension ScanPagePatterns on ScanPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanPage value)  $default,){
final _that = this;
switch (_that) {
case _ScanPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanPage value)?  $default,){
final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int position,  PageLook look,  int quarterTurns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
return $default(_that.id,_that.position,_that.look,_that.quarterTurns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int position,  PageLook look,  int quarterTurns)  $default,) {final _that = this;
switch (_that) {
case _ScanPage():
return $default(_that.id,_that.position,_that.look,_that.quarterTurns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int position,  PageLook look,  int quarterTurns)?  $default,) {final _that = this;
switch (_that) {
case _ScanPage() when $default != null:
return $default(_that.id,_that.position,_that.look,_that.quarterTurns);case _:
  return null;

}
}

}

/// @nodoc


class _ScanPage implements ScanPage {
  const _ScanPage({required this.id, required this.position, required this.look, required this.quarterTurns});
  

@override final  String id;
@override final  int position;
@override final  PageLook look;
@override final  int quarterTurns;

/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanPageCopyWith<_ScanPage> get copyWith => __$ScanPageCopyWithImpl<_ScanPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanPage&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.look, look) || other.look == look)&&(identical(other.quarterTurns, quarterTurns) || other.quarterTurns == quarterTurns));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,position,look,quarterTurns);
}

@override
String toString() {
    return 'ScanPage(id: $id, position: $position, look: $look, quarterTurns: $quarterTurns)';
}


}

/// @nodoc
abstract mixin class _$ScanPageCopyWith<$Res> implements $ScanPageCopyWith<$Res> {
  factory _$ScanPageCopyWith(_ScanPage value, $Res Function(_ScanPage) _then) = __$ScanPageCopyWithImpl;
@override @useResult
$Res call({
 String id, int position, PageLook look, int quarterTurns
});




}
/// @nodoc
class __$ScanPageCopyWithImpl<$Res>
    implements _$ScanPageCopyWith<$Res> {
  __$ScanPageCopyWithImpl(this._self, this._then);

  final _ScanPage _self;
  final $Res Function(_ScanPage) _then;

/// Create a copy of ScanPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? look = null,Object? quarterTurns = null,}) {
  return _then(_ScanPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as PageLook,quarterTurns: null == quarterTurns ? _self.quarterTurns : quarterTurns // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
