import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import 'claude_datasource.dart';

class ClaudeUsageRepositoryImpl implements AgentUsageRepository {
  const ClaudeUsageRepositoryImpl(this.claudeDatasource);

  final ClaudeDatasource claudeDatasource;

  @override
  Future<Result<List<UsageRecordEntity>>> records({
    required DateTime since,
  }) async {
    try {
      return Result.success(await claudeDatasource.usageRecords(since: since));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
