import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

class PayPalPaymentScreen extends StatefulWidget {
  final double amount;
  final String currency;

  const PayPalPaymentScreen({
    super.key,
    required this.amount,
    this.currency = "USD",
  });

  @override
  State<PayPalPaymentScreen> createState() => _PayPalPaymentScreenState();
}

class _PayPalPaymentScreenState extends State<PayPalPaymentScreen> {
  final String clientId = "ATq7tmkHtIFQWmlV_-LlQRttZYUq7XQVrUBlYOu5NGdTFOxcGakKe6AZKuEH5BsMSdlmHVpjFfpaK7R1";
  final String secret = "EEuZApIwSxKSE4iohoGW01uKF7nmZ8iaMT6vZAka8kfns3sd8m3bAl071QpLPQOLz6M7OWToaFkA5hn7";

  final String returnUrl = "https://example.com/return";
  final String cancelUrl = "https://example.com/cancel";

  late final WebViewController _controller;
  bool loading = true;
  String? approvalUrl;
  String? transactionId;

  @override
  void initState() {
    super.initState();
    _initWebView();
    _createPaypalOrder();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (nav) {
            final url = nav.url;

            /// SUCCESS
            if (url.startsWith(returnUrl)) {
              Navigator.pop(context, {
                "status": "success",
                "transactionId": transactionId ?? "PAYPAL_TEMP"
              });
              return NavigationDecision.prevent;
            }

            /// CANCEL
            if (url.startsWith(cancelUrl)) {
              Navigator.pop(context, {"status": "cancel"});
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      );
  }

  Future<void> _createPaypalOrder() async {
    try {
      final auth = base64Encode(utf8.encode("$clientId:$secret"));

      /// 1) Get Access Token
      final tokenRes = await http.post(
        Uri.parse("https://api-m.sandbox.paypal.com/v1/oauth2/token"),
        headers: {
          "Authorization": "Basic $auth",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {"grant_type": "client_credentials"},
      );

      final token = jsonDecode(tokenRes.body)["access_token"];

      /// 2) Create Order
      final orderRes = await http.post(
        Uri.parse("https://api-m.sandbox.paypal.com/v2/checkout/orders"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "intent": "CAPTURE",
          "purchase_units": [
            {
              "amount": {
                "currency_code": widget.currency,
                "value": widget.amount.toStringAsFixed(2)
              }
            }
          ],
          "application_context": {
            "return_url": returnUrl,
            "cancel_url": cancelUrl
          }
        }),
      );

      final order = jsonDecode(orderRes.body);
      transactionId = order["id"];

      approvalUrl = order["links"]
          .firstWhere((l) => l["rel"] == "approve")["href"];

      setState(() {
        loading = false;
      });

      _controller.loadRequest(Uri.parse(approvalUrl!));
    } catch (e) {
      Navigator.pop(context, {"status": "error"});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Thanh toán PayPal"),
        backgroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : WebViewWidget(controller: _controller),
    );
  }
}
