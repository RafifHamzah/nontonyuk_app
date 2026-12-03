// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'show_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ShowModelAdapter extends TypeAdapter<ShowModel> {
  @override
  final typeId = 0;

  @override
  ShowModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ShowModel(
      id: (fields[0] as num).toInt(),
      name: fields[1] as String,
      genres: fields[2] == null ? const [] : (fields[2] as List).cast<String>(),
      status: fields[3] == null ? '' : fields[3] as String,
      language: fields[4] == null ? '' : fields[4] as String,
      premiered: fields[5] == null ? '' : fields[5] as String,
      rating: (fields[6] as num?)?.toDouble(),
      runtime: (fields[7] as num?)?.toInt(),
      imageMedium: fields[8] == null ? '' : fields[8] as String,
      imageOriginal: fields[9] == null ? '' : fields[9] as String,
      summary: fields[10] == null ? '' : fields[10] as String,
      network: fields[11] == null ? '' : fields[11] as String,
      scheduleTime: fields[12] == null ? '' : fields[12] as String,
      scheduleDays: fields[13] == null
          ? const []
          : (fields[13] as List).cast<String>(),
      officialSite: fields[14] == null ? '' : fields[14] as String,
      weight: fields[15] == null ? 0 : (fields[15] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, ShowModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.genres)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.language)
      ..writeByte(5)
      ..write(obj.premiered)
      ..writeByte(6)
      ..write(obj.rating)
      ..writeByte(7)
      ..write(obj.runtime)
      ..writeByte(8)
      ..write(obj.imageMedium)
      ..writeByte(9)
      ..write(obj.imageOriginal)
      ..writeByte(10)
      ..write(obj.summary)
      ..writeByte(11)
      ..write(obj.network)
      ..writeByte(12)
      ..write(obj.scheduleTime)
      ..writeByte(13)
      ..write(obj.scheduleDays)
      ..writeByte(14)
      ..write(obj.officialSite)
      ..writeByte(15)
      ..write(obj.weight);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShowModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
