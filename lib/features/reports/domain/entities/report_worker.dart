import 'trade.dart';

/// عدد العمال في مهنة واحدة داخل تقرير يومي.
class ReportWorker {
  const ReportWorker({required this.trade, required this.count});

  final Trade trade;
  final int count;
}
