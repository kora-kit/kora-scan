// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibraryView {

 LibraryOrder get order; bool get ascending; LibraryLayout get layout; bool get monthHeaders;
/// Create a copy of LibraryView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryViewCopyWith<LibraryView> get copyWith => _$LibraryViewCopyWithImpl<LibraryView>(this as LibraryView, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryView&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.ascending, _this.ascending) || other.ascending == _this.ascending)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.monthHeaders, _this.monthHeaders) || other.monthHeaders == _this.monthHeaders));
}


@override
int get hashCode {
  final _this = this as LibraryView;
  return Object.hash(runtimeType,_this.order,_this.ascending,_this.layout,_this.monthHeaders);
}

@override
String toString() {
  final _this = this as LibraryView;
  return 'LibraryView(order: ${_this.order}, ascending: ${_this.ascending}, layout: ${_this.layout}, monthHeaders: ${_this.monthHeaders})';
}


}

/// @nodoc
abstract mixin class $LibraryViewCopyWith<$Res>  {
  factory $LibraryViewCopyWith(LibraryView value, $Res Function(LibraryView) _then) = _$LibraryViewCopyWithImpl;
@useResult
$Res call({
 LibraryOrder order, bool ascending, LibraryLayout layout, bool monthHeaders
});




}
/// @nodoc
class _$LibraryViewCopyWithImpl<$Res>
    implements $LibraryViewCopyWith<$Res> {
  _$LibraryViewCopyWithImpl(this._self, this._then);

  final LibraryView _self;
  final $Res Function(LibraryView) _then;

/// Create a copy of LibraryView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? ascending = null,Object? layout = null,Object? monthHeaders = null,}) {
  return _then(LibraryView(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as LibraryOrder,ascending: null == ascending ? _self.ascending : ascending // ignore: cast_nullable_to_non_nullable
as bool,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as LibraryLayout,monthHeaders: null == monthHeaders ? _self.monthHeaders : monthHeaders // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LibraryView].
extension LibraryViewPatterns on LibraryView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryView value)  $default,){
final _that = this;
switch (_that) {
case _LibraryView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryView value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LibraryOrder order,  bool ascending,  LibraryLayout layout,  bool monthHeaders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryView() when $default != null:
return $default(_that.order,_that.ascending,_that.layout,_that.monthHeaders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LibraryOrder order,  bool ascending,  LibraryLayout layout,  bool monthHeaders)  $default,) {final _that = this;
switch (_that) {
case _LibraryView():
return $default(_that.order,_that.ascending,_that.layout,_that.monthHeaders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LibraryOrder order,  bool ascending,  LibraryLayout layout,  bool monthHeaders)?  $default,) {final _that = this;
switch (_that) {
case _LibraryView() when $default != null:
return $default(_that.order,_that.ascending,_that.layout,_that.monthHeaders);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryView extends LibraryView {
  const _LibraryView({this.order = LibraryOrder.changed, this.ascending = false, this.layout = LibraryLayout.list, this.monthHeaders = true}): super._();
  

@override@JsonKey() final  LibraryOrder order;
@override@JsonKey() final  bool ascending;
@override@JsonKey() final  LibraryLayout layout;
@override@JsonKey() final  bool monthHeaders;

/// Create a copy of LibraryView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryViewCopyWith<_LibraryView> get copyWith => __$LibraryViewCopyWithImpl<_LibraryView>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryView&&(identical(other.order, order) || other.order == order)&&(identical(other.ascending, ascending) || other.ascending == ascending)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.monthHeaders, monthHeaders) || other.monthHeaders == monthHeaders));
}


@override
int get hashCode {
    return Object.hash(runtimeType,order,ascending,layout,monthHeaders);
}

@override
String toString() {
    return 'LibraryView(order: $order, ascending: $ascending, layout: $layout, monthHeaders: $monthHeaders)';
}


}

/// @nodoc
abstract mixin class _$LibraryViewCopyWith<$Res> implements $LibraryViewCopyWith<$Res> {
  factory _$LibraryViewCopyWith(_LibraryView value, $Res Function(_LibraryView) _then) = __$LibraryViewCopyWithImpl;
@override @useResult
$Res call({
 LibraryOrder order, bool ascending, LibraryLayout layout, bool monthHeaders
});




}
/// @nodoc
class __$LibraryViewCopyWithImpl<$Res>
    implements _$LibraryViewCopyWith<$Res> {
  __$LibraryViewCopyWithImpl(this._self, this._then);

  final _LibraryView _self;
  final $Res Function(_LibraryView) _then;

/// Create a copy of LibraryView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? ascending = null,Object? layout = null,Object? monthHeaders = null,}) {
  return _then(_LibraryView(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as LibraryOrder,ascending: null == ascending ? _self.ascending : ascending // ignore: cast_nullable_to_non_nullable
as bool,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as LibraryLayout,monthHeaders: null == monthHeaders ? _self.monthHeaders : monthHeaders // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
