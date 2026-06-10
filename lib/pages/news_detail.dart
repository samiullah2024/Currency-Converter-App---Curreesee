import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
// foundation library safe checks provide karti hai
import 'package:flutter/foundation.dart';

class NewsDetail extends StatefulWidget {
  final String blogUrl;
  const NewsDetail({super.key, required this.blogUrl});

  @override
  State<NewsDetail> createState() => _NewsDetailState();
}

class _NewsDetailState extends State<NewsDetail> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // Standard initialization bina kisi manual platform check ke
    // Kyunke platform initialization ab hum main.dart mein kar chuke hain
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {
            debugPrint("WebView Error: ${error.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.blogUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff182D9E),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "News Detail",
          style: TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Lexend'),
        ),
      ),
      // Simple WebViewWidget
      body: WebViewWidget(controller: _controller),
    );
  }
}