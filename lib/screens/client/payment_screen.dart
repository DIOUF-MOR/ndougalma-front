import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../providers/order_provider.dart';
import '../../services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  final String orderId;

  const PaymentScreen({super.key, required this.orderId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late WebViewController _webViewController;
  bool _isLoading = true;
  String? _paymentUrl;

  @override
  void initState() {
    super.initState();
    _initializePayment();
  }

  Future<void> _initializePayment() async {
    try {
      final orderProvider = context.read<OrderProvider>();
      final order = orderProvider.orders.firstWhere(
            (order) => order.id == widget.orderId,
      );

      final paymentResponse = await ApiService.processPayment(
        widget.orderId,
        order.total,
      );

      setState(() {
        _paymentUrl = paymentResponse['payment_url'];
        _isLoading = false;
      });

      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (NavigationRequest request) {
              if (request.url.contains('payment/success')) {
                _handlePaymentSuccess();
                return NavigationDecision.prevent;
              } else if (request.url.contains('payment/cancel')) {
                _handlePaymentCancel();
                return NavigationDecision.prevent;
              }
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(Uri.parse(_paymentUrl!));
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError(e.toString());
    }
  }

  void _handlePaymentSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paiement effectué avec succès !'),
        backgroundColor: Colors.green,
      ),
    );
    context.go('/orders');
  }

  void _handlePaymentCancel() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paiement annulé'),
        backgroundColor: Colors.orange,
      ),
    );
    context.pop();
  }

  void _showError(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erreur de paiement'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement Wave'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initialisation du paiement...'),
          ],
        ),
      )
          : _paymentUrl != null
          ? WebViewWidget(controller: _webViewController)
          : const Center(
        child: Text('Erreur lors de l\'initialisation du paiement'),
      ),
    );
  }
}