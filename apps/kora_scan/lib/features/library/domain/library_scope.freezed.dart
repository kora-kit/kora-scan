// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_scope.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibraryScope {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryScope);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LibraryScope()';
}


}

/// @nodoc
class $LibraryScopeCopyWith<$Res>  {
$LibraryScopeCopyWith(LibraryScope _, $Res Function(LibraryScope) __);
}


/// Adds pattern-matching-related methods to [LibraryScope].
extension LibraryScopePatterns on LibraryScope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EveryDocument value)?  every,TResult Function( NoFolder value)?  noFolder,TResult Function( InFolder value)?  folder,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EveryDocument() when every != null:
return every(_that);case NoFolder() when noFolder != null:
return noFolder(_that);case InFolder() when folder != null:
return folder(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EveryDocument value)  every,required TResult Function( NoFolder value)  noFolder,required TResult Function( InFolder value)  folder,}){
final _that = this;
switch (_that) {
case EveryDocument():
return every(_that);case NoFolder():
return noFolder(_that);case InFolder():
return folder(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EveryDocument value)?  every,TResult? Function( NoFolder value)?  noFolder,TResult? Function( InFolder value)?  folder,}){
final _that = this;
switch (_that) {
case EveryDocument() when every != null:
return every(_that);case NoFolder() when noFolder != null:
return noFolder(_that);case InFolder() when folder != null:
return folder(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  every,TResult Function()?  noFolder,TResult Function( String id)?  folder,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EveryDocument() when every != null:
return every();case NoFolder() when noFolder != null:
return noFolder();case InFolder() when folder != null:
return folder(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  every,required TResult Function()  noFolder,required TResult Function( String id)  folder,}) {final _that = this;
switch (_that) {
case EveryDocument():
return every();case NoFolder():
return noFolder();case InFolder():
return folder(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  every,TResult? Function()?  noFolder,TResult? Function( String id)?  folder,}) {final _that = this;
switch (_that) {
case EveryDocument() when every != null:
return every();case NoFolder() when noFolder != null:
return noFolder();case InFolder() when folder != null:
return folder(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class EveryDocument extends LibraryScope {
  const EveryDocument(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EveryDocument);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LibraryScope.every()';
}


}




/// @nodoc


class NoFolder extends LibraryScope {
  const NoFolder(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoFolder);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LibraryScope.noFolder()';
}


}




/// @nodoc


class InFolder extends LibraryScope {
  const InFolder(this.id): super._();
  

 final  String id;

/// Create a copy of LibraryScope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InFolderCopyWith<InFolder> get copyWith => _$InFolderCopyWithImpl<InFolder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InFolder&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'LibraryScope.folder(id: $id)';
}


}

/// @nodoc
abstract mixin class $InFolderCopyWith<$Res> implements $LibraryScopeCopyWith<$Res> {
  factory $InFolderCopyWith(InFolder value, $Res Function(InFolder) _then) = _$InFolderCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$InFolderCopyWithImpl<$Res>
    implements $InFolderCopyWith<$Res> {
  _$InFolderCopyWithImpl(this._self, this._then);

  final InFolder _self;
  final $Res Function(InFolder) _then;

/// Create a copy of LibraryScope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(InFolder(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
