import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/order.dart';
import '../../widgets/admin_order_card.dart';
import '../../widgets/revenue_summary.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Commandes'),
            Tab(text: 'Revenus'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrdersTab(),
          _buildRevenueTab(),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        if (orderProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final pendingOrders = orderProvider.orders
            .where((order) => order.status == OrderStatus.pending)
            .toList();

        if (pendingOrders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Aucune nouvelle commande',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => orderProvider.loadOrders(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pendingOrders.length,
            itemBuilder: (context, index) {
              final order = pendingOrders[index];
              return AdminOrderCard(
                order: order,
                onConfirm: () => _confirmOrder(orderProvider, order.id),
                onAssign: () => _assignOrder(context, orderProvider, order.id),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRevenueTab() {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        return const RevenueSummary();
      },
    );
  }

  Future<void> _confirmOrder(OrderProvider orderProvider, String orderId) async {
    try {
      orderProvider.updateOrderStatus(orderId, OrderStatus.confirmed);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Commande confirmée'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _assignOrder(BuildContext context, OrderProvider orderProvider, String orderId) async {
    // Ici vous pourriez charger la liste des livreurs disponibles
    final deliveryPersons = ['Livreur 1', 'Livreur 2', 'Livreur 3']; // Mock data

    final selectedDelivery = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assigner à un livreur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: deliveryPersons.map((delivery) {
            return ListTile(
              title: Text(delivery),
              onTap: () => Navigator.of(context).pop(delivery),
            );
          }).toList(),
        ),
      ),
    );

    if (selectedDelivery != null) {
      try {
        orderProvider.updateOrderStatus(orderId, OrderStatus.assigned);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Commande assignée à $selectedDelivery'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
