import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

enum AppCategory { shortVideo, social, messaging, entertainment, games, other }

extension AppCategoryX on AppCategory {
  String get label => switch (this) {
    AppCategory.shortVideo => 'Short video',
    AppCategory.social => 'Social',
    AppCategory.messaging => 'Messaging',
    AppCategory.entertainment => 'Entertainment',
    AppCategory.games => 'Games',
    AppCategory.other => 'Other',
  };

  Color get color => switch (this) {
    AppCategory.shortVideo => const Color(0xFFFF6B6B),
    AppCategory.social => const Color(0xFFFFB84D),
    AppCategory.messaging => const Color(0xFF2EE59D),
    AppCategory.entertainment => const Color(0xFFA78BFA),
    AppCategory.games => const Color(0xFF5C9DFF),
    AppCategory.other => const Color(0xFF5E6878),
  };
}

/// Brand identity for a known app: name, Font Awesome brand glyph, brand colour.
class Brand {
  const Brand(
    this.name,
    this.icon,
    this.color,
    this.category, {
    this.mbPerMin = 1,
    this.shortVideo = false,
  });
  final String name;
  final FaIconData icon;
  final Color color;
  final AppCategory category;

  /// Rough mobile-data burn per minute of use (used for the money/data estimate).
  final double mbPerMin;

  /// True if the app has a swipe-feed (Reels / Shorts / For You) we can count scrolls for.
  final bool shortVideo;
}

/// Known social / distraction apps by Android package name.
/// Real icons are read from the phone when installed; these glyphs are the
/// fallback (and the icons used for the "flagged apps" picker and previews).
const Map<String, Brand> kBrands = {
  'com.zhiliaoapp.musically': Brand(
    'TikTok',
    FontAwesomeIcons.tiktok,
    Color(0xFF25F4EE),
    AppCategory.shortVideo,
    mbPerMin: 7,
    shortVideo: true,
  ),
  'com.ss.android.ugc.trill': Brand(
    'TikTok',
    FontAwesomeIcons.tiktok,
    Color(0xFF25F4EE),
    AppCategory.shortVideo,
    mbPerMin: 7,
    shortVideo: true,
  ),
  'com.instagram.android': Brand(
    'Instagram',
    FontAwesomeIcons.instagram,
    Color(0xFFE1306C),
    AppCategory.social,
    mbPerMin: 5,
    shortVideo: true,
  ),
  'com.instagram.barcelona': Brand(
    'Threads',
    FontAwesomeIcons.threads,
    Color(0xFFE6ECF5),
    AppCategory.social,
    mbPerMin: 2,
  ),
  'com.google.android.youtube': Brand(
    'YouTube',
    FontAwesomeIcons.youtube,
    Color(0xFFFF0033),
    AppCategory.shortVideo,
    mbPerMin: 10,
    shortVideo: true,
  ),
  'com.facebook.katana': Brand(
    'Facebook',
    FontAwesomeIcons.facebook,
    Color(0xFF1877F2),
    AppCategory.social,
    mbPerMin: 4,
    shortVideo: true,
  ),
  'com.facebook.lite': Brand(
    'Facebook Lite',
    FontAwesomeIcons.facebook,
    Color(0xFF1877F2),
    AppCategory.social,
    mbPerMin: 2,
    shortVideo: true,
  ),
  'com.facebook.orca': Brand(
    'Messenger',
    FontAwesomeIcons.facebookMessenger,
    Color(0xFF0A84FF),
    AppCategory.messaging,
    mbPerMin: 0.5,
  ),
  'com.whatsapp': Brand(
    'WhatsApp',
    FontAwesomeIcons.whatsapp,
    Color(0xFF25D366),
    AppCategory.messaging,
    mbPerMin: 0.5,
  ),
  'com.whatsapp.w4b': Brand(
    'WhatsApp Business',
    FontAwesomeIcons.whatsapp,
    Color(0xFF25D366),
    AppCategory.messaging,
    mbPerMin: 0.5,
  ),
  'com.snapchat.android': Brand(
    'Snapchat',
    FontAwesomeIcons.snapchat,
    Color(0xFFFFFC00),
    AppCategory.social,
    mbPerMin: 6,
    shortVideo: true,
  ),
  'com.twitter.android': Brand(
    'X',
    FontAwesomeIcons.xTwitter,
    Color(0xFFE6ECF5),
    AppCategory.social,
    mbPerMin: 3,
    shortVideo: true,
  ),
  'com.reddit.frontpage': Brand(
    'Reddit',
    FontAwesomeIcons.reddit,
    Color(0xFFFF4500),
    AppCategory.social,
    mbPerMin: 3,
  ),
  'com.pinterest': Brand(
    'Pinterest',
    FontAwesomeIcons.pinterest,
    Color(0xFFE60023),
    AppCategory.social,
    mbPerMin: 4,
  ),
  'org.telegram.messenger': Brand(
    'Telegram',
    FontAwesomeIcons.telegram,
    Color(0xFF29A9EB),
    AppCategory.messaging,
    mbPerMin: 1,
  ),
  'com.discord': Brand(
    'Discord',
    FontAwesomeIcons.discord,
    Color(0xFF5865F2),
    AppCategory.messaging,
    mbPerMin: 1.5,
  ),
  'com.linkedin.android': Brand(
    'LinkedIn',
    FontAwesomeIcons.linkedin,
    Color(0xFF0A66C2),
    AppCategory.social,
    mbPerMin: 2,
  ),
  'com.viber.voip': Brand(
    'Viber',
    FontAwesomeIcons.viber,
    Color(0xFF7360F2),
    AppCategory.messaging,
    mbPerMin: 0.5,
  ),
  'com.imo.android.imoim': Brand(
    'imo',
    FontAwesomeIcons.message,
    Color(0xFF00B4FF),
    AppCategory.messaging,
    mbPerMin: 1,
  ),
  'com.tumblr': Brand(
    'Tumblr',
    FontAwesomeIcons.tumblr,
    Color(0xFF36465D),
    AppCategory.social,
    mbPerMin: 3,
  ),
  'com.spotify.music': Brand(
    'Spotify',
    FontAwesomeIcons.spotify,
    Color(0xFF1DB954),
    AppCategory.entertainment,
    mbPerMin: 1,
  ),
  'com.netflix.mediaclient': Brand(
    'Netflix',
    FontAwesomeIcons.film,
    Color(0xFFE50914),
    AppCategory.entertainment,
    mbPerMin: 15,
  ),
  'tv.twitch.android.app': Brand(
    'Twitch',
    FontAwesomeIcons.twitch,
    Color(0xFF9146FF),
    AppCategory.entertainment,
    mbPerMin: 10,
  ),
  'com.android.chrome': Brand(
    'Chrome',
    FontAwesomeIcons.chrome,
    Color(0xFF4285F4),
    AppCategory.other,
    mbPerMin: 2,
  ),
};

