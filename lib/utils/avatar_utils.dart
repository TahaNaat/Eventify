class AvatarUtils {
  /// Get a safe avatar URL that works with Flutter's Image.network
  static String getSafeAvatarUrl(String? avatarUrl, String username) {
    if (avatarUrl == null || avatarUrl.isEmpty) {
      return getFallbackAvatarUrl(username);
    }

    // If it's a Dicebear SVG URL, convert to PNG
    if (avatarUrl.contains('dicebear.com') && avatarUrl.contains('.svg')) {
      return avatarUrl.replaceAll('.svg', '.png');
    }

    // If it's already a PNG or other supported format, return as is
    if (avatarUrl.contains('.png') ||
        avatarUrl.contains('.jpg') ||
        avatarUrl.contains('.jpeg')) {
      return avatarUrl;
    }

    // For any other format, use fallback
    return getFallbackAvatarUrl(username);
  }

  /// Get a fallback avatar URL using UI Avatars
  static String getFallbackAvatarUrl(String username) {
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(username)}&background=7c3aed&color=ffffff&size=200&format=png';
  }

  /// Check if an avatar URL is likely to cause decode errors
  static bool isProblematicAvatarUrl(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return true;

    // SVG files are problematic
    if (avatarUrl.contains('.svg')) return true;

    // Some other formats might be problematic
    if (avatarUrl.contains('.gif') || avatarUrl.contains('.webp')) return true;

    return false;
  }
}
