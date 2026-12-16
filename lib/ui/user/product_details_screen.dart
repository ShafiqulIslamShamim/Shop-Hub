import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/core/utils/formatters.dart';
import 'package:shop_hub/data/models/product_model.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/cart_controller.dart';
import 'package:shop_hub/state/catalog_providers.dart';
import 'package:shop_hub/ui/auth/login_screen.dart';
import 'package:shop_hub/ui/user/cart_screen.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final PageController _pageController = PageController();
  int _imageIndex = 0;
  String? _selectedColor;
  String? _selectedSize;
  int _quantity = 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _addToCart(ProductModel product, String color) {
    if (ref.read(authStateProvider).value == null) {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
      return;
    }
    ref
        .read(cartProvider.notifier)
        .add(
          product,
          selectedColor: color,
          selectedSize: _selectedSize,
          quantity: _quantity,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Added to cart'),
        action: SnackBarAction(
          label: 'View cart',
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const CartScreen())),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: productState.when(
        data: (product) {
          if (product == null) {
            return const EmptyView(title: 'Product not found');
          }
          return _buildProduct(context, product);
        },
        loading: () => const LoadingView(message: 'Loading product…'),
        error: (error, _) => ErrorView(
          message: 'Could not load product: $error',
          onRetry: () =>
              ref.invalidate(productDetailProvider(widget.productId)),
        ),
      ),
    );
  }

  Widget _buildProduct(BuildContext context, ProductModel product) {
    final isGuest = ref.watch(authStateProvider).value == null;
    final images = product.imageUrls;
    final colors = product.colors;
    final sizes = product.sizes;
    final color =
        _selectedColor ?? (colors.isNotEmpty ? colors.first : 'Default');
    final size = _selectedSize ?? (sizes.isEmpty ? null : sizes.first);

    return ListView(
      children: <Widget>[
        if (images.isNotEmpty)
          SizedBox(
            height: 320,
            child: Stack(
              alignment: Alignment.bottomCenter,
              fit: StackFit.expand,
              children: <Widget>[
                PageView.builder(
                  controller: _pageController,
                  itemCount: images.length,
                  onPageChanged: (index) => setState(() => _imageIndex = index),
                  itemBuilder: (context, index) =>
                      ProductImage(url: images[index]),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(images.length, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index == _imageIndex
                              ? Theme.of(context).colorScheme.primary
                              : Colors.white70,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 260, child: ProductImage(url: '')),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                product.title,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                Formatters.currency(product.price),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              StatusBadge(
                label: product.inStock ? 'In stock' : 'Out of stock',
                color: product.inStock ? Colors.green : Colors.red,
              ),
              const Divider(height: 32),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                product.description.isEmpty
                    ? 'No description provided.'
                    : product.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (colors.isNotEmpty) ...<Widget>[
                const SizedBox(height: 24),
                Text('Color', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: colors.map((item) {
                    return FilterChip(
                      label: Text(item),
                      selected: item == color,
                      onSelected: (_) => setState(() => _selectedColor = item),
                    );
                  }).toList(),
                ),
              ],
              if (sizes.isNotEmpty) ...<Widget>[
                const SizedBox(height: 24),
                Text('Size', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: sizes.map((item) {
                    return FilterChip(
                      label: Text(item),
                      selected: item == size,
                      onSelected: (_) => setState(() => _selectedSize = item),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),
              Text('Quantity', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  IconButton.filledTonal(
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$_quantity',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: product.inStock
                    ? () => _addToCart(product, color)
                    : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(
                  isGuest
                      ? 'Sign in to add to cart'
                      : product.inStock
                      ? 'Add to cart · ${Formatters.currency(product.price * _quantity)}'
                      : 'Out of stock',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
