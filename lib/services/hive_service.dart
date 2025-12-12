import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/saved_user_model.dart';

class SavedUserAdapter extends TypeAdapter<SavedUser> {
  @override
  final int typeId = 0;

  @override
  SavedUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedUser(
      id: fields[0] as String,
      customName: fields[1] as String,
      userJson: Map<String, dynamic>.from(fields[2] as Map),
      createdAt: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SavedUser obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customName)
      ..writeByte(2)
      ..write(obj.userJson)
      ..writeByte(3)
      ..write(obj.createdAt);
  }
}

class HiveService {
  static const String boxName = 'savedUsersBox';
  static Box<SavedUser>? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SavedUserAdapter());
    try {
      _box = await Hive.openBox<SavedUser>(boxName);
    } catch (e) {
      // Si hay un error al abrir la caja (datos corruptos o incompatibles),
      // eliminamos la caja y creamos una nueva
      await Hive.deleteBoxFromDisk(boxName);
      _box = await Hive.openBox<SavedUser>(boxName);
    }
  }

  static Box<SavedUser> get box {
    if (_box == null) {
      throw Exception('HiveService not initialized. Call init() first.');
    }
    return _box!;
  }

  static Future<void> saveUser(SavedUser user) async {
    await box.put(user.id, user);
  }

  static List<SavedUser> getAllUsers() {
    return box.values.toList();
  }

  static SavedUser? getUserById(String id) {
    return box.get(id);
  }

  static Future<void> deleteUser(String id) async {
    await box.delete(id);
  }

  static Future<void> clearAll() async {
    await box.clear();
  }
}

