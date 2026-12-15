import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../models/product_model.dart';

class ProductRepository {
  final Dio _dio;
  ProductRepository(this._dio);

  Future<List<Product>> getProducts() async {
    try {
      final res = await _dio.get('/products');
      return (res.data as List)
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Failure.fromDio(e);
    } catch (_) {
      throw const Failure('Unexpected error.');
    }
  }
}