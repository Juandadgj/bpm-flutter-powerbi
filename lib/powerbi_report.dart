// Archivo: lib/powerbi_report.dart

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

// Esta biblioteca solo se cargará en la web, pero el compilador
// no dará error gracias a la guarda `if (kIsWeb)`.
import 'dart:html' as html;

// Importa el paquete de Windows
import 'package:webview_windows/webview_windows.dart';

class PowerBiReportScreen extends StatefulWidget {
  const PowerBiReportScreen({super.key});

  @override
  State<PowerBiReportScreen> createState() => _PowerBiReportScreenState();
}

class _PowerBiReportScreenState extends State<PowerBiReportScreen> {
  final String powerBiUrl =
      'https://app.powerbi.com/view?r=eyJrIjoiYzg5ZWUwNmMtN2YxYy00ZWQwLTk1NzYtZmNlOTQwODdjY2U0IiwidCI6IjRkZDEzM2ZkLWNhMmEtNDA5OC1hZTkxLTBlYWEwYzU4MjNiOCIsImMiOjR9';

  // Controlador solo para Windows
  final WebviewController _windowsController = WebviewController();
  bool _isWindowsWebViewReady = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && Platform.isWindows) {
      _initWindowsWebView();
    }
  }

  Future<void> _initWindowsWebView() async {
    try {
      await _windowsController.initialize();
      await _windowsController.loadUrl(powerBiUrl);
      if (mounted) setState(() => _isWindowsWebViewReady = true);
    } catch (e) {
      print('Error inicializando WebView en Windows: $e');
    }
  }

  @override
  void dispose() {
    if (!kIsWeb && Platform.isWindows) _windowsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de Power BI')),
      body: _buildPlatformSpecificWebView(),
    );
  }

  Widget _buildPlatformSpecificWebView() {
    if (kIsWeb) {
      // --- IMPLEMENTACIÓN PARA WEB (MODERNA Y LIMPIA) ---
      return HtmlElementView.fromTagName(
        tagName: 'iframe',
        onElementCreated: (Object element) {
          final html.IFrameElement iframe = element as html.IFrameElement;
          iframe.src = powerBiUrl;
          iframe.style.border = 'none';
          iframe.style.width = '100%';
          iframe.style.height = '100%';
        },
      );
    } else if (Platform.isWindows) {
      // --- IMPLEMENTACIÓN PARA WINDOWS ---
      if (!_isWindowsWebViewReady) {
        return const Center(child: CircularProgressIndicator());
      }
      return Webview(_windowsController);
    } else {
      // --- MENSAJE PARA OTRAS PLATAFORMAS ---
      return Center(
        child: Text('Plataforma no soportada: ${Platform.operatingSystem}'),
      );
    }
  }
}
