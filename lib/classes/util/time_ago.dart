import 'package:agros/main.dart';

String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  String format(String key, int n) => key.tr.replaceAll('%d', '$n');
  if (diff.inMinutes < 1) return 'just now'.tr;
  if (diff.inHours < 1) return format('%d min ago', diff.inMinutes);
  if (diff.inDays < 1) return format('%d h ago', diff.inHours);
  if (diff.inDays < 7) return format('%d d ago', diff.inDays);
  final local = time.toLocal();
  return '${local.day}.${local.month}.${local.year}.';
}
