// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuestionAdapter extends TypeAdapter<QuestionModelHive> {
  @override
  final int typeId = 2;

  @override
  QuestionModelHive read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuestionModelHive(
      id: fields[0] as String,
      text: fields[1] as String,
      type: fields[2] as QuestionType,
      answer: fields[3] as String,
      options: (fields[4] as List?)?.cast<String>(),
      points: fields[5] as int?,
      source: fields[6] as QuestionSource? ?? QuestionSource.manual,
    );
  }

  @override
  void write(BinaryWriter writer, QuestionModelHive obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.answer)
      ..writeByte(4)
      ..write(obj.options)
      ..writeByte(5)
      ..write(obj.points)
      ..writeByte(6)
      ..write(obj.source);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class QuestionTypeAdapter extends TypeAdapter<QuestionType> {
  @override
  final int typeId = 1;

  @override
  QuestionType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return QuestionType.mcq;
      case 1:
        return QuestionType.shortAnswer;
      case 2:
        return QuestionType.trueFalse;
      default:
        return QuestionType.mcq;
    }
  }

  @override
  void write(BinaryWriter writer, QuestionType obj) {
    switch (obj) {
      case QuestionType.mcq:
        writer.writeByte(0);
        break;
      case QuestionType.shortAnswer:
        writer.writeByte(1);
        break;
      case QuestionType.trueFalse:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class QuestionSourceAdapter extends TypeAdapter<QuestionSource> {
  @override
  final int typeId = 3;

  @override
  QuestionSource read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return QuestionSource.manual;
      case 1:
        return QuestionSource.ai;
      case 2:
        return QuestionSource.bank;
      default:
        return QuestionSource.manual;
    }
  }

  @override
  void write(BinaryWriter writer, QuestionSource obj) {
    switch (obj) {
      case QuestionSource.manual:
        writer.writeByte(0);
        break;
      case QuestionSource.ai:
        writer.writeByte(1);
        break;
      case QuestionSource.bank:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionSourceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
