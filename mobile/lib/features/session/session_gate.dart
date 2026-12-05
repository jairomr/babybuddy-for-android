import 'dart:async';
import 'dart:developer' as developer;
import '../home_widgets/home_widgets.dart';
import '../../l10n/language_select.dart';
import 'package:flutter/material.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/api_care_store.dart';
import '../care/care_screen.dart';
import 'session_storage.dart';
import 'app_pairing.dart';
import 'app_pairing_screen.dart';
import '../reminders/reminder_service.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({
    super.key,
    required this.theme,
    required this.onTheme,
    required this.onLocale,
    this.storage = const SessionStorage(),
    this.apiFactory = BabyBuddyApi.new,
  });
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onTheme;
  final ValueChanged<Locale?> onLocale;
  final SessionStorage storage;
  final BabyBuddyApi Function(String) apiFactory;
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> with WidgetsBindingObserver {
  final address = TextEditingController();
  final user = TextEditingController();
  final password = TextEditingController();
  final formKey = GlobalKey<FormState>();
  ApiCareStore? store;
  BabyBuddyApi? api;
  Timer? languageTimer;
  bool languageRead = false;
  bool languageWrite = false;
  int languageRevision = 0;
  Locale? confirmedLanguage;
  bool busy = true;
  bool obscure = true;
  Object? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    languageTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(syncLanguage());
      }
    });
    restore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(syncLanguage());
  }

  Future<void> syncLanguage({bool connecting = false}) async {
    final client = api;
    if (client == null ||
        (!connecting && store == null) ||
        languageRead ||
        languageWrite) {
      return;
    }
    languageRead = true;
    final revision = languageRevision;
    try {
      final locale = localeForPlatformTag(await client.profileLanguage());
      if (!mounted ||
          api != client ||
          revision != languageRevision ||
          locale == null) {
        return;
      }
      if (confirmedLanguage == locale && !connecting) return;
      confirmedLanguage = locale;
      client.language = platformLanguageTag(locale);
      widget.onLocale(locale);
    } catch (_) {
      developer.log('profile_language_sync_failed', name: 'app.localization');
    } finally {
      languageRead = false;
    }
  }

  Future<void> changeLanguage(Locale? locale) async {
    final client = api;
    if (locale == null || client == null || languageWrite) return;
    languageRevision++;
    languageWrite = true;
    try {
      await client.saveProfileLanguage(platformLanguageTag(locale));
      if (!mounted || api != client) return;
      confirmedLanguage = locale;
      client.language = platformLanguageTag(locale);
      widget.onLocale(locale);
      unawaited(store?.reload());
    } catch (error) {
      if (!mounted || api != client) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorMessage(error, AppLocalizations.of(context)!)),
        ),
      );
    } finally {
      languageWrite = false;
    }
  }

  Future<void> restore() async {
    try {
      final config = await widget.storage.read('server');
      address.text = config?['address'] as String? ?? '';
      final saved = await widget.storage.read('session');
      if (saved != null) {
        address.text = saved['address'] as String;
        api = widget.apiFactory(address.text)..importSession(saved);
        if (mounted) {
          api!.language = platformLanguageTag(Localizations.localeOf(context));
        }
        try {
          if (await api!.session()) {
            await connect();
          } else {
            await widget.storage.delete('session');
            await ReminderService.clear();
          }
        } on ApiException catch (failure) {
          if ((failure.status == 0 || failure.status >= 500) &&
              api!.userId != null &&
              api!.offlineSyncVersion >= 1) {
            await api!.enableOffline(disconnected: true);
            await connect();
          } else {
            if ([401, 403].contains(failure.status) && api!.userId != null) {
              await api!.enableOffline();
              final local = api!.offline;
              if (local != null) {
                local.authenticationRequired = true;
                await local.rememberAuthentication();
              }
            }
            rethrow;
          }
        }
      } else {
        await ReminderService.clear();
      }
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> connect() async {
    await api!.enableOffline();
    await syncLanguage(connecting: true);
    final next = ApiCareStore(api!, storage: widget.storage);
    try {
      await next.initialize();
      await widget.storage.write('session', api!.exportSession());
      await widget.storage.write('server', {'address': api!.base.toString()});
    } catch (_) {
      next.dispose();
      rethrow;
    }
    if (!mounted) {
      next.dispose();
      return;
    }
    store?.dispose();
    setState(() => store = next);
    unawaited(next.prepareOffline());
  }

  Future<void> login() async {
    if (busy || !formKey.currentState!.validate()) return;
    final language = platformLanguageTag(Localizations.localeOf(context));
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ReminderService.clear();
      api?.close();
      api = widget.apiFactory(address.text)..language = language;
      await api!.login(user.text, password.text);
      password.clear();
      await connect();
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    final local = api?.offline;
    if (local != null && local.pending.isNotEmpty) {
      final l = AppLocalizations.of(context)!;
      final keep = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.offlinePending),
          content: Text(l.offlineLogoutHint),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.signOut),
            ),
          ],
        ),
      );
      if (keep != true) return;
    }
    languageRevision++;
    confirmedLanguage = null;
    await store?.persistDrafts();
    await HomeWidgets.clear();
    await ReminderService.clear();
    // Local logout remains possible when the server is unavailable.
    try {
      await api?.logout();
    } on ApiException {
      /* drop local credentials */
    }
    await widget.storage.delete('session');
    api?.close();
    api = null;
    if (!mounted) return;
    final old = store;
    setState(() {
      store = null;
      error = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
  }

  Future<void> pair(AppPairing pairing) async {
    final language = platformLanguageTag(Localizations.localeOf(context));
    await ReminderService.clear();
    api?.close();
    api = widget.apiFactory(pairing.address)..language = language;
    try {
      await api!.pair(pairing.key, ingressCookie: pairing.ingressCookie);
      await connect();
      address.text = pairing.address;
      password.clear();
    } catch (_) {
      api?.close();
      api = null;
      rethrow;
    }
  }

  @override
  void dispose() {
    languageTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    address.dispose();
    user.dispose();
    password.dispose();
    store?.dispose();
    api?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    api?.language = platformLanguageTag(Localizations.localeOf(context));
    if (store != null) {
      return CareScreen(
        store: store!,
        theme: widget.theme,
        onTheme: widget.onTheme,
        onLocale: changeLanguage,
        onLogout: logout,
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.favorite_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'babybuddy.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(l.loginHint, textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      LanguageSelect(onChanged: widget.onLocale),
                      const SizedBox(height: 24),
                      TextFormField(
                        key: const Key('server-address'),
                        controller: address,
                        enabled: !busy,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l.serverAddress,
                          hintText: 'https://babybuddy.example.org',
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return l.requiredField;
                          }
                          try {
                            BabyBuddyApi.normalizeAddress(value!);
                            return null;
                          } catch (_) {
                            return l.invalidAddress;
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('username'),
                        controller: user,
                        enabled: !busy,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.username],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(labelText: l.username),
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? l.requiredField : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('password'),
                        controller: password,
                        enabled: !busy,
                        obscureText: obscure,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => login(),
                        decoration: InputDecoration(
                          labelText: l.password,
                          suffixIcon: IconButton(
                            tooltip: l.showPassword,
                            onPressed: () => setState(() => obscure = !obscure),
                            icon: Icon(
                              obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) =>
                            (v ?? '').isEmpty ? l.requiredField : null,
                      ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            apiErrorMessage(error!, l),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: busy ? null : login,
                        child: Text(busy ? l.connecting : l.signIn),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => AppPairingScreen(
                                    initialAddress: address.text,
                                    onConnect: pair,
                                  ),
                                ),
                              ),
                        icon: const Icon(Icons.qr_code),
                        label: Text(l.connectWithToken),
                      ),
                      if (busy)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: LinearProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
