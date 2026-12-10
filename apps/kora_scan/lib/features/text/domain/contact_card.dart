import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_card.freezed.dart';

@freezed
abstract class ContactCard with _$ContactCard {
  const factory({
    @Default('') String name,
    @Default('') String organisation,
    @Default('') String jobTitle,
    @Default([]) List<String> phones,
    @Default([]) List<String> emails,
    @Default('') String web,
    @Default('') String address,
  }) = _ContactCard;
}

typedef TitleIdeas = ({List<String> headings, DateTime? date});
