/// Maps a product name to the member skill needed to make it, or `null` when
/// the product does not clearly need one skill.
String? inferSkillForProduct(String? product) {
  if (product == null || product.trim().isEmpty) return null;
  final lower = product.toLowerCase();
  if (lower.contains('basket') ||
      lower.contains('palm') ||
      lower.contains('weave') ||
      lower.contains('கூடை')) {
    return 'weaving';
  }
  if (lower.contains('cut')) return 'cutting';
  if (lower.contains('pack')) return 'packing';
  if (lower.contains('bag') ||
      lower.contains('mask') ||
      lower.contains('stitch') ||
      lower.contains('பை')) {
    return 'stitching';
  }
  return null;
}
