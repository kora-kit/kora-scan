// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_drag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DropTarget {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DropTarget);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DropTarget()';
}


}

/// @nodoc
class $DropTargetCopyWith<$Res>  {
$DropTargetCopyWith(DropTarget _, $Res Function(DropTarget) __);
}


/// Adds pattern-matching-related methods to [DropTarget].
extension DropTargetPatterns on DropTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DropInFolder value)?  folder,TResult Function( DropInNewFolder value)?  newFolder,TResult Function( DropInBin value)?  bin,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DropInFolder() when folder != null:
return folder(_that);case DropInNewFolder() when newFolder != null:
return newFolder(_that);case DropInBin() when bin != null:
return bin(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DropInFolder value)  folder,required TResult Function( DropInNewFolder value)  newFolder,required TResult Function( DropInBin value)  bin,}){
final _that = this;
switch (_that) {
case DropInFolder():
return folder(_that);case DropInNewFolder():
return newFolder(_that);case DropInBin():
return bin(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DropInFolder value)?  folder,TResult? Function( DropInNewFolder value)?  newFolder,TResult? Function( DropInBin value)?  bin,}){
final _that = this;
switch (_that) {
case DropInFolder() when folder != null:
return folder(_that);case DropInNewFolder() when newFolder != null:
return newFolder(_that);case DropInBin() when bin != null:
return bin(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? id,  String name)?  folder,TResult Function()?  newFolder,TResult Function()?  bin,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DropInFolder() when folder != null:
return folder(_that.id,_that.name);case DropInNewFolder() when newFolder != null:
return newFolder();case DropInBin() when bin != null:
return bin();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? id,  String name)  folder,required TResult Function()  newFolder,required TResult Function()  bin,}) {final _that = this;
switch (_that) {
case DropInFolder():
return folder(_that.id,_that.name);case DropInNewFolder():
return newFolder();case DropInBin():
return bin();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? id,  String name)?  folder,TResult? Function()?  newFolder,TResult? Function()?  bin,}) {final _that = this;
switch (_that) {
case DropInFolder() when folder != null:
return folder(_that.id,_that.name);case DropInNewFolder() when newFolder != null:
return newFolder();case DropInBin() when bin != null:
return bin();case _:
  return null;

}
}

}

/// @nodoc


class DropInFolder implements DropTarget {
  const DropInFolder(this.id, this.name);
  

 final  String? id;
 final  String name;

/// Create a copy of DropTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DropInFolderCopyWith<DropInFolder> get copyWith => _$DropInFolderCopyWithImpl<DropInFolder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DropInFolder&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'DropTarget.folder(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class $DropInFolderCopyWith<$Res> implements $DropTargetCopyWith<$Res> {
  factory $DropInFolderCopyWith(DropInFolder value, $Res Function(DropInFolder) _then) = _$DropInFolderCopyWithImpl;
@useResult
$Res call({
 String? id, String name
});




}
/// @nodoc
class _$DropInFolderCopyWithImpl<$Res>
    implements $DropInFolderCopyWith<$Res> {
  _$DropInFolderCopyWithImpl(this._self, this._then);

  final DropInFolder _self;
  final $Res Function(DropInFolder) _then;

/// Create a copy of DropTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = null,}) {
  return _then(DropInFolder(
freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DropInNewFolder implements DropTarget {
  const DropInNewFolder();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DropInNewFolder);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DropTarget.newFolder()';
}


}




/// @nodoc


class DropInBin implements DropTarget {
  const DropInBin();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DropInBin);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DropTarget.bin()';
}


}




/// @nodoc
mixin _$LibraryDragState {

 List<ScanDocument> get documents; ScanDocument get lead; Offset get position; DropTarget? get over;
/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryDragStateCopyWith<LibraryDragState> get copyWith => _$LibraryDragStateCopyWithImpl<LibraryDragState>(this as LibraryDragState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryDragState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryDragState&&const DeepCollectionEquality().equals(other.documents, _this.documents)&&(identical(other.lead, _this.lead) || other.lead == _this.lead)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.over, _this.over) || other.over == _this.over));
}


@override
int get hashCode {
  final _this = this as LibraryDragState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.documents),_this.lead,_this.position,_this.over);
}

@override
String toString() {
  final _this = this as LibraryDragState;
  return 'LibraryDragState(documents: ${_this.documents}, lead: ${_this.lead}, position: ${_this.position}, over: ${_this.over})';
}


}

