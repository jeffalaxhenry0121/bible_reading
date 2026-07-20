abstract class Failure {
  const Failure(this.message);

  final String message;
}

class AssetLoadFailure extends Failure {
  const AssetLoadFailure(super.message);
}

class AssetParseFailure extends Failure {
  const AssetParseFailure(super.message);
}

class ChapterNotFoundFailure extends Failure {
  const ChapterNotFoundFailure(super.message);
}
