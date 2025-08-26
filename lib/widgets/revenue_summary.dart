import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/order_provider.dart';
import '../models/order.dart';

class RevenueSummary extends StatelessWidget {
  const RevenueSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final completedOrders = orderProvider.orders
            .where((order) => order.status == OrderStatus.delivered)
            .toList();

        final today = DateTime.now();
        final startOfToday = DateTime(today.year, today.month, today.day);
        final startOfMonth = DateTime(today.year, today.month, 1);

        final todayRevenue = completedOrders
            .where((order) => order.createdAt.isAfter(startOfToday))
            .fold(0.0, (sum, order) => sum + order.total);

        final monthRevenue = completedOrders
            .where((order) => order.createdAt.isAfter(startOfMonth))
            .fold(0.0, (sum, order) => sum + order.total);

        final totalRevenue = completedOrders
            .fold(0.0, (sum, order) => sum + order.total);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Résumé des revenus',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Cartes de revenus
              _buildRevenueCard(
                'Aujourd\'hui',
                todayRevenue,
                Icons.today,
                Colors.green,
              ),
              
              const SizedBox(height: 16),
              
              _buildRevenueCard(
                'Ce mois',
                monthRevenue,
                Icons.calendar_month,
                Colors.blue,
              ),
              
              const SizedBox(height: 16),
              
              _buildRevenueCard(
                'Total',
                totalRevenue,
                Icons.account_balance_wallet,
                Colors.purple,
              ),
              
              const SizedBox(height: 24),
              
              // Statistiques supplémentaires
              const Text(
                'Statistiques',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Commandes aujourd\'hui',
                      completedOrders
                          .where((order) => order.createdAt.isAfter(startOfToday))
                          .length
                          .toString(),
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Total des commandes',
                      completedOrders.length.toString(),
                      Colors.teal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRevenueCard(String title, double amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  '${amount.toStringAsFixed(0)} FCFA',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}