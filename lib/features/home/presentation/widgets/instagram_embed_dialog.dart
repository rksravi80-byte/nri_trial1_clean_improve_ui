import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class InstagramEmbedDialog extends StatefulWidget {
  final String url;

  const InstagramEmbedDialog({super.key, required this.url});

  @override
  State<InstagramEmbedDialog> createState() => _InstagramEmbedDialogState();
}

class _InstagramEmbedDialogState extends State<InstagramEmbedDialog> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // Initialize WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {},
          onPageFinished: (String url) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          },
          onWebResourceError: (WebResourceError error) {},
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: double.infinity,
          height: 600, // Fixed height for the reel/post
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),

              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(color: Colors.pink),
                ),

              // Close button
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
