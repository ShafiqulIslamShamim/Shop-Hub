import 'package:flutter/material.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';
import 'package:shop_hub/ui/widgets/location_map_view.dart';
import 'package:shop_hub/core/utils/status_utils.dart';

/// Full order breakdown shared by the user and admin order screens.
class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key, required this.order, this.actions});

  final OrderModel order;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Order #${order.orderId.length > 8 ? order.orderId.substring(order.orderId.length - 8) : order.orderId}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.date(order.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    StatusBadge(
                      label: 'Payment: ${order.paymentStatus}',
                      color: StatusUtils.paymentColor(order.paymentStatus),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: order.orderStatus,
                      color: StatusUtils.orderColor(order.orderStatus),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _CardSection(
          title: 'Customer',
          icon: Icons.person_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(order.userName.isEmpty ? '—' : order.userName),
              const SizedBox(height: 4),
              Text(order.userPhone.isEmpty ? 'No phone' : order.userPhone),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CardSection(
          title: 'Items',
          icon: Icons.shopping_bag_outlined,
          child: Column(
            children: <Widget>[
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ProductImage(
                          url: item.imageUrl,
                          width: 60,
                          height: 60,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              [
                                item.selectedColor,
                                if (item.selectedSize != null)
                                  item.selectedSize!,
                              ].join(' · '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              'Qty ${item.quantity} × ${Formatters.currency(item.price)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(Formatters.currency(item.lineTotal)),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    Formatters.currency(order.totalAmount),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CardSection(
          title: 'Delivery location',
          icon: Icons.location_on_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                order.deliveryLocation.address.isEmpty
                    ? 'No address notes'
                    : order.deliveryLocation.address,
              ),
              const SizedBox(height: 4),
              Text(
                Formatters.coordinates(
                  order.deliveryLocation.latitude,
                  order.deliveryLocation.longitude,
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              LocationMapView(
                latitude: order.deliveryLocation.latitude,
                longitude: order.deliveryLocation.longitude,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CardSection(
          title: 'Payment',
          icon: Icons.payment_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _infoRow('Method', order.paymentDetails.method),
              _infoRow('Sender number', order.paymentDetails.senderNumber),
              _infoRow('Transaction ID', order.paymentDetails.transactionId),
            ],
          ),
        ),
        if (actions != null) ...<Widget>[const SizedBox(height: 20), actions!],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(child: SelectableText(value.isEmpty ? '—' : value)),
      ],
    ),
  );
}

class _CardSection extends StatelessWidget {
  const _CardSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  icon,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const Divider(),
            child,
          ],
        ),
      ),
    );
  }
}
