import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/dio_client.dart';
import 'features/products/data/repositories/product_repository.dart';
import 'features/products/logic/products_cubit.dart';
import 'features/products/ui/products_page.dart';

void main() {
  final repo = ProductRepository(DioClient.create());
  runApp(App(repo: repo));
}

class App extends StatelessWidget {
  final ProductRepository repo;
  const App({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Products',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: BlocProvider(
        create: (_) => ProductsCubit(repo)..load(),
        child: const ProductsPage(),
      ),
    );
  }
}