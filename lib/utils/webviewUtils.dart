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
      // appBar: CustomAppBarHeader(
      //     // isBottomMenu: widget.isBottomMenu,
      //     ),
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


import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:who_we/utils/appbarUtils.dart';

class WebViewLoader extends StatefulWidget {
  final String loadUrl;
  final bool isBottomMenu;

  const WebViewLoader({super.key, required this.loadUrl, required this.isBottomMenu});

  @override
  State<WebViewLoader> createState() => _WebViewLoaderState();
}

class _WebViewLoaderState extends State<WebViewLoader> {
  InAppWebViewController? _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    requestPermissions(); // Request permissions at startup
  }

  Future<void> requestPermissions() async {
    await [
      Permission.storage,
      Permission.camera,
      Permission.photos,
    ].request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
         appBar: CustomAppBarHeader(
          // isBottomMenu: widget.isBottomMenu,
          ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri(widget.loadUrl)),
            initialOptions: InAppWebViewGroupOptions(
              crossPlatform: InAppWebViewOptions(
                javaScriptEnabled: true,
                transparentBackground: true,
                useShouldOverrideUrlLoading: true,
                useOnLoadResource: true,
              ),
              android: AndroidInAppWebViewOptions(
                useHybridComposition: true,
              ),
              ios: IOSInAppWebViewOptions(
                allowsInlineMediaPlayback: true,
                allowsBackForwardNavigationGestures: true,
              ),
            ),
            onWebViewCreated: (controller) {
              _controller = controller;

              // Add JavaScript handler (equivalent to addJavaScriptChannel)
              controller.addJavaScriptHandler(
                handlerName: 'Toaster',
                callback: (args) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(args.isNotEmpty ? args[0].toString() : 'Message received')),
                  );
                },
              );
            },
            onLoadStart: (controller, url) {
              debugPrint('Page started loading: $url');
              setState(() {
                _isLoading = true;
              });
            },
            onLoadStop: (controller, url) {
              debugPrint('Page finished loading: $url');
              setState(() {
                _isLoading = false;
              });
            },
            onProgressChanged: (controller, progress) {
              debugPrint('WebView is loading (progress: $progress%)');
            },
            onLoadError: (controller, url, code, message) {
              debugPrint('''
WebView Error:
  code: $code
  message: $message
  url: $url
              ''');
            },
            onLoadHttpError: (controller, url, statusCode, description) {
              debugPrint('''
HTTP Error:
  statusCode: $statusCode
  description: $description
  url: $url
              ''');
            },
            // Handle file uploads
            androidOnPermissionRequest: (controller, origin, resources) async {
              return PermissionRequestResponse(
                resources: resources,
                action: PermissionRequestResponseAction.GRANT,
              );
            },
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
      floatingActionButton: favoriteButton(),
    );
  }

  Widget favoriteButton() {
    return FloatingActionButton(
      onPressed: () async {
        final url = await _controller?.getUrl();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Favorited ${url?.toString() ?? 'unknown'}')),
          );
        }
      },
      child: const Icon(Icons.favorite),
    );
  }
}

class NavigationControls extends StatelessWidget {
  const NavigationControls({super.key, this.webViewController});

  final InAppWebViewController? webViewController;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () async {
            if (await webViewController?.canGoBack() ?? false) {
              await webViewController?.goBack();
            } else {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No back history item')),
                );
              }
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () async {
            if (await webViewController?.canGoForward() ?? false) {
              await webViewController?.goForward();
            } else {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No forward history item')),
                );
              }
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.replay),
          onPressed: () => webViewController?.reload(),
        ),
      ],
    );
  }
}