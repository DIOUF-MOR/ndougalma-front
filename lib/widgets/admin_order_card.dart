import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';

class AdminOrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onConfirm;
  final VoidCallback? onAssign;

  const AdminOrderCard({
    super.key,
    required this.order,
    this.onConfirm,
    this.onAssign,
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
            // En-tête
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Nouvelle',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Informations client et date
            Text(
              'Reçue le ${DateFormat('dd/MM/yyyy à HH:mm').format(order.createdAt)}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            
            const SizedBox(height: 8),
            
            // Articles
            Text(
              'Articles (${order.items.length}):',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: Text(
                '• ${item.quantity} ${item.productName} (${item.totalPrice.toStringAsFixed(0)} FCFA)',
                style: const TextStyle(fontSize: 13),
              ),
            )),
            
            const SizedBox(height: 12),
            
            // Adresse de livraison
            Text(
              'Livraison: ${order.deliveryLocation.address}',
              style: const TextStyle(fontSize: 13),
            ),
            
            if (order.notes != null) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${order.notes}',
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Total et actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${order.total.toStringAsFixed(0)} FCFA',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade600,
                  ),
                ),
                Row(
                  children: [
                    if (onConfirm != null)
                      ElevatedButton(
                        onPressed: onConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 32),
                        ),
                        child: const Text('Confirmer'),
                      ),
                    const SizedBox(width: 8),
                    if (onAssign != null)
                      ElevatedButton(
                        onPressed: onAssign,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 32),
                        ),
                        child: const Text('Assigner'),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
