import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/usage_record_entity.dart';

abstract interface class AgentUsageRepository {
  Future<Result<List<UsageRecordEntity>>> records({required DateTime since});
}
