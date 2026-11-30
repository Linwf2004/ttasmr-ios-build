// Flutter 3.x 的 foundation 里也有一个 Category 注解类，
// 与 model/topic.dart 的业务模型 Category 同名，这里隐藏掉框架那个。
import 'package:flutter/foundation.dart' hide Category;
import '../model/video.dart';
import '../model/topic.dart';
import '../model/comment.dart';
import '../model/model.dart';

/// 对应 package:ttasmr/providers/view_data.dart。
/// 缓存各 tab 的列表数据，配合 loading_more_list 做分页。
class ViewDataProvider extends ChangeNotifier {
  List<Video> recommendList = [];
  List<Video> recommendListV2 = [];
  List<Video> rankList = [];
  List<Topic> topicList = [];
  List<Category> categoryList = [];
  List<Comment> commentList = [];
  List<Message> messageList = [];

  int recommendPage = 1;
  int rankPage = 1;
  int topicPage = 1;
  bool loading = false;
  bool hasMore = true;

  void setRecommend(List<Video> v, {bool append = false}) {
    recommendList = append ? [...recommendList, ...v] : v;
    notifyListeners();
  }

  void setRank(List<Video> v, {bool append = false}) {
    rankList = append ? [...rankList, ...v] : v;
    notifyListeners();
  }

  void setTopics(List<Topic> v) {
    topicList = v;
    notifyListeners();
  }

  void setCategories(List<Category> v) {
    categoryList = v;
    notifyListeners();
  }

  void setComments(List<Comment> v) {
    commentList = v;
    notifyListeners();
  }

  void setLoading(bool v) {
    loading = v;
    notifyListeners();
  }

  void reset() {
    recommendPage = 1;
    rankPage = 1;
    topicPage = 1;
    hasMore = true;
    notifyListeners();
  }
}
