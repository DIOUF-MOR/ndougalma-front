import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';

class DeliveryOrderCard extends StatelessWidget {
  final Order order;
  final double? distance;
  final VoidCallback? onStartDelivery;
  final VoidCallback? onCompleteDelivery;

  const DeliveryOrderCard({
    super.key,
    required this.order,
    this.distance,
    this.onStartDelivery,
    this.onCompleteDelivery,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec distance
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Commande #${order.id.substring(0, 8)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (distance != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${distance!.toStringAsFixed(1)} km',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Statut et heure
            Row(
              children: [
                Icon(
                  order.status == OrderStatus.assigned 
                      ? Icons.assignment 
                      : Icons.local_shipping,
                  color: order.status == OrderStatus.assigned 
                      ? Colors.orange 
                      : Colors.green,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  order.status == OrderStatus.assigned 
                      ? 'Assignée' 
                      : 'En livraison',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: order.status == OrderStatus.assigned 
                        ? Colors.orange 
                        : Colors.green,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Adresse de livraison
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.grey.shade600, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    order.deliveryLocation.address,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Articles (résumé)
            Text(
              '${order.items.length} article(s) - ${order.total.toStringAsFixed(0)} FCFA',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onStartDelivery != null)
                  ElevatedButton.icon(
                    onPressed: onStartDelivery,
                    icon: const Icon(Icons.play_arrow, size: 16),
                    label: const Text('Commencer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(120, 36),
                    ),
                  ),
                if (onCompleteDelivery != null)
                  ElevatedButton.icon(
                    onPressed: onCompleteDelivery,
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Terminée'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(120, 36),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}