/// @nodoc
abstract mixin class $LibraryDragStateCopyWith<$Res>  {
  factory $LibraryDragStateCopyWith(LibraryDragState value, $Res Function(LibraryDragState) _then) = _$LibraryDragStateCopyWithImpl;
@useResult
$Res call({
 List<ScanDocument> documents, ScanDocument lead, Offset position, DropTarget? over
});


$ScanDocumentCopyWith<$Res> get lead;$DropTargetCopyWith<$Res>? get over;

}
/// @nodoc
class _$LibraryDragStateCopyWithImpl<$Res>
    implements $LibraryDragStateCopyWith<$Res> {
  _$LibraryDragStateCopyWithImpl(this._self, this._then);

  final LibraryDragState _self;
  final $Res Function(LibraryDragState) _then;

/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documents = null,Object? lead = null,Object? position = null,Object? over = freezed,}) {
  return _then(LibraryDragState(
documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<ScanDocument>,lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as ScanDocument,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Offset,over: freezed == over ? _self.over : over // ignore: cast_nullable_to_non_nullable
as DropTarget?,
  ));
}
/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanDocumentCopyWith<$Res> get lead {
  
  return $ScanDocumentCopyWith<$Res>(_self.lead, (value) {
    return _then(_self.copyWith(lead: value));
  });
}/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DropTargetCopyWith<$Res>? get over {
    if (_self.over == null) {
    return null;
  }

  return $DropTargetCopyWith<$Res>(_self.over!, (value) {
    return _then(_self.copyWith(over: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryDragState].
extension LibraryDragStatePatterns on LibraryDragState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryDragState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryDragState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryDragState value)  $default,){
final _that = this;
switch (_that) {
case _LibraryDragState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryDragState value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryDragState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ScanDocument> documents,  ScanDocument lead,  Offset position,  DropTarget? over)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryDragState() when $default != null:
return $default(_that.documents,_that.lead,_that.position,_that.over);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ScanDocument> documents,  ScanDocument lead,  Offset position,  DropTarget? over)  $default,) {final _that = this;
switch (_that) {
case _LibraryDragState():
return $default(_that.documents,_that.lead,_that.position,_that.over);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ScanDocument> documents,  ScanDocument lead,  Offset position,  DropTarget? over)?  $default,) {final _that = this;
switch (_that) {
case _LibraryDragState() when $default != null:
return $default(_that.documents,_that.lead,_that.position,_that.over);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryDragState extends LibraryDragState {
  const _LibraryDragState({required  List<ScanDocument> documents, required this.lead, required this.position, this.over}): _documents = documents,super._();
  

 final  List<ScanDocument> _documents;
@override List<ScanDocument> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

@override final  ScanDocument lead;
@override final  Offset position;
@override final  DropTarget? over;

/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryDragStateCopyWith<_LibraryDragState> get copyWith => __$LibraryDragStateCopyWithImpl<_LibraryDragState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryDragState&&const DeepCollectionEquality().equals(other.documents, _documents)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.position, position) || other.position == position)&&(identical(other.over, over) || other.over == over));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_documents),lead,position,over);
}

@override
String toString() {
    return 'LibraryDragState(documents: $documents, lead: $lead, position: $position, over: $over)';
}


}

/// @nodoc
abstract mixin class _$LibraryDragStateCopyWith<$Res> implements $LibraryDragStateCopyWith<$Res> {
  factory _$LibraryDragStateCopyWith(_LibraryDragState value, $Res Function(_LibraryDragState) _then) = __$LibraryDragStateCopyWithImpl;
@override @useResult
$Res call({
 List<ScanDocument> documents, ScanDocument lead, Offset position, DropTarget? over
});


@override $ScanDocumentCopyWith<$Res> get lead;@override $DropTargetCopyWith<$Res>? get over;

}
/// @nodoc
class __$LibraryDragStateCopyWithImpl<$Res>
    implements _$LibraryDragStateCopyWith<$Res> {
  __$LibraryDragStateCopyWithImpl(this._self, this._then);

  final _LibraryDragState _self;
  final $Res Function(_LibraryDragState) _then;

/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documents = null,Object? lead = null,Object? position = null,Object? over = freezed,}) {
  return _then(_LibraryDragState(
documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<ScanDocument>,lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as ScanDocument,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Offset,over: freezed == over ? _self.over : over // ignore: cast_nullable_to_non_nullable
as DropTarget?,
  ));
}

/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanDocumentCopyWith<$Res> get lead {
  
  return $ScanDocumentCopyWith<$Res>(_self.lead, (value) {
    return _then(_self.copyWith(lead: value));
  });
}/// Create a copy of LibraryDragState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DropTargetCopyWith<$Res>? get over {
    if (_self.over == null) {
    return null;
  }

  return $DropTargetCopyWith<$Res>(_self.over!, (value) {
    return _then(_self.copyWith(over: value));
  });
}
}

// dart format on
