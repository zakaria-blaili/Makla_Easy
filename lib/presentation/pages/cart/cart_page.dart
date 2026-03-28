import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/presentation/widgets/custom_app_bar.dart';
import 'package:makla_easy/presentation/providers/location_provider.dart';
import '../../../data/models/offer_model.dart';
import '../../../data/models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../orders/orders_page.dart';
import 'package:makla_easy/core/enums/payment_method.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    final total = cartItems.fold<double>(
      0,
      (sum, item) => sum + (item.offer.price * item.quantity),
    );

    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppBar(title: l10n.cart),
        body: cartItems.isEmpty
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    Center(
                      child: Text(
                        l10n.yourCartIsEmpty,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 60),
                    const _ActiveOrdersSection(),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // List of cart items
                    ...cartItems.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _CartItemCard(
                          offer: item.offer,
                          quantity: item.quantity,
                          onIncrease: () =>
                              cartNotifier.increaseQuantity(item.offer.id),
                          onDecrease: () =>
                              cartNotifier.decreaseQuantity(item.offer.id),
                          onRemove: () =>
                              cartNotifier.removeFromCart(item.offer.id),
                        ),
                      );
                    }),

                    const SizedBox(height: 20),
                    const _PromoCodeField(),
                    const SizedBox(height: 20),
                    _CartSummary(total: total),
                    const SizedBox(height: 20),
                    const _PaymentMethod(),
                    const SizedBox(height: 20),
                    _PlaceOrderButton(cartItems: cartItems, total: total),
                    const SizedBox(height: 40),
                    const _ActiveOrdersSection(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final Offer offer;
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.offer,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  offer.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.fastfood_rounded),
                    );
                  },
                )),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    offer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "DA${offer.price.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: onDecrease,
                      ),
                      Text('$quantity'),
                      IconButton(
                        icon:
                            const Icon(Icons.add, size: 18, color: Colors.red),
                        onPressed: onIncrease,
                      ),
                    ],
                  )
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.grey),
              onPressed: onRemove,
            )
          ],
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final double total;

  const _CartSummary({required this.total});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _summaryRow(l10n.subtotal, "\DA${(total).toStringAsFixed(2)}"),
            _summaryRow(l10n.delivery, "\DA100"),
            const Divider(),
            _summaryRow(l10n.total, "DA${(total + 100).toStringAsFixed(2)}",
                isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }
}

class _PromoCodeField extends StatelessWidget {
  const _PromoCodeField();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      decoration: InputDecoration(
        hintText: l10n.addYourPromoCode,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        suffixIcon: Icon(Icons.local_offer, color: Colors.red.shade400),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFe6e1e1)),
          borderRadius: BorderRadius.circular(15),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.redAccent),
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }
}

class _PaymentMethod extends StatefulWidget {
  const _PaymentMethod();

  @override
  State<_PaymentMethod> createState() => _PaymentMethodState();
}

class _PaymentMethodState extends State<_PaymentMethod> {
  PaymentMethod selected = PaymentMethod.cash;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      children: [
        // ✅ Cash
        Card(
          child: RadioListTile<PaymentMethod>(
            value: PaymentMethod.cash,
            groupValue: selected,
            onChanged: (value) {
              setState(() => selected = value!);
            },
            title: Text(l10n.cashOnDelivery),
            secondary: const Icon(Icons.payments),
          ),
        ),

        const SizedBox(height: 10),

        // 🚫 Card (disabled for now)
        Card(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
          child: RadioListTile<PaymentMethod>(
            value: PaymentMethod.card,
            groupValue: selected,
            onChanged: null, // 👈 disabled
            title: const Text("Pay with Card"),
            subtitle: const Text("Coming soon"),
            secondary: const Icon(Icons.credit_card),
          ),
        ),
      ],
    );
  }
}

class _PlaceOrderButton extends ConsumerWidget {
  final List<CartItem> cartItems;
  final double total;

  const _PlaceOrderButton({
    required this.cartItems,
    required this.total,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersNotifier = ref.watch(ordersNotifierProvider.notifier);
    final cartNotifier = ref.read(cartProvider.notifier);
    final deliveryAddress = ref.watch(locationProvider);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              title: Text('Confirm Order',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color)),
              content: Text(
                  'Are you sure you want to place this order using Cash on Delivery?',
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text('Cancel',
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.54))),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Confirm',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );

          if (confirmed != true) return;

          // Convert cart items to order items
          final orderItems = cartItems.map((item) {
            return OrderItem(
              offerId: item.offer.id,
              offerName: item.offer.name,
              price: item.offer.price,
              quantity: item.quantity,
              imageUrl: item.offer.image,
            );
          }).toList();

          // Place the order
          await ordersNotifier.placeOrder(
            items: orderItems,
            subtotal: total,
            deliveryFee: 100,
            deliveryAddress: deliveryAddress,
          );

          // Clear the cart
          await cartNotifier.clearCart();

          // Show success message
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Order placed successfully!'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          AppLocalizations.of(context)!.placeOrder,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ActiveOrdersSection extends ConsumerWidget {
  const _ActiveOrdersSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return ordersAsync.when(
      data: (orders) {
        final activeOrders = orders
            .where((o) => o.status != 'delivered' && o.status != 'cancelled')
            .toList();
        if (activeOrders.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 0),
              child: Text(
                'Active Deliveries',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...activeOrders.map((order) {
              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                      color: Colors.orange.withOpacity(0.3), width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${order.id.substring(0, 8)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          OrderStatusChip(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 20),
                      OrderStepper(status: order.status),
                      if (order.status == 'pending') ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _confirmCancel(context, ref, order.id),
                            icon: const Icon(Icons.cancel_outlined,
                                size: 18, color: Colors.redAccent),
                            label: const Text('Cancel Order',
                                style: TextStyle(color: Colors.redAccent)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.redAccent),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, __) => Center(
        child: Text(
          'Could not load active orders: $err',
          style: const TextStyle(color: Colors.redAccent, fontSize: 13),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _confirmCancel(
      BuildContext context, WidgetRef ref, String orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Cancel Order',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color)),
        content: Text('Are you sure you want to cancel this order?',
            style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('No',
                style:
                    TextStyle(color: Theme.of(context).colorScheme.onSurface)),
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
              content: Text('Order cancelled'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to cancel order try again later'),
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
