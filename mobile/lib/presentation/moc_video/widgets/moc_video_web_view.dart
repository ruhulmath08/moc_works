import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moc_mobile/core/network/emulator_url.dart';
import 'package:moc_mobile/core/network/moc_web_urls.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MocVideoWebView extends StatefulWidget {
  const MocVideoWebView({
    super.key,
    required this.url,
    this.onSessionExpired,
    this.suppressLogin = false,
  });

  final String url;

  /// Called when the web app redirects to login after session expiry.
  final VoidCallback? onSessionExpired;

  /// While true, keep a loading overlay so the login page is not visible.
  final bool suppressLogin;

  @override
  State<MocVideoWebView> createState() => _MocVideoWebViewState();
}

class _MocVideoWebViewState extends State<MocVideoWebView> {
  late final WebViewController _controller;
  var _isLoading = true;
  String? _errorMessage;
  var _sessionExpiredNotified = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (_handleLoginNavigation(request.url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (url) {
            if (_handleLoginNavigation(url)) return;
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onPageFinished: (url) {
            if (_handleLoginNavigation(url)) return;
            if (!mounted) return;
            setState(() => _isLoading = false);
          },
          onUrlChange: (change) {
            final url = change.url;
            if (url != null) {
              _handleLoginNavigation(url);
            }
          },
          onWebResourceError: (error) {
            if (kDebugMode) {
              debugPrint(
                'WebView error (${error.errorCode}): ${error.description} '
                'url=${error.url}',
              );
            }
            if (!mounted || error.isForMainFrame != true) return;
            setState(() {
              _isLoading = false;
              _errorMessage = error.description;
            });
          },
        ),
      );
    _loadUrl(widget.url);
  }

  @override
  void didUpdateWidget(covariant MocVideoWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != oldWidget.url) {
      _sessionExpiredNotified = false;
      _loadUrl(widget.url);
    }
  }

  void _loadUrl(String url) {
    final loadUrl = resolveEmulatorUrl(url);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _controller.loadRequest(Uri.parse(loadUrl));
  }

  bool _handleLoginNavigation(String url) {
    if (!isMocWorksLoginUrl(url)) return false;
    if (_sessionExpiredNotified) return true;

    _sessionExpiredNotified = true;
    if (mounted) {
      setState(() => _isLoading = true);
    }
    widget.onSessionExpired?.call();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null && !widget.suppressLogin) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final showLoader = _isLoading || widget.suppressLogin;

    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (showLoader)
          const ColoredBox(
            color: Colors.white,
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
