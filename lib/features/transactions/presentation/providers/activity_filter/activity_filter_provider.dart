import 'package:nexo/features/transactions/domain/services/transaction_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'activity_filter_provider.g.dart';

/// Filtro de Actividad; se conserva al cambiar de pestaña.
@Riverpod(keepAlive: true)
class ActivityFilterController extends _$ActivityFilterController {
  @override
  TransactionFilter build() => const TransactionFilter();

  // El estado es el filtro entero: se reemplaza con cada cambio.
  void set(TransactionFilter filter) => state = filter;
}
