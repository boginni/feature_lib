import '../../domain/dto/entities/shortened_url_entity.dart';
import '../../domain/dto/params/shorten_url_params_entity.dart';

class ShortenUrlHistoryStore {
  final shortenedUrls = <ShortenedUrlEntity>[];

  List<ShortenedUrlEntity> latest(GetShortenedUrlHistoryParamsEntity params) {
    if (shortenedUrls.length < params.limit) {
      return shortenedUrls;
    }

    return shortenedUrls.sublist(0, params.limit);
  }
}
