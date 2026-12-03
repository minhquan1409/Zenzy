class Paginated<T> {
  final List<T> items;
  final String? nextCursor;

  const Paginated({
    required this.items,
    this.nextCursor,
  });

  bool get hasMore => nextCursor != null && nextCursor!.isNotEmpty;

  factory Paginated.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonItem, {
    String cursorKey = 'next_cursor',
  }) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return Paginated(
      items: rawItems
          .map((e) => fromJsonItem(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json[cursorKey] as String?,
    );
  }
}