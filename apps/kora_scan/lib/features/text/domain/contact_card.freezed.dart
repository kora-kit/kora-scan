// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactCard {

 String get name; String get organisation; String get jobTitle; List<String> get phones; List<String> get emails; String get web; String get address;
/// Create a copy of ContactCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactCardCopyWith<ContactCard> get copyWith => _$ContactCardCopyWithImpl<ContactCard>(this as ContactCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContactCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactCard&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.organisation, _this.organisation) || other.organisation == _this.organisation)&&(identical(other.jobTitle, _this.jobTitle) || other.jobTitle == _this.jobTitle)&&const DeepCollectionEquality().equals(other.phones, _this.phones)&&const DeepCollectionEquality().equals(other.emails, _this.emails)&&(identical(other.web, _this.web) || other.web == _this.web)&&(identical(other.address, _this.address) || other.address == _this.address));
}


@override
int get hashCode {
  final _this = this as ContactCard;
  return Object.hash(runtimeType,_this.name,_this.organisation,_this.jobTitle,const DeepCollectionEquality().hash(_this.phones),const DeepCollectionEquality().hash(_this.emails),_this.web,_this.address);
}

@override
String toString() {
  final _this = this as ContactCard;
  return 'ContactCard(name: ${_this.name}, organisation: ${_this.organisation}, jobTitle: ${_this.jobTitle}, phones: ${_this.phones}, emails: ${_this.emails}, web: ${_this.web}, address: ${_this.address})';
}


}

/// @nodoc
abstract mixin class $ContactCardCopyWith<$Res>  {
  factory $ContactCardCopyWith(ContactCard value, $Res Function(ContactCard) _then) = _$ContactCardCopyWithImpl;
@useResult
$Res call({
 String name, String organisation, String jobTitle, List<String> phones, List<String> emails, String web, String address
});




}
/// @nodoc
class _$ContactCardCopyWithImpl<$Res>
    implements $ContactCardCopyWith<$Res> {
  _$ContactCardCopyWithImpl(this._self, this._then);

  final ContactCard _self;
  final $Res Function(ContactCard) _then;

/// Create a copy of ContactCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? organisation = null,Object? jobTitle = null,Object? phones = null,Object? emails = null,Object? web = null,Object? address = null,}) {
  return _then(ContactCard(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,organisation: null == organisation ? _self.organisation : organisation // ignore: cast_nullable_to_non_nullable
as String,jobTitle: null == jobTitle ? _self.jobTitle : jobTitle // ignore: cast_nullable_to_non_nullable
as String,phones: null == phones ? _self.phones : phones // ignore: cast_nullable_to_non_nullable
as List<String>,emails: null == emails ? _self.emails : emails // ignore: cast_nullable_to_non_nullable
as List<String>,web: null == web ? _self.web : web // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactCard].
extension ContactCardPatterns on ContactCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactCard value)  $default,){
final _that = this;
switch (_that) {
case _ContactCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactCard value)?  $default,){
final _that = this;
switch (_that) {
case _ContactCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String organisation,  String jobTitle,  List<String> phones,  List<String> emails,  String web,  String address)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactCard() when $default != null:
return $default(_that.name,_that.organisation,_that.jobTitle,_that.phones,_that.emails,_that.web,_that.address);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String organisation,  String jobTitle,  List<String> phones,  List<String> emails,  String web,  String address)  $default,) {final _that = this;
switch (_that) {
case _ContactCard():
return $default(_that.name,_that.organisation,_that.jobTitle,_that.phones,_that.emails,_that.web,_that.address);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String organisation,  String jobTitle,  List<String> phones,  List<String> emails,  String web,  String address)?  $default,) {final _that = this;
switch (_that) {
case _ContactCard() when $default != null:
return $default(_that.name,_that.organisation,_that.jobTitle,_that.phones,_that.emails,_that.web,_that.address);case _:
  return null;

}
}

}

/// @nodoc


class _ContactCard implements ContactCard {
  const _ContactCard({this.name = '', this.organisation = '', this.jobTitle = '',  List<String> phones = const [],  List<String> emails = const [], this.web = '', this.address = ''}): _phones = phones,_emails = emails;
  

@override@JsonKey() final  String name;
@override@JsonKey() final  String organisation;
@override@JsonKey() final  String jobTitle;
 final  List<String> _phones;
@override@JsonKey() List<String> get phones {
  if (_phones is EqualUnmodifiableListView) return _phones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phones);
}

 final  List<String> _emails;
@override@JsonKey() List<String> get emails {
  if (_emails is EqualUnmodifiableListView) return _emails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_emails);
}

@override@JsonKey() final  String web;
@override@JsonKey() final  String address;

/// Create a copy of ContactCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactCardCopyWith<_ContactCard> get copyWith => __$ContactCardCopyWithImpl<_ContactCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactCard&&(identical(other.name, name) || other.name == name)&&(identical(other.organisation, organisation) || other.organisation == organisation)&&(identical(other.jobTitle, jobTitle) || other.jobTitle == jobTitle)&&const DeepCollectionEquality().equals(other.phones, _phones)&&const DeepCollectionEquality().equals(other.emails, _emails)&&(identical(other.web, web) || other.web == web)&&(identical(other.address, address) || other.address == address));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,organisation,jobTitle,const DeepCollectionEquality().hash(_phones),const DeepCollectionEquality().hash(_emails),web,address);
}

@override
String toString() {
    return 'ContactCard(name: $name, organisation: $organisation, jobTitle: $jobTitle, phones: $phones, emails: $emails, web: $web, address: $address)';
}


}

/// @nodoc
abstract mixin class _$ContactCardCopyWith<$Res> implements $ContactCardCopyWith<$Res> {
  factory _$ContactCardCopyWith(_ContactCard value, $Res Function(_ContactCard) _then) = __$ContactCardCopyWithImpl;
@override @useResult
$Res call({
 String name, String organisation, String jobTitle, List<String> phones, List<String> emails, String web, String address
});




}
/// @nodoc
class __$ContactCardCopyWithImpl<$Res>
    implements _$ContactCardCopyWith<$Res> {
  __$ContactCardCopyWithImpl(this._self, this._then);

  final _ContactCard _self;
  final $Res Function(_ContactCard) _then;

/// Create a copy of ContactCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? organisation = null,Object? jobTitle = null,Object? phones = null,Object? emails = null,Object? web = null,Object? address = null,}) {
  return _then(_ContactCard(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,organisation: null == organisation ? _self.organisation : organisation // ignore: cast_nullable_to_non_nullable
as String,jobTitle: null == jobTitle ? _self.jobTitle : jobTitle // ignore: cast_nullable_to_non_nullable
as String,phones: null == phones ? _self._phones : phones // ignore: cast_nullable_to_non_nullable
as List<String>,emails: null == emails ? _self._emails : emails // ignore: cast_nullable_to_non_nullable
as List<String>,web: null == web ? _self.web : web // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
