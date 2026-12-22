/// Resolves the Christmas schedule using the caller's local calendar date.
bool isChristmasSeason({DateTime? now, String? override}) {
  if (override == 'true') return true;
  if (override == 'false') return false;

  final date = (now ?? DateTime.now()).toLocal();
  return date.month == DateTime.december && date.day >= 20 && date.day <= 27;
}
