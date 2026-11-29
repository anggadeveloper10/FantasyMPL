import 'package:shared_preferences/shared_preferences.dart';

class ProfilePreferences {
  ProfilePreferences._();

  static const newsNotificationsKey = 'profile.notifications.news';
  static const matchNotificationsKey = 'profile.notifications.matches';
  static const fantasyNotificationsKey = 'profile.notifications.fantasy';
  static const favoriteTeamsKey = 'profile.favorite_team_ids';

  static Future<List<String>> getFavoriteTeamIds() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(favoriteTeamsKey) ?? const [];
  }

  static Future<void> setFavoriteTeamIds(Iterable<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(favoriteTeamsKey, ids.toList());
  }
}
