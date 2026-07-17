import '../datasources/local/cart_local_data_source.dart';
import '../models/cart_line.dart';
import '../models/product.dart';

class CartRepository {
  CartRepository(this._localDataSource) {
    _lines.addAll(_localDataSource.loadLines());
  }

  final CartLocalDataSource _localDataSource;
  final List<CartLine> _lines = [];

  List<CartLine> get lines => List.unmodifiable(_lines);

  double get grandTotal =>
      _lines.fold(0.0, (sum, line) => sum + line.lineTotal);

  int get totalItemCount => _lines.fold(0, (sum, line) => sum + line.quantity);

  void _persist() => _localDataSource.saveLines(_lines);

  void addOrIncrement(Product product) {
    final i = _lines.indexWhere((l) => l.product.id == product.id);
    if (i >= 0) {
      final line = _lines[i];
      _lines[i] = line.copyWith(quantity: line.quantity + 1);
    } else {
      _lines.add(CartLine(product: product, quantity: 1));
    }
    _persist();
  }

  void increment(int productId) {
    final i = _lines.indexWhere((l) => l.product.id == productId);
    if (i < 0) return;
    final line = _lines[i];
    _lines[i] = line.copyWith(quantity: line.quantity + 1);
    _persist();
  }

  void decrement(int productId) {
    final i = _lines.indexWhere((l) => l.product.id == productId);
    if (i < 0) return;
    final line = _lines[i];
    if (line.quantity <= 1) {
      _lines.removeAt(i);
    } else {
      _lines[i] = line.copyWith(quantity: line.quantity - 1);
    }
    _persist();
  }

  void remove(int productId) {
    _lines.removeWhere((l) => l.product.id == productId);
    _persist();
  }

  void clear() {
    _lines.clear();
    _localDataSource.clearStorage();
  }
}
