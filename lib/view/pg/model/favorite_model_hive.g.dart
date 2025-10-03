// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_model_hive.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavoriteModelHiveAdapter extends TypeAdapter<FavoriteModelHive> {
  @override
  final int typeId = 1;

  @override
  FavoriteModelHive read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteModelHive(
      propertyId: fields[0] as int,
      propertyName: fields[1] as String,
      area: fields[2] as String,
      rent: fields[3] as String,
      rating: fields[4] as String,
      image: fields[5] as String,
      shareLink: fields[6] as String,
      roomCategory: (fields[7] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteModelHive obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.propertyId)
      ..writeByte(1)
      ..write(obj.propertyName)
      ..writeByte(2)
      ..write(obj.area)
      ..writeByte(3)
      ..write(obj.rent)
      ..writeByte(4)
      ..write(obj.rating)
      ..writeByte(5)
      ..write(obj.image)
      ..writeByte(6)
      ..write(obj.shareLink)
      ..writeByte(7)
      ..write(obj.roomCategory);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteModelHiveAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
