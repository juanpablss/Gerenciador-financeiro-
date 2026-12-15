import 'package:money_tree/services/financas_service.dart';
import 'package:money_tree/ui/app.dart';

/// ponto de entrada do MoneyTree
Future<void> main() async {
  final service = FinancasService();
  final app = App(service);

  try {
    await app.executar();
  } catch (e) {
    print('\n  ! O programa parou: $e');
  }
}
