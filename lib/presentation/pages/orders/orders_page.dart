import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/core/theme/app_theme.dart';
import 'package:makla_easy/presentation/providers/orders_provider.dart';
import 'package:makla_easy/presentation/widgets/custom_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: const CustomAppBar(
          title: 'My Orders',
          showLocation: false,
        ),
        body: ordersAsync.when(
          loading: () => _OrdersShimmer(),
          error: (err, stack) => Center(child: Text('Error: $err')),
          data: (orders) {
            if (orders.isEmpty) {
              return _EmptyOrdersState();
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacingXL),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderCard(order: order);
              },
            );
          },
        ),
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────

class _OrderCard extends ConsumerWidget {
  final dynamic order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCancellable = order.status == 'pending';

    return Card(
      elevation: AppTheme.elevationMedium,
      margin: const EdgeInsets.only(bottom: AppTheme.spacingL),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppTheme.fontSizeL,
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),

            const SizedBox(height: AppTheme.spacingS),

            // ── Date ──────────────────────────────────────────────
            Row(
              children: [
                Icon(Icons.access_time_rounded,
                    size: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38)),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy · HH:mm').format(order.createdAt),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                    fontSize: AppTheme.fontSizeXS,
                  ),
                ),
              ],
            ),

            OrderStatusChip(status: order.status), // Replace missed if any, but actually it's OrderStepper here
            OrderStepper(status: order.status),

            const Divider(height: AppTheme.spacingXL),

            // ── Items list ────────────────────────────────────────
            ...order.items.map<Widget>((item) => Padding(
                  padding:
                      const EdgeInsets.only(bottom: AppTheme.spacingS),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${item.quantity}× ${item.offerName}',
                                style: const TextStyle(
                                  fontSize: AppTheme.fontSizeM,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'DA${(item.price * item.quantity).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: AppTheme.fontSizeM,
                        ),
                      ),
                    ],
                  ),
                )),

            const Divider(height: AppTheme.spacingL),

            // ── Total row ─────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppTheme.fontSizeL,
                  ),
                ),
                Text(
                  'DA${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppTheme.fontSizeL,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),

            // ── Delivery address ──────────────────────────────────
            if (order.deliveryAddress != null &&
                order.deliveryAddress!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spacingS),
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.deliveryAddress!,
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXS,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            // ── Cancel button (only for pending orders) ───────────
            if (isCancellable) ...[
              const SizedBox(height: AppTheme.spacingL),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmCancel(context, ref, order.id),
                  icon: const Icon(Icons.cancel_outlined,
                      size: 18, color: Colors.redAccent),
                  label: const Text('Cancel Order',
                      style: TextStyle(color: Colors.redAccent)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusL),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref, String orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Cancel Order', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color)),
        content: Text('Are you sure you want to cancel this order?', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('No', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Yes, Cancel',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(ordersNotifierProvider.notifier).cancelOrder(orderId);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order cancelled and deleted.'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to cancel order: $e'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }
}

// ── Status Stepper ────────────────────────────────────────────────────────────

class OrderStepper extends StatelessWidget {
  final String status;
  const OrderStepper({super.key, required this.status});

  static const _steps = ['pending', 'preparing', 'delivering', 'delivered'];

  @override
  Widget build(BuildContext context) {
    // If cancelled, show a single red indicator
    if (status == 'cancelled') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_rounded, color: Colors.red.shade400, size: 16),
            const SizedBox(width: 8),
            const Text('This order was cancelled.',
                style: TextStyle(color: Colors.red, fontSize: 13)),
          ],
        ),
      );
    }

    final currentIndex = _steps.indexOf(status.toLowerCase());

    return Row(
      children: List.generate(_steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Connector line
          final stepIndex = (i ~/ 2);
          final isDone = currentIndex > stepIndex;
          return Expanded(
            child: Container(
              height: 2,
              color: isDone ? AppTheme.primaryColor : Colors.grey.shade300,
            ),
          );
        }

        final stepIndex = i ~/ 2;
        final isDone = currentIndex > stepIndex;
        final isCurrent = currentIndex == stepIndex;

        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? AppTheme.primaryColor
                    : isCurrent
                        ? AppTheme.primaryColor.withOpacity(0.15)
                        : Colors.grey.shade200,
                border: isCurrent
                    ? Border.all(color: AppTheme.primaryColor, width: 2)
                    : null,
              ),
              child: Icon(
                isDone
                    ? Icons.check_rounded
                    : _stepIcon(_steps[stepIndex]),
                size: 14,
                color: isDone
                    ? Colors.white
                    : isCurrent
                        ? AppTheme.primaryColor
                        : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _stepLabel(_steps[stepIndex]),
              style: TextStyle(
                fontSize: 9,
                fontWeight:
                    isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isCurrent
                    ? AppTheme.primaryColor
                    : Colors.grey.shade500,
              ),
            ),
          ],
        );
      }),
    );
  }

  IconData _stepIcon(String step) {
    switch (step) {
      case 'pending':
        return Icons.hourglass_empty_rounded;
      case 'preparing':
        return Icons.restaurant_rounded;
      case 'delivering':
        return Icons.delivery_dining_rounded;
      case 'delivered':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  String _stepLabel(String step) {
    switch (step) {
      case 'pending':
        return 'Pending';
      case 'preparing':
        return 'Preparing';
      case 'delivering':
        return 'On its way';
      case 'delivered':
        return 'Delivered';
      default:
        return step;
    }
  }
}

// ── Status Chip ───────────────────────────────────────────────────────────────

class OrderStatusChip extends StatelessWidget {
  final String status;
  const OrderStatusChip({super.key, required this.status});

  Color _getColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'delivering':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingM,
        vertical: AppTheme.spacingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: AppTheme.fontSizeXS,
        ),
      ),
    );
  }
}

// ── Shimmer loading ───────────────────────────────────────────────────────────

class _OrdersShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingXL),
      itemCount: 3,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingL),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _shimmerBox(140, 16),
                    _shimmerBox(70, 24, radius: 8),
                  ],
                ),
                const SizedBox(height: 12),
                _shimmerBox(double.infinity, 8),
                const SizedBox(height: 20),
                Row(children: [
                  for (int i = 0; i < 4; i++) ...[
                    _shimmerBox(28, 28, radius: 14, expand: false),
                    if (i < 3)
                      Expanded(child: _shimmerBox(double.infinity, 2)),
                  ]
                ]),
                const SizedBox(height: 16),
                _shimmerBox(double.infinity, 1),
                const SizedBox(height: 12),
                _shimmerBox(double.infinity, 14),
                const SizedBox(height: 8),
                _shimmerBox(double.infinity, 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shimmerBox(double width, double height,
      {double radius = 6, bool expand = true}) {
    final box = Container(
      width: width == double.infinity ? null : width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return width == double.infinity && expand ? box : box;
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyOrdersState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No orders yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your completed orders will appear here.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
