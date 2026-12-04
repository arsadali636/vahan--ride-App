/// Feed categories mapped strictly to verified backend `post_type` values:
/// CASE, ARTICLE, PHOTO, UPDATE.
enum FeedCategory {
  all(label: 'All Posts', postType: null),
  clinicalCases(label: 'Clinical Cases', postType: 'CASE'),
  researchArticles(label: 'Research & Articles', postType: 'ARTICLE'),
  mediaScans(label: 'Media & Scans', postType: 'PHOTO'),
  updates(label: 'Updates', postType: 'UPDATE');

  final String label;
  final String? postType;

  const FeedCategory({required this.label, this.postType});
}
