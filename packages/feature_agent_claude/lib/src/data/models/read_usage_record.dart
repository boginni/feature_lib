import 'package:feature_agent/feature_agent.dart';

class ReadUsageRecord {
  const ReadUsageRecord({
    required this.path,
    required this.offset,
    this.usage = const [],
  });

  final String path;
  final int offset;
  final List<UsageRecordEntity> usage;
}
