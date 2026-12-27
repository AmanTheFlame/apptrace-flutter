/// Data for one [CommonTabBar] entry. Mirrors Android's `CommonTabItem`.
class CommonTabItem {
  final String label;
  final int? count;
  final bool enabled;

  const CommonTabItem({required this.label, this.count, this.enabled = true});
}
