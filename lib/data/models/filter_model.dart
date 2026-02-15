import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/data/models/tag_model.dart';

class FilterData {
  final List<Tag> tags;
  final List<Category> categories;

  FilterData({required this.tags, required this.categories});
}
