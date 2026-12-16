import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/config/app_constants.dart';
import 'package:shop_hub/data/services/auth_service.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/state/cart_controller.dart';
import 'package:shop_hub/state/catalog_providers.dart';
import 'package:shop_hub/ui/auth/login_screen.dart';
import 'package:shop_hub/ui/user/cart_screen.dart';
import 'package:shop_hub/ui/user/my_location_screen.dart';
import 'package:shop_hub/ui/user/my_orders_screen.dart';
import 'package:shop_hub/ui/user/product_details_screen.dart';
import 'package:shop_hub/ui/widgets/common_widgets.dart';
import 'package:shop_hub/ui/widgets/product_card.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key, this.isGuest = false});

  /// Guests may browse the catalog, but cart/orders/account require sign-in.
  final bool isGuest;

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'Explore',
    'My Cart',
    'My Orders',
    'Account',
  ];

  void _openLogin() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
  }

  void _selectDestination(int index) {
    if (widget.isGuest && index != 0) {
      _openLogin();
      return;
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider).count;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: <Widget>[
          if (widget.isGuest)
            TextButton(onPressed: _openLogin, child: const Text('Sign in')),
          if (_index == 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Badge(
                label: Text('$cartCount'),
                isLabelVisible: cartCount > 0,
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () => _selectDestination(1),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectDestination,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          const ProductFeedView(),
          const CartView(),
          const MyOrdersView(),
          const AccountView(),
        ],
      ),
    );
  }
}

class ProductFeedView extends ConsumerStatefulWidget {
  const ProductFeedView({super.key});

  @override
  ConsumerState<ProductFeedView> createState() => _ProductFeedViewState();
}

class _ProductFeedViewState extends ConsumerState<ProductFeedView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);
    final query = _searchController.text.trim().toLowerCase();

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: SearchBar(
            controller: _searchController,
            hintText: 'Search products',
            leading: const Icon(Icons.search_rounded),
            onChanged: (_) => setState(() {}),
            elevation: WidgetStateProperty.all<double?>(0),
            backgroundColor: WidgetStateProperty.all<Color?>(
              Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            shape: WidgetStateProperty.all<OutlinedBorder?>(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            padding: WidgetStateProperty.all<EdgeInsetsGeometry?>(
              const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ),
        Expanded(
          child: productsState.when(
            data: (products) {
              final visible = query.isEmpty
                  ? products
                  : products
                        .where((p) => p.title.toLowerCase().contains(query))
                        .toList();
              if (visible.isEmpty) {
                return EmptyView(
                  icon: Icons.shopping_bag_outlined,
                  title: query.isEmpty ? 'No products yet' : 'No matches found',
                  message: query.isEmpty
                      ? 'Products added by the admin will appear here.'
                      : 'Try a different search term.',
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.66,
                ),
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final product = visible[index];
                  return ProductCard(
                    product: product,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProductDetailsScreen(productId: product.productId),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const LoadingView(message: 'Loading products…'),
            error: (error, _) => ErrorView(
              message: 'Could not load products: $error',
              onRetry: () => ref.invalidate(productsProvider),
            ),
          ),
        ),
      ],
    );
  }
}

class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final profileState = ref.watch(currentUserProfileProvider);
    final email = ref.watch(authStateProvider).value?.email ?? '';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 44,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                profileState.when(
                  data: (profile) => Column(
                    children: <Widget>[
                      Text(
                        profile?.name ?? 'Customer',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.phone ?? 'No phone number',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  loading: () => const LoadingView(),
                  error: (_, __) => Text(
                    'Could not load profile',
                    style: TextStyle(color: scheme.error),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Badge(
                  backgroundColor: scheme.secondaryContainer,
                  label: Text(
                    AppConstants.roleUser.toUpperCase(),
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: <Widget>[
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.secondaryContainer,
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                title: const Text('My orders'),
                subtitle: const Text('Track payments and delivery'),
                trailing: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyOrdersScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.secondaryContainer,
                  child: Icon(
                    Icons.location_on_outlined,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                title: const Text('My Location'),
                subtitle: Text(
                  profileState.value?.savedLocation?.address ??
                      'Set your default delivery address',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyLocationScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.tonalIcon(
          onPressed: () async {
            await ref.read(authServiceProvider).signOut();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil<void>(
              MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
              (_) => false,
            );
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
