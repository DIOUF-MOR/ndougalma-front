import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../models/order.dart';
import '../../widgets/delivery_order_card.dart';

class DeliveryDashboard extends StatefulWidget {
  const DeliveryDashboard({super.key});

  @override
  State<DeliveryDashboard> createState() => _DeliveryDashboardState();
}

class _DeliveryDashboardState extends State<DeliveryDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrders();
      context.read<LocationProvider>().getCurrentLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Livraisons'),
        backgroundColor: Colors.orange.shade600,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Consumer2<OrderProvider, LocationProvider>(
        builder: (context, orderProvider, locationProvider, child) {
          if (orderProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Filtrer les commandes assignées au livreur actuel
          final assignedOrders = orderProvider.orders
              .where((order) => 
                order.status == OrderStatus.assigned || 
                order.status == OrderStatus.delivering)
              .toList();

          // Trier par distance (simulation basée sur les coordonnées)
          if (locationProvider.currentLocation != null) {
            assignedOrders.sort((a, b) {
              final distanceA = _calculateDistance(
                locationProvider.currentLocation!,
                a.deliveryLocation,
              );
              final distanceB = _calculateDistance(
                locationProvider.currentLocation!,
                b.deliveryLocation,
              );
              return distanceA.compareTo(distanceB);
            });
          }

          if (assignedOrders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_shipping_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune livraison assignée',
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
              itemCount: assignedOrders.length,
              itemBuilder: (context, index) {
                final order = assignedOrders[index];
                final distance = locationProvider.currentLocation != null
                    ? _calculateDistance(
                        locationProvider.currentLocation!,
                        order.deliveryLocation,
                      )
                    : null;

                return DeliveryOrderCard(
                  order: order,
                  distance: distance,
                  onStartDelivery: order.status == OrderStatus.assigned
                      ? () => _startDelivery(orderProvider, order.id)
                      : null,
                  onCompleteDelivery: order.status == OrderStatus.delivering
                      ? () => _completeDelivery(orderProvider, order.id)
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }

  double _calculateDistance(Location from, Location to) {
    // Formule de distance Haversine pour calculer la distance entre deux points GPS
    const double earthRadius = 6371; // Rayon de la Terre en kilomètres
    
    final lat1Rad = from.latitude * (math.pi / 180);
    final lon1Rad = from.longitude * (math.pi / 180);
    final lat2Rad = to.latitude * (math.pi / 180);
    final lon2Rad = to.longitude * (math.pi / 180);

    final dLat = lat2Rad - lat1Rad;
    final dLon = lon2Rad - lon1Rad;

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) * 
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    final c = 2 * math.asin(math.sqrt(a));

    return earthRadius * c; // Distance en kilomètres
  }

  Future<void> _startDelivery(OrderProvider orderProvider, String orderId) async {
    try {
      orderProvider.updateOrderStatus(orderId, OrderStatus.delivering);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livraison commencée'),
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

  Future<void> _completeDelivery(OrderProvider orderProvider, String orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la livraison'),
        content: const Text('La commande a-t-elle été livrée avec succès ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Oui'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        orderProvider.updateOrderStatus(orderId, OrderStatus.delivered);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Livraison terminée avec succès'),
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
