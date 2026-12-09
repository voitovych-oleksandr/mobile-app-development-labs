class OutageDraft {
  const OutageDraft({required this.start, required this.end, this.id});

  /// null для нового відключення.
  final String? id;
  final String start;
  final String end;
}
