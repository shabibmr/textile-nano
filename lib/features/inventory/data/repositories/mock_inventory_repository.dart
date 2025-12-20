import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/uom.dart';
import '../../domain/repositories/inventory_repository.dart';

class MockInventoryRepository implements InventoryRepository {
  final List<Uom> _uoms = [
    const Uom(id: '1', name: 'Meter', symbol: 'MTR'),
    const Uom(id: '2', name: 'Spool', symbol: 'SPL'),
    const Uom(id: '3', name: 'Unit', symbol: 'UNT'),
  ];

  late final List<Product> _products;

  MockInventoryRepository() {
    _products = [
      Product(
        id: '1',
        name: 'Cotton Fabric',
        description: 'High quality cotton fabric',
        uom: _uoms[0],
        salesPrice: 15.0,
        purchasePrice: 10.0,
        sku: 'COT-001',
        currentStock: 100,
        type: ProductType.salesGood,
        isActive: true,
      ),
      Product(
        id: '2',
        name: 'Silk Thread',
        description: 'Pure silk thread',
        uom: _uoms[1],
        salesPrice: 5.0,
        purchasePrice: 3.0,
        sku: 'SLK-001',
        currentStock: 50,
        type: ProductType.rawMaterial,
        isActive: true,
      ),
    ];
  }

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    return Right(_products);
  }

  @override
  Future<Either<Failure, Product>> getProduct(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final product = _products.firstWhere((p) => p.id == id);
      return Right(product);
    } catch (e) {
      return Left(ServerFailure('Product not found'));
    }
  }

  @override
  Future<Either<Failure, Product>> createProduct(Product product) async {
    await Future.delayed(const Duration(seconds: 1));
    // Manually copy since 'copyWith' might not update immutable fields correctly if not implemented for all
    // But assuming product is passed completely, we just assign ID.
    // However, Product structure is rigid. We'll simulate creating new instance with ID.
    final newProduct = Product(
      id: const Uuid().v4(),
      name: product.name,
      description: product.description,
      sku: product.sku,
      type: product.type,
      uom: product.uom,
      purchasePrice: product.purchasePrice,
      salesPrice: product.salesPrice,
      currentStock: product.currentStock,
      isActive: product.isActive,
    );
    _products.add(newProduct);
    return Right(newProduct);
  }

  @override
  Future<Either<Failure, Product>> updateProduct(Product product) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      return Right(product);
    }
    return Left(ServerFailure('Product not found'));
  }

  @override
  Future<Either<Failure, void>> deleteProduct(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _products.removeWhere((p) => p.id == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<Uom>>> getUoms() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_uoms);
  }

  @override
  Future<Either<Failure, Uom>> createUom(Uom uom) async {
    await Future.delayed(const Duration(seconds: 1));
    final newUom = Uom(
      id: const Uuid().v4(),
      name: uom.name,
      symbol: uom.symbol,
    );
    _uoms.add(newUom);
    return Right(newUom);
  }

  @override
  Future<Either<Failure, Uom>> updateUom(Uom uom) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _uoms.indexWhere((u) => u.id == uom.id);
    if (index != -1) {
      _uoms[index] = uom;
      return Right(uom);
    }
    return Left(ServerFailure('UOM not found'));
  }

  @override
  Future<Either<Failure, void>> deleteUom(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _uoms.removeWhere((u) => u.id == id);
    return const Right(null);
  }
}
