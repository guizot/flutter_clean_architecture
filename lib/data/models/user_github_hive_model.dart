import 'package:hive/hive.dart';
import '../../domain/entities/user_github.dart';

class UserGithubHiveModel {
  const UserGithubHiveModel({
    this.id,
    this.login,
    this.avatarUrl,
    this.htmlUrl,
  });

  final int? id;
  final String? login;
  final String? avatarUrl;
  final String? htmlUrl;

  UserGithub toDomain() => UserGithub(
        id: id ?? 0,
        login: login ?? '',
        avatarUrl: avatarUrl ?? '',
        htmlUrl: htmlUrl ?? '',
      );

  factory UserGithubHiveModel.fromDomain(UserGithub entity) =>
      UserGithubHiveModel(
        id: entity.id,
        login: entity.login,
        avatarUrl: entity.avatarUrl,
        htmlUrl: entity.htmlUrl,
      );
}

class UserGithubHiveModelAdapter extends TypeAdapter<UserGithubHiveModel> {
  @override
  final int typeId = 1;

  @override
  UserGithubHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserGithubHiveModel(
      id: fields[0] as int?,
      login: fields[1] as String?,
      avatarUrl: fields[2] as String?,
      htmlUrl: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserGithubHiveModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.login)
      ..writeByte(2)
      ..write(obj.avatarUrl)
      ..writeByte(3)
      ..write(obj.htmlUrl);
  }
}
