/// 딥링크 데이터 모델
///
/// 네이티브 SDK에서 전달받은 딥링크 정보를 담습니다.
/// [linkId]는 서버 어트리뷰션을 위한 numeric link id입니다.
class DeepLinkData {
  final String path;
  final Map<String, String> params;
  final String? shortCode;
  final int? linkId;

  /// short code 뒤에 붙은 경로 값(최대 2칸).
  ///
  /// `/{slug}/{code}/A/B` 이면 `['A', 'B']`, 값이 없으면 null입니다.
  /// `params['_dynamic']`에는 같은 값이 `'A/B'`로 들어 있습니다.
  final List<String>? dynamicValues;

  const DeepLinkData({
    required this.path,
    this.params = const {},
    this.shortCode,
    this.linkId,
    this.dynamicValues,
  });

  @override
  String toString() =>
      'DeepLinkData(path: $path, params: $params, shortCode: $shortCode, linkId: $linkId, dynamicValues: $dynamicValues)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeepLinkData &&
          path == other.path &&
          shortCode == other.shortCode &&
          linkId == other.linkId &&
          _listsEqual(dynamicValues, other.dynamicValues) &&
          _mapsEqual(params, other.params);

  @override
  int get hashCode => Object.hash(
      path, shortCode, linkId, Object.hashAll(dynamicValues ?? const []));

  static bool _listsEqual(List<String>? a, List<String>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _mapsEqual(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}
