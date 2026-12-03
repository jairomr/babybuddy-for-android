import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/babybuddy_api.dart';
import '../../l10n/app_localizations.dart';
import 'app_pairing.dart';
import 'qr_scanner_screen.dart';

typedef ScanCode = Future<String?> Function(BuildContext context);

String pairingErrorMessage(Object error, AppLocalizations l) {
  if (error is InvalidPairingCode ||
      error is ApiException && error.status == 401) {
    return l.invalidConnectionQr;
  }
  return apiErrorMessage(
    error is ApiException ? ApiException(error.status) : error,
    l,
  );
}

class AppPairingScreen extends StatefulWidget {
  const AppPairingScreen({
    super.key,
    required this.onConnect,
    this.initialAddress = '',
    this.scan = scanCode,
  });
  final Future<void> Function(AppPairing) onConnect;
  final String initialAddress;
  final ScanCode scan;
  static Future<String?> scanCode(BuildContext context) => Navigator.of(
    context,
  ).push<String>(MaterialPageRoute(builder: (_) => const QrScannerScreen()));
  @override
  State<AppPairingScreen> createState() => _AppPairingScreenState();
}

class _AppPairingScreenState extends State<AppPairingScreen> {
  late final address = TextEditingController(text: widget.initialAddress);
  final token = TextEditingController();
  String? ingress;
  Object? error;
  bool busy = false;

  Future<void> scan() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final raw = await widget.scan(context);
      if (raw == null || !mounted) return;
      final value = AppPairing.fromQr(raw);
      address.text = value.address;
      token.text = value.key;
      ingress = value.ingressCookie;
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> connect() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = AppPairing.manual(address.text, token.text);
      await widget.onConnect(AppPairing(value.address, value.key, ingress));
      token.clear();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    address.dispose();
    token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l.connectWithToken)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.connectedAppHint),
                    const SizedBox(height: 20),
                    if (defaultTargetPlatform == TargetPlatform.android) ...[
                      OutlinedButton.icon(
                        onPressed: busy ? null : scan,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: Text(l.scanConnectionQr),
                      ),
                      const SizedBox(height: 20),
                    ],
                    TextField(
                      key: const Key('pairing-address'),
                      controller: address,
                      enabled: !busy,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      onChanged: (_) => ingress = null,
                      decoration: InputDecoration(labelText: l.serverAddress),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('pairing-token'),
                      controller: token,
                      enabled: !busy,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(labelText: l.connectionToken),
                    ),
                    const SizedBox(height: 16),
                    Text(l.pairingServerHint),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          pairingErrorMessage(error!, l),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : connect,
                      child: Text(busy ? l.connecting : l.signIn),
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
    );
  }
}
