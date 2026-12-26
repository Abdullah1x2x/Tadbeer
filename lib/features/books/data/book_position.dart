import '../../../data/storage/user_data_store.dart';
import '../../continue/last_activity.dart';

/// موضع القراءة في كل كتاب على حدة، فيُفتح حيث تُرك من أي مكان.
class BookPosition {
  /// الفصل، أو صفحة PDF (من 0).
  final int index;

  /// موضع التمرير داخل الفصل، من 0 إلى 1؛ نسبةً، فيصلح لأي شاشة.
  final double scroll;

  const BookPosition(this.index, [this.scroll = 0]);

  static const _key = 'book_positions';

  /// الموضع المحفوظ للكتاب [bookId]، أو بدايته.
  static BookPosition of(String bookId) {
    final saved = UserDataStore.instance.featureState(_key)[bookId];
    if (saved is Map) {
      return BookPosition(
        (saved['index'] as num?)?.toInt() ?? 0,
        (saved['scroll'] as num?)?.toDouble() ?? 0,
      );
    }
    // من قرأ قبل حفظ موضع كل كتاب: موضعه في «أكمل من حيث توقفت».
    for (final a in LastActivityStore.recent()) {
      if (a.kind == ActivityKind.book && a.ref == bookId) {
        return BookPosition(a.position);
      }
    }
    return const BookPosition(0);
  }

  static Future<void> save(String bookId, BookPosition position) {
    final state = UserDataStore.instance.featureState(_key);
    final previous = state[bookId];
    if (previous is Map &&
        previous['index'] == position.index &&
        previous['scroll'] == position.scroll) {
      return Future.value();
    }
    state[bookId] = {'index': position.index, 'scroll': position.scroll};
    return UserDataStore.instance.saveFeatureState(_key, state);
  }
}
