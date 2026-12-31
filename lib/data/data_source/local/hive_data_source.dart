import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constant/const_values.dart';
import '../../models/user_github_hive_model.dart';

class HiveDataSource {
  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserGithubHiveModelAdapter());
    }
    if (!Hive.isBoxOpen(ConstValues.userGithubBox)) {
      await Hive.openBox<UserGithubHiveModel>(ConstValues.userGithubBox);
    }
  }

  Box<UserGithubHiveModel> get userGithubBox =>
      Hive.box<UserGithubHiveModel>(ConstValues.userGithubBox);

  Stream<List<UserGithubHiveModel>> watchAllUsers() async* {
    yield userGithubBox.values.toList();
    yield* userGithubBox.watch().map((_) => userGithubBox.values.toList());
  }

  Stream<bool> watchContainsKey(int key) async* {
    yield userGithubBox.containsKey(key);
    yield* userGithubBox
        .watch(key: key)
        .map((_) => userGithubBox.containsKey(key));
  }
}
