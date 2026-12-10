const bytesPerMegabyte = 1000000;
const smallestLimitBytes = 50000;

sealed class SizeLimit {
  const new();

  static SizeLimit parse(String text) {
    final trimmed = text.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) return const NoSizeLimit();
    final megabytes = double.tryParse(trimmed);
    if (megabytes == null || !megabytes.isFinite || megabytes <= 0) {
      return const UnreadableSizeLimit();
    }
    final bytes = (megabytes * bytesPerMegabyte).floor();
    return bytes < smallestLimitBytes
        ? const TooSmallSizeLimit()
        : SizeLimitBytes(bytes);
  }
}

final class NoSizeLimit extends SizeLimit {
  const new();
}

final class SizeLimitBytes extends SizeLimit {
  const new(this.bytes);

  final int bytes;
}

final class UnreadableSizeLimit extends SizeLimit {
  const new();
}

final class TooSmallSizeLimit extends SizeLimit {
  const new();
}
