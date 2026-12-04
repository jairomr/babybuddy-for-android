import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/l10n/language_select.dart';

class ProfileApi extends BabyBuddyApi {
  ProfileApi() : super('https://example.org');
  Map<String, dynamic>? saved;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    expect(path, 'workspace/account/profile/');
    if (json != null) {
      saved = json;
      return {'ok': true};
    }
    return {
      'fields': [
        {
          'name': 'language',
          'value': 'pt-BR',
          'options': [
            {'value': 'pt-BR'},
            {'value': 'en-us'},
          ],
        },
        {'name': 'timezone', 'value': 'America/Sao_Paulo'},
        {'name': 'first_name', 'value': 'Test'},
        {'name': 'dashboard_hide_empty', 'value': false},
      ],
    };
  }
}

void main() {
  test('all platform tags round trip including Portuguese and Chinese', () {
    for (final locale in platformLanguages.keys) {
      expect(
        localeForPlatformTag(platformLanguageTag(locale).toLowerCase()),
        locale,
      );
    }
    expect(localeForPlatformTag('pt'), const Locale('pt', 'PT'));
    expect(localeForPlatformTag('unknown'), isNull);
  });
  test(
    'reads profile and saves canonical option preserving other fields',
    () async {
      final api = ProfileApi();
      expect(await api.profileLanguage(), 'pt-BR');
      await api.saveProfileLanguage('en-US');
      expect(api.saved, {
        'values': {
          'language': 'en-us',
          'timezone': 'America/Sao_Paulo',
          'first_name': 'Test',
          'dashboard_hide_empty': false,
        },
      });
      api.close();
    },
  );
}
