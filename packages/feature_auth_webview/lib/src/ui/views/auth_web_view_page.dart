import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Owns its `WebViewController`: it only shows the page at [uri], so there is
/// nothing for a store to keep.
class AuthWebViewPage extends StatefulWidget {
  const AuthWebViewPage({super.key, required this.uri});

  final Uri uri;

  @override
  State<AuthWebViewPage> createState() => _AuthWebViewPageState();
}

class _AuthWebViewPageState extends State<AuthWebViewPage> {
  final controller = WebViewController();

  @override
  void initState() {
    super.initState();
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(widget.uri);
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: controller);
  }
}
