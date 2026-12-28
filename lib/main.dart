import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

const String kAppUrl = 'https://entreprise.goriya.net/auth/signin';

WebViewEnvironment? webViewEnvironment;
String? webViewStartupError;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows) {
    // Par défaut, WebView2 écrit son cache à côté de l'exécutable, ce qui est
    // interdit dans Program Files : on le place dans le profil de l'utilisateur.
    try {
      webViewEnvironment = await WebViewEnvironment.create(
        settings: WebViewEnvironmentSettings(
          userDataFolder: '${Platform.environment['LOCALAPPDATA']}\\Goriya SaaS\\WebView2',
        ),
      );
    } catch (e) {
      webViewStartupError = e.toString();
    }
  }
  runApp(const GoriyaSaasApp());
}

class GoriyaSaasApp extends StatelessWidget {
  const GoriyaSaasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goriya SaaS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), useMaterial3: true),
      home: const WebViewScreen(),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _controller;
  bool _loading = true;
  String? _error = webViewStartupError;

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (_controller != null) {
      await _controller!.loadUrl(urlRequest: URLRequest(url: WebUri(kAppUrl)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            InAppWebView(
              webViewEnvironment: webViewEnvironment,
              initialUrlRequest: URLRequest(url: WebUri(kAppUrl)),
              initialSettings: InAppWebViewSettings(
                transparentBackground: true,
                isInspectable: false,
                javaScriptCanOpenWindowsAutomatically: true,
                supportMultipleWindows: false,
              ),
              onWebViewCreated: (controller) => _controller = controller,
              onLoadStop: (controller, url) {
                if (mounted) setState(() => _loading = false);
              },
              onReceivedError: (controller, request, error) {
                if (mounted && request.isForMainFrame == true) {
                  setState(() {
                    _loading = false;
                    _error = error.description;
                  });
                }
              },
            ),
            if (_error != null)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Erreur de chargement du webview :\n$_error', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _reload, child: const Text('Réessayer')),
                  ],
                ),
              )
            else if (_loading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