/// Apps pre-selected as "flagged" (doom-scroll) apps until the user edits the list.
const List<String> kDefaultFlagged = [
  'com.zhiliaoapp.musically',
  'com.ss.android.ugc.trill',
  'com.instagram.android',
  'com.instagram.barcelona',
  'com.google.android.youtube',
  'com.facebook.katana',
  'com.facebook.lite',
  'com.snapchat.android',
  'com.twitter.android',
  'com.reddit.frontpage',
  'com.pinterest',
  'com.tumblr',
];

/// Apps offered in onboarding / sample data / "biggest time drain" chips.
const List<String> kSocialShowcase = [
  'com.zhiliaoapp.musically',
  'com.instagram.android',
  'com.google.android.youtube',
  'com.facebook.katana',
  'com.whatsapp',
  'com.snapchat.android',
  'com.twitter.android',
  'com.reddit.frontpage',
  'org.telegram.messenger',
  'com.discord',
  'com.pinterest',
  'com.linkedin.android',
];

Brand? brandOf(String pkg) => kBrands[pkg];

/// Brand name, or a readable fallback derived from the package id.
String fallbackName(String pkg) {
  final b = kBrands[pkg];
  if (b != null) return b.name;
  final parts = pkg.split('.');
  var last = parts.last;
  if (last == 'android' && parts.length > 1) last = parts[parts.length - 2];
  return last.isEmpty ? pkg : last[0].toUpperCase() + last.substring(1);
}

AppCategory categoryOf(String pkg) =>
    kBrands[pkg]?.category ?? AppCategory.other;
double mbPerMinOf(String pkg) => kBrands[pkg]?.mbPerMin ?? 1.0;
