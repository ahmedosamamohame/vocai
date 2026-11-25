import 'strings/ask_strings.dart';
import 'strings/auth_strings.dart';
import 'strings/common_strings.dart';
import 'strings/connect_strings.dart';
import 'strings/entities_strings.dart';
import 'strings/feedback_strings.dart';
import 'strings/home_strings.dart';
import 'strings/problems_strings.dart';
import 'strings/stats_strings.dart';
import 'strings/team_strings.dart';
import 'strings/ticket_strings.dart';
import 'strings/tools_strings.dart';

class AppStrings {
  static const _translations = <Map<String, Map<String, String>>>[
    commonStrings,
    authStrings,
    homeStrings,
    feedbackStrings,
    statsStrings,
    problemsStrings,
    askStrings,
    connectStrings,
    entitiesStrings,
    teamStrings,
    ticketStrings,
    toolsStrings,
  ];

  static final Map<String, Map<String, String>> _all = {
    for (final group in _translations) ...group,
  };

  static String t(String lang, String key) =>
      _all[key]?[lang] ?? _all[key]?['en'] ?? key;
}
