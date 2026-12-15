import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/products_cubit.dart';
import '../logic/products_state.dart';
import 'product_details_page.dart';
import 'widgets/product_tile.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: context.read<ProductsCubit>().search,
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) => switch (state) {
                ProductsLoading() =>
                  const Center(child: CircularProgressIndicator()),
                ProductsError() => _ErrorView(
                    message: state.message,
                    onRetry: () => context.read<ProductsCubit>().load(),
                  ),
                ProductsLoaded() => _ProductsList(state: state),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsList extends StatelessWidget {
  final ProductsLoaded state;
  const _ProductsList({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    final products = state.visible;

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: products.isEmpty
          // ListView keeps pull-to-refresh working on the empty state.
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(child: Text('No products found')),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return ProductTile(
                  product: p,
                  isFavorite: state.isFavorite(p.id),
                  onFavorite: () => cubit.toggleFavorite(p.id),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsPage(product: p),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}