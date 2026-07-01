enum SortOption {
  newest,
  author,
  category,
  alphabetical;

  String get label {
    switch (this) {
      case SortOption.newest:
        return 'Newest';
      case SortOption.author:
        return 'Author';
      case SortOption.category:
        return 'Category';
      case SortOption.alphabetical:
        return 'Alphabetical';
    }
  }
}
