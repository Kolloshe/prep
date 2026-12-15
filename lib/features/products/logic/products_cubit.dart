import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/failures.dart';
import '../data/repositories/product_repository.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final ProductRepository _repo;
  Timer? _debounce;

  ProductsCubit(this._repo) : super(const ProductsLoading());

  Future<void> load() async {
    // Keep favorites across refreshes.
    final favorites =
        state is ProductsLoaded ? (state as ProductsLoaded).favorites : <int>{};

    // Show the spinner only on the first load; pull-to-refresh has its own.
    if (state is! ProductsLoaded) emit(const ProductsLoading());

    try {
      final products = await _repo.getProducts();
      emit(ProductsLoaded(all: products, favorites: favorites));
    } on Failure catch (f) {
      emit(ProductsError(f.message));
    } catch (_) {
      emit(const ProductsError('Unexpected error.'));
    }
  }

  /// Call this from onChanged of the search field. Debounced by 400 ms.
  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final s = state;
      if (s is ProductsLoaded) emit(s.copyWith(query: query));
    });
  }

  void toggleFavorite(int id) {
    final s = state;
    if (s is! ProductsLoaded) return;
    final favs = Set<int>.from(s.favorites);
    favs.contains(id) ? favs.remove(id) : favs.add(id);
    emit(s.copyWith(favorites: favs));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}