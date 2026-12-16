import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:shop_hub/config/app_constants.dart';
import 'package:shop_hub/config/payment_config.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/core/utils/validators.dart';
import 'package:shop_hub/data/models/order_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/cart_controller.dart';
import 'package:shop_hub/state/catalog_providers.dart';
import 'package:shop_hub/ui/user/location_picker_screen.dart';
import 'package:shop_hub/ui/user/my_orders_screen.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _senderController = TextEditingController();
  final _transactionController = TextEditingController();

  LatLng? _location;
  String? _method;
  String? _payNowMethod;
  bool _usingSavedLocation = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(currentUserProfileProvider).value?.savedLocation;
    if (saved != null) {
      _location = LatLng(saved.latitude, saved.longitude);
      _addressController.text = saved.address;
      _usingSavedLocation = true;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _senderController.dispose();
    _transactionController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => LocationPickerScreen(initialLocation: _location),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _location = result;
        _usingSavedLocation = false;
      });
    }
  }

  Future<void> _confirmOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_method == null || _method!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }
    if (_method == PaymentConfigDefaults.payNow &&
        (_payNowMethod ?? '').trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment provider')),
      );
      return;
    }
    if (_location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a delivery location')),
      );
      return;
    }

    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final authUser = ref.read(authStateProvider).value;
      final profile = ref.read(currentUserProfileProvider).value;

      final order = OrderModel(
        orderId: '',
        userId: profile?.uid ?? authUser?.uid ?? '',
        userName: (profile?.name ?? authUser?.displayName ?? '').trim().isEmpty
            ? 'Customer'
            : (profile?.name ?? authUser?.displayName)!,
        userPhone: profile?.phone ?? '',
        items: cart.items
            .map(
              (item) => OrderItem(
                productId: item.product.productId,
                title: item.product.title,
                selectedColor: item.selectedColor,
                selectedSize: item.selectedSize,
                quantity: item.quantity,
                price: item.product.price,
                imageUrl: item.product.primaryImage,
              ),
            )
            .toList(),
        totalAmount: cart.subtotal,
        deliveryLocation: DeliveryLocation(
          latitude: _location!.latitude,
          longitude: _location!.longitude,
          address: _addressController.text.trim(),
        ),
        paymentDetails: PaymentDetails(
          method: _method == PaymentConfigDefaults.cashOnDelivery
              ? PaymentConfigDefaults.cashOnDelivery
              : (_payNowMethod ?? _method ?? ''),
          transactionId: _method == PaymentConfigDefaults.cashOnDelivery
              ? ''
              : _transactionController.text.trim(),
          senderNumber: _method == PaymentConfigDefaults.cashOnDelivery
              ? ''
              : _senderController.text.trim(),
        ),
        paymentStatus: AppConstants.paymentPending,
        orderStatus: AppConstants.orderProcessing,
      );

      await ref.read(firestoreServiceProvider).createOrder(order);
      ref.read(cartProvider.notifier).clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _method == PaymentConfigDefaults.cashOnDelivery
                ? 'Order placed! Pay in cash on delivery.'
                : 'Order placed! Waiting for payment verification.',
          ),
        ),
      );
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const MyOrdersScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not place order: $error')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final paymentState = ref.watch(paymentConfigProvider);

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const EmptyView(
          icon: Icons.shopping_cart_outlined,
          title: 'Nothing to check out',
          message: 'Your cart is empty.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            _sectionTitle(context, '1. Delivery location'),
            if (_usingSavedLocation && _location != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.location_on,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Deliver to your saved location',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _addressController,
                              builder: (context, value, _) => Text(value.text),
                            ),
                            Text(
                              Formatters.coordinates(
                                _location!.latitude,
                                _location!.longitude,
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickLocation,
              icon: const Icon(Icons.map_outlined),
              label: Text(
                _location == null ? 'Pick location on map' : 'Change location',
              ),
            ),
            if (_location != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Pin: ${Formatters.coordinates(_location!.latitude, _location!.longitude)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Detailed address / notes',
                hintText: 'House, road, area, landmark…',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (value) => Validators.requiredField(value, 'Address'),
            ),
            const SizedBox(height: 28),

            _sectionTitle(context, '2. Payment method'),
            paymentState.when(
              data: (config) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: DropdownMenu<String>(
                      initialSelection: _method,
                      label: const Text('Payment method'),
                      leadingIcon: const Icon(
                        Icons.account_balance_wallet_outlined,
                      ),
                      dropdownMenuEntries: config.methods
                          .map(
                            (method) => DropdownMenuEntry<String>(
                              value: method,
                              label: method,
                            ),
                          )
                          .toList(),
                      onSelected: (value) => setState(() {
                        _method = value;
                        _payNowMethod = null;
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_method == PaymentConfigDefaults.cashOnDelivery)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.info_outline),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Unpaid — pay in cash when your order is delivered.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_method == PaymentConfigDefaults.payNow) ...<Widget>[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              config.instructions,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            ...config.numbers.entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: <Widget>[
                                    SizedBox(
                                      width: 110,
                                      child: Text(
                                        entry.key,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: SelectableText(entry.value),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: DropdownMenu<String>(
                        initialSelection: _payNowMethod,
                        label: const Text('Pay with'),
                        leadingIcon: const Icon(Icons.payment_outlined),
                        dropdownMenuEntries: config.payNowMethods
                            .map(
                              (provider) => DropdownMenuEntry<String>(
                                value: provider,
                                label: provider,
                              ),
                            )
                            .toList(),
                        onSelected: (value) =>
                            setState(() => _payNowMethod = value),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _senderController,
                      decoration: const InputDecoration(
                        labelText: 'Sender number',
                        hintText: 'Number you sent the payment from',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) =>
                          Validators.requiredField(value, 'Sender number'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _transactionController,
                      decoration: const InputDecoration(
                        labelText: 'Transaction ID',
                        prefixIcon: Icon(Icons.confirmation_number_outlined),
                      ),
                      validator: (value) =>
                          Validators.requiredField(value, 'Transaction ID'),
                    ),
                  ],
                ],
              ),
              loading: () =>
                  const LoadingView(message: 'Loading payment info…'),
              error: (error, _) => ErrorView(
                message: 'Could not load payment info: $error',
                onRetry: () => ref.invalidate(paymentConfigProvider),
              ),
            ),
            const SizedBox(height: 28),

            _sectionTitle(context, '3. Order summary'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    ...cart.items.map(
                      (item) => Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${item.product.title} × ${item.quantity}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(Formatters.currency(item.lineTotal)),
                        ],
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Total',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          Formatters.currency(cart.subtotal),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _confirmOrder,
              icon: _submitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(_submitting ? 'Placing order…' : 'Confirm order'),
            ),
            const SizedBox(height: 12),
            Text(
              _method == PaymentConfigDefaults.cashOnDelivery
                  ? 'Cash on Delivery stays unpaid until an admin confirms payment.'
                  : 'Your payment status will remain Pending until an admin verifies it.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}
