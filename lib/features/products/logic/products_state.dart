import 'package:equatable/equatable.dart';
import '../data/models/product_model.dart';

sealed class ProductsState extends Equatable {
  const ProductsState();
  @override
  List<Object?> get props => [];
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsError extends ProductsState {
  final String message;
  const ProductsError(this.message);
  @override
  List<Object?> get props => [message];
}

class ProductsLoaded extends ProductsState {
  final List<Product> all;
  final String query;
  final Set<int> favorites;

  const ProductsLoaded({
    required this.all,
    this.query = '',
    this.favorites = const {},
  });

  /// Filtered list derived from `all` and `query`.
  List<Product> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((p) => p.title.toLowerCase().contains(q)).toList();
  }

  bool isFavorite(int id) => favorites.contains(id);

  ProductsLoaded copyWith({
    List<Product>? all,
    String? query,
    Set<int>? favorites,
  }) =>
      ProductsLoaded(
        all: all ?? this.all,
        query: query ?? this.query,
        favorites: favorites ?? this.favorites,
      );

  @override
  List<Object?> get props => [all, query, favorites];
}