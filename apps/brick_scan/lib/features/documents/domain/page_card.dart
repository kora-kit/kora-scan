import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'page_card.freezed.dart';

@freezed
abstract class PageCard with _$PageCard {
  const factory({required PageSize paper, CardBack? back}) = _PageCard;
}

@freezed
abstract class CardBack with _$CardBack {
  const factory({
    required int width,
    required int height,
    required PageCorners? corners,
  }) = _CardBack;
}
