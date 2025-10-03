// import 'package:flutter/material.dart';

// import 'package:webview_flutter/webview_flutter.dart';
// // #docregion platform_imports
// // Import for Android features.
// import 'package:webview_flutter_android/webview_flutter_android.dart';
// // Import for iOS features.
// import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
// import 'package:who_we/utils/appbarUtils.dart';

// class WebViewLoader extends StatefulWidget {
//   String loadUrl;
//   final bool isBottomMenu;
//   WebViewLoader({super.key, required this.loadUrl, required this.isBottomMenu});

//   @override
//   State<WebViewLoader> createState() => _WebViewLoaderState();
// }

// class _WebViewLoaderState extends State<WebViewLoader> {
//   late final WebViewController _controller;

//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();

//     // #docregion platform_features
//     late final PlatformWebViewControllerCreationParams params;
//     if (WebViewPlatform.instance is WebKitWebViewPlatform) {
//       params = WebKitWebViewControllerCreationParams(
//         allowsInlineMediaPlayback: true,
//         mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
//       );
//     } else {
//       params = const PlatformWebViewControllerCreationParams();
//     }

//     final WebViewController controller =
//         WebViewController.fromPlatformCreationParams(params);
//     // #enddocregion platform_features

//     controller
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(const Color(0x00000000))
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onProgress: (int progress) {
//             debugPrint('WebView is loading (progress : $progress%)');
//           },
//           onPageStarted: (String url) {
//             debugPrint('Page started loading: $url');
//             setState(() {
//               _isLoading = false;
//             });
//           },
//           onPageFinished: (String url) {
//             debugPrint('Page finished loading: $url');
//           },
//           onWebResourceError: (WebResourceError error) {
//             debugPrint('''
// Page resource error:
//   code: ${error.errorCode}
//   description: ${error.description}
//   errorType: ${error.errorType}
//   isForMainFrame: ${error.isForMainFrame}
//           ''');
//           },
//           // onNavigationRequest: (NavigationRequest request) {
//           //   if (request.url.startsWith('https://www.youtube.com/')) {
//           //     debugPrint('blocking navigation to ${request.url}');
//           //     return NavigationDecision.prevent;
//           //   }
//           //   debugPrint('allowing navigation to ${request.url}');
//           //   return NavigationDecision.navigate;
//           // },
//           onUrlChange: (UrlChange change) {
//             debugPrint('url change to ${change.url}');
//           },
//         ),
//       )
//       ..addJavaScriptChannel(
//         'Toaster',
//         onMessageReceived: (JavaScriptMessage message) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(message.message)),
//           );
//         },
//       )
//       ..loadRequest(Uri.parse(widget.loadUrl));

//     // #docregion platform_features
//     if (controller.platform is AndroidWebViewController) {
//       AndroidWebViewController.enableDebugging(true);
//       (controller.platform as AndroidWebViewController)
//           .setMediaPlaybackRequiresUserGesture(false);

//     }
//     // #enddocregion platform_features

//     _controller = controller;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBarHeader(
//           // isBottomMenu: widget.isBottomMenu,
//           ),
//       body: !_isLoading
//           ? WebViewWidget(controller: _controller)
//           : Center(
//               child: CircularProgressIndicator(),
//             ),
//     );
//   }

//   Widget favoriteButton() {
//     return FloatingActionButton(
//       onPressed: () async {
//         final String? url = await _controller.currentUrl();
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Favorited $url')),
//           );
//         }
//       },
//       child: const Icon(Icons.favorite),
//     );
//   }
// }

// class NavigationControls extends StatelessWidget {
//   const NavigationControls({super.key, required this.webViewController});

//   final WebViewController webViewController;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: <Widget>[
//         IconButton(
//           icon: const Icon(Icons.arrow_back_ios),
//           onPressed: () async {
//             if (await webViewController.canGoBack()) {
//               await webViewController.goBack();
//             } else {
//               if (context.mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('No back history item')),
//                 );
//               }
//             }
//           },
//         ),
//         IconButton(
//           icon: const Icon(Icons.arrow_forward_ios),
//           onPressed: () async {
//             if (await webViewController.canGoForward()) {
//               await webViewController.goForward();
//             } else {
//               if (context.mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('No forward history item')),
//                 );
//               }
//             }
//           },
//         ),
//         IconButton(
//           icon: const Icon(Icons.replay),
//           onPressed: () => webViewController.reload(),
//         ),
//       ],
//     );
//   }
// }

// // import 'package:flutter/foundation.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// // import 'package:logger/logger.dart';
// // import 'package:permission_handler/permission_handler.dart';
// // import 'package:who_we/utils/appbarUtils.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:who_we/utils/appbarUtils.dart';

class WebViewLoader extends StatefulWidget {
  final String loadUrl;
  final bool isBottomMenu;

  const WebViewLoader({
    super.key,
    required this.loadUrl,
    required this.isBottomMenu,
  });

  @override
  State<WebViewLoader> createState() => _WebViewLoaderState();
}

class _WebViewLoaderState extends State<WebViewLoader> {
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewController? _controller;
  bool _isLoading = true;
  PullToRefreshController? _pullToRefreshController;

  @override
  void initState() {
    Logger().i(widget.loadUrl);
    super.initState();
    if (widget.isBottomMenu) {
      requestPermissions(); // 👈 Only call when isBottomMenu is true
    }
    _initPullToRefresh();
  }

  Future<void> requestPermissions() async {
    await [
      Permission.storage,
      Permission.camera,
      Permission.photos,
      Permission.microphone,
    ].request();
  }

  void _initPullToRefresh() {
    _pullToRefreshController = PullToRefreshController(
      settings: PullToRefreshSettings(
        color: Colors.blue,
      ),
      onRefresh: () async {
        if (defaultTargetPlatform == TargetPlatform.android) {
          _controller?.reload();
        } else if (defaultTargetPlatform == TargetPlatform.iOS) {
          _controller?.loadUrl(
            urlRequest: URLRequest(url: await _controller?.getUrl()),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarHeader(
          // isBottomMenu: widget.isBottomMenu,
          ),
      body: Stack(
        children: [
          InAppWebView(
            key: webViewKey,
            initialUrlRequest: URLRequest(url: WebUri(widget.loadUrl)),
            initialSettings: InAppWebViewSettings(
              isInspectable: kDebugMode,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              iframeAllow: "camera; microphone",
              iframeAllowFullscreen: true,
              javaScriptEnabled: true,
              transparentBackground: true,
              useShouldOverrideUrlLoading: true,
            ),
            pullToRefreshController: _pullToRefreshController,
            onWebViewCreated: (controller) {
              _controller = controller;
              controller.addJavaScriptHandler(
                handlerName: 'Toaster',
                callback: (args) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        args.isNotEmpty
                            ? args[0].toString()
                            : 'Message received',
                      ),
                    ),
                  );
                },
              );
            },
            onLoadStart: (controller, url) {
              setState(() => _isLoading = true);
              debugPrint('Page started loading: $url');
            },
            onLoadStop: (controller, url) async {
              setState(() => _isLoading = false);
              _pullToRefreshController?.endRefreshing();
              debugPrint('Page finished loading: $url');
            },
            onProgressChanged: (controller, progress) {
              if (progress == 100) {
                _pullToRefreshController?.endRefreshing();
              }
              debugPrint('WebView is loading (progress: $progress%)');
            },
            onReceivedError: (controller, request, error) {
              _pullToRefreshController?.endRefreshing();
              debugPrint('WebView Error: ${error.description}');
            },
            onLoadHttpError: (controller, url, statusCode, description) {
              debugPrint('HTTP Error $statusCode: $description');
            },
            androidOnPermissionRequest: (controller, origin, resources) async {
              return PermissionRequestResponse(
                resources: resources,
                action: PermissionRequestResponseAction.GRANT,
              );
            },
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              var uri = navigationAction.request.url!;

              if (!["http", "https", "file", "about"].contains(uri.scheme)) {
                // Handle other schemes if needed
                return NavigationActionPolicy.CANCEL;
              }
              return NavigationActionPolicy.ALLOW;
            },
            onPermissionRequest: (controller, request) async {
              return PermissionResponse(
                resources: request.resources,
                action: PermissionResponseAction.GRANT,
              );
            },
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
      // floatingActionButton: Column(
      //   mainAxisAlignment: MainAxisAlignment.end,
      //   children: [
      //     FloatingActionButton(
      //       heroTag: 'favorite',
      //       onPressed: () async {
      //         final url = await _controller?.getUrl();
      //         if (mounted) {
      //           ScaffoldMessenger.of(context).showSnackBar(
      //             SnackBar(
      //               content: Text('Favorited ${url?.toString() ?? 'unknown'}'),
      //             ),
      //           );
      //         }
      //       },
      //       child: const Icon(Icons.favorite),
      //     ),
      //     const SizedBox(height: 16),
      //     FloatingActionButton(
      //       heroTag: 'refresh',
      //       onPressed: () => _controller?.reload(),
      //       child: const Icon(Icons.refresh),
      //     ),
      //   ],
      // ),
    );
  }
}
