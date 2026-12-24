// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CoursesTable extends Courses with TableInfo<$CoursesTable, CourseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoursesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CourseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
    );
  }

  @override
  $CoursesTable createAlias(String alias) {
    return $CoursesTable(attachedDatabase, alias);
  }
}

class CourseRow extends DataClass implements Insertable<CourseRow> {
  final String id;
  final String title;
  const CourseRow({required this.id, required this.title});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    return map;
  }

  CoursesCompanion toCompanion(bool nullToAbsent) {
    return CoursesCompanion(id: Value(id), title: Value(title));
  }

  factory CourseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
    };
  }

  CourseRow copyWith({String? id, String? title}) =>
      CourseRow(id: id ?? this.id, title: title ?? this.title);
  CourseRow copyWithCompanion(CoursesCompanion data) {
    return CourseRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseRow(')
          ..write('id: $id, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseRow && other.id == this.id && other.title == this.title);
}

class CoursesCompanion extends UpdateCompanion<CourseRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> rowid;
  const CoursesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoursesCompanion.insert({
    required String id,
    required String title,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<CourseRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoursesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? rowid,
  }) {
    return CoursesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoursesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitsTable extends Units with TableInfo<$UnitsTable, UnitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES courses (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    position,
    stage,
    icon,
    title,
    subtitle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'units';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    } else if (isInserting) {
      context.missing(_subtitleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UnitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
    );
  }

  @override
  $UnitsTable createAlias(String alias) {
    return $UnitsTable(attachedDatabase, alias);
  }
}

class UnitRow extends DataClass implements Insertable<UnitRow> {
  final String id;
  final String courseId;
  final int position;
  final String stage;

  /// Names the picture for lessons that have no character to show.
  final String? icon;
  final String title;
  final String subtitle;
  const UnitRow({
    required this.id,
    required this.courseId,
    required this.position,
    required this.stage,
    this.icon,
    required this.title,
    required this.subtitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['position'] = Variable<int>(position);
    map['stage'] = Variable<String>(stage);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    return map;
  }

  UnitsCompanion toCompanion(bool nullToAbsent) {
    return UnitsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      position: Value(position),
      stage: Value(stage),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      title: Value(title),
      subtitle: Value(subtitle),
    );
  }

  factory UnitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnitRow(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      position: serializer.fromJson<int>(json['position']),
      stage: serializer.fromJson<String>(json['stage']),
      icon: serializer.fromJson<String?>(json['icon']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'position': serializer.toJson<int>(position),
      'stage': serializer.toJson<String>(stage),
      'icon': serializer.toJson<String?>(icon),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
    };
  }

  UnitRow copyWith({
    String? id,
    String? courseId,
    int? position,
    String? stage,
    Value<String?> icon = const Value.absent(),
    String? title,
    String? subtitle,
  }) => UnitRow(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    position: position ?? this.position,
    stage: stage ?? this.stage,
    icon: icon.present ? icon.value : this.icon,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
  );
  UnitRow copyWithCompanion(UnitsCompanion data) {
    return UnitRow(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      position: data.position.present ? data.position.value : this.position,
      stage: data.stage.present ? data.stage.value : this.stage,
      icon: data.icon.present ? data.icon.value : this.icon,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnitRow(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('position: $position, ')
          ..write('stage: $stage, ')
          ..write('icon: $icon, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, courseId, position, stage, icon, title, subtitle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnitRow &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.position == this.position &&
          other.stage == this.stage &&
          other.icon == this.icon &&
          other.title == this.title &&
          other.subtitle == this.subtitle);
}

class UnitsCompanion extends UpdateCompanion<UnitRow> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<int> position;
  final Value<String> stage;
  final Value<String?> icon;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<int> rowid;
  const UnitsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.position = const Value.absent(),
    this.stage = const Value.absent(),
    this.icon = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitsCompanion.insert({
    required String id,
    required String courseId,
    required int position,
    required String stage,
    this.icon = const Value.absent(),
    required String title,
    required String subtitle,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       position = Value(position),
       stage = Value(stage),
       title = Value(title),
       subtitle = Value(subtitle);
  static Insertable<UnitRow> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<int>? position,
    Expression<String>? stage,
    Expression<String>? icon,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (position != null) 'position': position,
      if (stage != null) 'stage': stage,
      if (icon != null) 'icon': icon,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitsCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<int>? position,
    Value<String>? stage,
    Value<String?>? icon,
    Value<String>? title,
    Value<String>? subtitle,
    Value<int>? rowid,
  }) {
    return UnitsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      position: position ?? this.position,
      stage: stage ?? this.stage,
      icon: icon ?? this.icon,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('position: $position, ')
          ..write('stage: $stage, ')
          ..write('icon: $icon, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LessonsTable extends Lessons with TableInfo<$LessonsTable, LessonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES units (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpRewardMeta = const VerificationMeta(
    'xpReward',
  );
  @override
  late final GeneratedColumn<int> xpReward = GeneratedColumn<int>(
    'xp_reward',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    unitId,
    position,
    title,
    subtitle,
    xpReward,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    } else if (isInserting) {
      context.missing(_subtitleMeta);
    }
    if (data.containsKey('xp_reward')) {
      context.handle(
        _xpRewardMeta,
        xpReward.isAcceptableOrUnknown(data['xp_reward']!, _xpRewardMeta),
      );
    } else if (isInserting) {
      context.missing(_xpRewardMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      xpReward: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_reward'],
      )!,
    );
  }

  @override
  $LessonsTable createAlias(String alias) {
    return $LessonsTable(attachedDatabase, alias);
  }
}

class LessonRow extends DataClass implements Insertable<LessonRow> {
  final String id;
  final String unitId;
  final int position;
  final String title;
  final String subtitle;
  final int xpReward;
  const LessonRow({
    required this.id,
    required this.unitId,
    required this.position,
    required this.title,
    required this.subtitle,
    required this.xpReward,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unit_id'] = Variable<String>(unitId);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['xp_reward'] = Variable<int>(xpReward);
    return map;
  }

  LessonsCompanion toCompanion(bool nullToAbsent) {
    return LessonsCompanion(
      id: Value(id),
      unitId: Value(unitId),
      position: Value(position),
      title: Value(title),
      subtitle: Value(subtitle),
      xpReward: Value(xpReward),
    );
  }

  factory LessonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonRow(
      id: serializer.fromJson<String>(json['id']),
      unitId: serializer.fromJson<String>(json['unitId']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      xpReward: serializer.fromJson<int>(json['xpReward']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unitId': serializer.toJson<String>(unitId),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'xpReward': serializer.toJson<int>(xpReward),
    };
  }

  LessonRow copyWith({
    String? id,
    String? unitId,
    int? position,
    String? title,
    String? subtitle,
    int? xpReward,
  }) => LessonRow(
    id: id ?? this.id,
    unitId: unitId ?? this.unitId,
    position: position ?? this.position,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    xpReward: xpReward ?? this.xpReward,
  );
  LessonRow copyWithCompanion(LessonsCompanion data) {
    return LessonRow(
      id: data.id.present ? data.id.value : this.id,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      xpReward: data.xpReward.present ? data.xpReward.value : this.xpReward,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonRow(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('xpReward: $xpReward')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, unitId, position, title, subtitle, xpReward);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonRow &&
          other.id == this.id &&
          other.unitId == this.unitId &&
          other.position == this.position &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.xpReward == this.xpReward);
}

class LessonsCompanion extends UpdateCompanion<LessonRow> {
  final Value<String> id;
  final Value<String> unitId;
  final Value<int> position;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<int> xpReward;
  final Value<int> rowid;
  const LessonsCompanion({
    this.id = const Value.absent(),
    this.unitId = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.xpReward = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonsCompanion.insert({
    required String id,
    required String unitId,
    required int position,
    required String title,
    required String subtitle,
    required int xpReward,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unitId = Value(unitId),
       position = Value(position),
       title = Value(title),
       subtitle = Value(subtitle),
       xpReward = Value(xpReward);
  static Insertable<LessonRow> custom({
    Expression<String>? id,
    Expression<String>? unitId,
    Expression<int>? position,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<int>? xpReward,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unitId != null) 'unit_id': unitId,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (xpReward != null) 'xp_reward': xpReward,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonsCompanion copyWith({
    Value<String>? id,
    Value<String>? unitId,
    Value<int>? position,
    Value<String>? title,
    Value<String>? subtitle,
    Value<int>? xpReward,
    Value<int>? rowid,
  }) {
    return LessonsCompanion(
      id: id ?? this.id,
      unitId: unitId ?? this.unitId,
      position: position ?? this.position,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      xpReward: xpReward ?? this.xpReward,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (xpReward.present) {
      map['xp_reward'] = Variable<int>(xpReward.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonsCompanion(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('xpReward: $xpReward, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KanaCharactersTable extends KanaCharacters
    with TableInfo<$KanaCharactersTable, KanaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KanaCharactersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _characterMeta = const VerificationMeta(
    'character',
  );
  @override
  late final GeneratedColumn<String> character = GeneratedColumn<String>(
    'character',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scriptMeta = const VerificationMeta('script');
  @override
  late final GeneratedColumn<String> script = GeneratedColumn<String>(
    'script',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    character,
    script,
    romaji,
    lessonId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kana_characters';
  @override
  VerificationContext validateIntegrity(
    Insertable<KanaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('character')) {
      context.handle(
        _characterMeta,
        character.isAcceptableOrUnknown(data['character']!, _characterMeta),
      );
    } else if (isInserting) {
      context.missing(_characterMeta);
    }
    if (data.containsKey('script')) {
      context.handle(
        _scriptMeta,
        script.isAcceptableOrUnknown(data['script']!, _scriptMeta),
      );
    } else if (isInserting) {
      context.missing(_scriptMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {character};
  @override
  KanaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KanaRow(
      character: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character'],
      )!,
      script: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}script'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $KanaCharactersTable createAlias(String alias) {
    return $KanaCharactersTable(attachedDatabase, alias);
  }
}

class KanaRow extends DataClass implements Insertable<KanaRow> {
  final String character;
  final String script;
  final String romaji;
  final String lessonId;
  final int position;
  const KanaRow({
    required this.character,
    required this.script,
    required this.romaji,
    required this.lessonId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['character'] = Variable<String>(character);
    map['script'] = Variable<String>(script);
    map['romaji'] = Variable<String>(romaji);
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    return map;
  }

  KanaCharactersCompanion toCompanion(bool nullToAbsent) {
    return KanaCharactersCompanion(
      character: Value(character),
      script: Value(script),
      romaji: Value(romaji),
      lessonId: Value(lessonId),
      position: Value(position),
    );
  }

  factory KanaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KanaRow(
      character: serializer.fromJson<String>(json['character']),
      script: serializer.fromJson<String>(json['script']),
      romaji: serializer.fromJson<String>(json['romaji']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'character': serializer.toJson<String>(character),
      'script': serializer.toJson<String>(script),
      'romaji': serializer.toJson<String>(romaji),
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
    };
  }

  KanaRow copyWith({
    String? character,
    String? script,
    String? romaji,
    String? lessonId,
    int? position,
  }) => KanaRow(
    character: character ?? this.character,
    script: script ?? this.script,
    romaji: romaji ?? this.romaji,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
  );
  KanaRow copyWithCompanion(KanaCharactersCompanion data) {
    return KanaRow(
      character: data.character.present ? data.character.value : this.character,
      script: data.script.present ? data.script.value : this.script,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KanaRow(')
          ..write('character: $character, ')
          ..write('script: $script, ')
          ..write('romaji: $romaji, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(character, script, romaji, lessonId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KanaRow &&
          other.character == this.character &&
          other.script == this.script &&
          other.romaji == this.romaji &&
          other.lessonId == this.lessonId &&
          other.position == this.position);
}

class KanaCharactersCompanion extends UpdateCompanion<KanaRow> {
  final Value<String> character;
  final Value<String> script;
  final Value<String> romaji;
  final Value<String> lessonId;
  final Value<int> position;
  final Value<int> rowid;
  const KanaCharactersCompanion({
    this.character = const Value.absent(),
    this.script = const Value.absent(),
    this.romaji = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KanaCharactersCompanion.insert({
    required String character,
    required String script,
    required String romaji,
    required String lessonId,
    required int position,
    this.rowid = const Value.absent(),
  }) : character = Value(character),
       script = Value(script),
       romaji = Value(romaji),
       lessonId = Value(lessonId),
       position = Value(position);
  static Insertable<KanaRow> custom({
    Expression<String>? character,
    Expression<String>? script,
    Expression<String>? romaji,
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (character != null) 'character': character,
      if (script != null) 'script': script,
      if (romaji != null) 'romaji': romaji,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KanaCharactersCompanion copyWith({
    Value<String>? character,
    Value<String>? script,
    Value<String>? romaji,
    Value<String>? lessonId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return KanaCharactersCompanion(
      character: character ?? this.character,
      script: script ?? this.script,
      romaji: romaji ?? this.romaji,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (character.present) {
      map['character'] = Variable<String>(character.value);
    }
    if (script.present) {
      map['script'] = Variable<String>(script.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KanaCharactersCompanion(')
          ..write('character: $character, ')
          ..write('script: $script, ')
          ..write('romaji: $romaji, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VocabularyTable extends Vocabulary
    with TableInfo<$VocabularyTable, WordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabularyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _japaneseMeta = const VerificationMeta(
    'japanese',
  );
  @override
  late final GeneratedColumn<String> japanese = GeneratedColumn<String>(
    'japanese',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleJapaneseMeta = const VerificationMeta(
    'exampleJapanese',
  );
  @override
  late final GeneratedColumn<String> exampleJapanese = GeneratedColumn<String>(
    'example_japanese',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleReadingMeta = const VerificationMeta(
    'exampleReading',
  );
  @override
  late final GeneratedColumn<String> exampleReading = GeneratedColumn<String>(
    'example_reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleRomajiMeta = const VerificationMeta(
    'exampleRomaji',
  );
  @override
  late final GeneratedColumn<String> exampleRomaji = GeneratedColumn<String>(
    'example_romaji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleEnglishMeta = const VerificationMeta(
    'exampleEnglish',
  );
  @override
  late final GeneratedColumn<String> exampleEnglish = GeneratedColumn<String>(
    'example_english',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    japanese,
    reading,
    romaji,
    english,
    exampleJapanese,
    exampleReading,
    exampleRomaji,
    exampleEnglish,
    lessonId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocabulary';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('japanese')) {
      context.handle(
        _japaneseMeta,
        japanese.isAcceptableOrUnknown(data['japanese']!, _japaneseMeta),
      );
    } else if (isInserting) {
      context.missing(_japaneseMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('example_japanese')) {
      context.handle(
        _exampleJapaneseMeta,
        exampleJapanese.isAcceptableOrUnknown(
          data['example_japanese']!,
          _exampleJapaneseMeta,
        ),
      );
    }
    if (data.containsKey('example_reading')) {
      context.handle(
        _exampleReadingMeta,
        exampleReading.isAcceptableOrUnknown(
          data['example_reading']!,
          _exampleReadingMeta,
        ),
      );
    }
    if (data.containsKey('example_romaji')) {
      context.handle(
        _exampleRomajiMeta,
        exampleRomaji.isAcceptableOrUnknown(
          data['example_romaji']!,
          _exampleRomajiMeta,
        ),
      );
    }
    if (data.containsKey('example_english')) {
      context.handle(
        _exampleEnglishMeta,
        exampleEnglish.isAcceptableOrUnknown(
          data['example_english']!,
          _exampleEnglishMeta,
        ),
      );
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      japanese: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}japanese'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      exampleJapanese: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_japanese'],
      ),
      exampleReading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_reading'],
      ),
      exampleRomaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_romaji'],
      ),
      exampleEnglish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_english'],
      ),
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $VocabularyTable createAlias(String alias) {
    return $VocabularyTable(attachedDatabase, alias);
  }
}

class WordRow extends DataClass implements Insertable<WordRow> {
  final String id;
  final String japanese;

  /// Kana only, with spaces between words.
  final String reading;
  final String romaji;
  final String english;
  final String? exampleJapanese;
  final String? exampleReading;
  final String? exampleRomaji;
  final String? exampleEnglish;
  final String lessonId;
  final int position;
  const WordRow({
    required this.id,
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
    this.exampleJapanese,
    this.exampleReading,
    this.exampleRomaji,
    this.exampleEnglish,
    required this.lessonId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['japanese'] = Variable<String>(japanese);
    map['reading'] = Variable<String>(reading);
    map['romaji'] = Variable<String>(romaji);
    map['english'] = Variable<String>(english);
    if (!nullToAbsent || exampleJapanese != null) {
      map['example_japanese'] = Variable<String>(exampleJapanese);
    }
    if (!nullToAbsent || exampleReading != null) {
      map['example_reading'] = Variable<String>(exampleReading);
    }
    if (!nullToAbsent || exampleRomaji != null) {
      map['example_romaji'] = Variable<String>(exampleRomaji);
    }
    if (!nullToAbsent || exampleEnglish != null) {
      map['example_english'] = Variable<String>(exampleEnglish);
    }
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    return map;
  }

  VocabularyCompanion toCompanion(bool nullToAbsent) {
    return VocabularyCompanion(
      id: Value(id),
      japanese: Value(japanese),
      reading: Value(reading),
      romaji: Value(romaji),
      english: Value(english),
      exampleJapanese: exampleJapanese == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleJapanese),
      exampleReading: exampleReading == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleReading),
      exampleRomaji: exampleRomaji == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleRomaji),
      exampleEnglish: exampleEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleEnglish),
      lessonId: Value(lessonId),
      position: Value(position),
    );
  }

  factory WordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordRow(
      id: serializer.fromJson<String>(json['id']),
      japanese: serializer.fromJson<String>(json['japanese']),
      reading: serializer.fromJson<String>(json['reading']),
      romaji: serializer.fromJson<String>(json['romaji']),
      english: serializer.fromJson<String>(json['english']),
      exampleJapanese: serializer.fromJson<String?>(json['exampleJapanese']),
      exampleReading: serializer.fromJson<String?>(json['exampleReading']),
      exampleRomaji: serializer.fromJson<String?>(json['exampleRomaji']),
      exampleEnglish: serializer.fromJson<String?>(json['exampleEnglish']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'japanese': serializer.toJson<String>(japanese),
      'reading': serializer.toJson<String>(reading),
      'romaji': serializer.toJson<String>(romaji),
      'english': serializer.toJson<String>(english),
      'exampleJapanese': serializer.toJson<String?>(exampleJapanese),
      'exampleReading': serializer.toJson<String?>(exampleReading),
      'exampleRomaji': serializer.toJson<String?>(exampleRomaji),
      'exampleEnglish': serializer.toJson<String?>(exampleEnglish),
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
    };
  }

  WordRow copyWith({
    String? id,
    String? japanese,
    String? reading,
    String? romaji,
    String? english,
    Value<String?> exampleJapanese = const Value.absent(),
    Value<String?> exampleReading = const Value.absent(),
    Value<String?> exampleRomaji = const Value.absent(),
    Value<String?> exampleEnglish = const Value.absent(),
    String? lessonId,
    int? position,
  }) => WordRow(
    id: id ?? this.id,
    japanese: japanese ?? this.japanese,
    reading: reading ?? this.reading,
    romaji: romaji ?? this.romaji,
    english: english ?? this.english,
    exampleJapanese: exampleJapanese.present
        ? exampleJapanese.value
        : this.exampleJapanese,
    exampleReading: exampleReading.present
        ? exampleReading.value
        : this.exampleReading,
    exampleRomaji: exampleRomaji.present
        ? exampleRomaji.value
        : this.exampleRomaji,
    exampleEnglish: exampleEnglish.present
        ? exampleEnglish.value
        : this.exampleEnglish,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
  );
  WordRow copyWithCompanion(VocabularyCompanion data) {
    return WordRow(
      id: data.id.present ? data.id.value : this.id,
      japanese: data.japanese.present ? data.japanese.value : this.japanese,
      reading: data.reading.present ? data.reading.value : this.reading,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      english: data.english.present ? data.english.value : this.english,
      exampleJapanese: data.exampleJapanese.present
          ? data.exampleJapanese.value
          : this.exampleJapanese,
      exampleReading: data.exampleReading.present
          ? data.exampleReading.value
          : this.exampleReading,
      exampleRomaji: data.exampleRomaji.present
          ? data.exampleRomaji.value
          : this.exampleRomaji,
      exampleEnglish: data.exampleEnglish.present
          ? data.exampleEnglish.value
          : this.exampleEnglish,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordRow(')
          ..write('id: $id, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('exampleJapanese: $exampleJapanese, ')
          ..write('exampleReading: $exampleReading, ')
          ..write('exampleRomaji: $exampleRomaji, ')
          ..write('exampleEnglish: $exampleEnglish, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    japanese,
    reading,
    romaji,
    english,
    exampleJapanese,
    exampleReading,
    exampleRomaji,
    exampleEnglish,
    lessonId,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordRow &&
          other.id == this.id &&
          other.japanese == this.japanese &&
          other.reading == this.reading &&
          other.romaji == this.romaji &&
          other.english == this.english &&
          other.exampleJapanese == this.exampleJapanese &&
          other.exampleReading == this.exampleReading &&
          other.exampleRomaji == this.exampleRomaji &&
          other.exampleEnglish == this.exampleEnglish &&
          other.lessonId == this.lessonId &&
          other.position == this.position);
}

class VocabularyCompanion extends UpdateCompanion<WordRow> {
  final Value<String> id;
  final Value<String> japanese;
  final Value<String> reading;
  final Value<String> romaji;
  final Value<String> english;
  final Value<String?> exampleJapanese;
  final Value<String?> exampleReading;
  final Value<String?> exampleRomaji;
  final Value<String?> exampleEnglish;
  final Value<String> lessonId;
  final Value<int> position;
  final Value<int> rowid;
  const VocabularyCompanion({
    this.id = const Value.absent(),
    this.japanese = const Value.absent(),
    this.reading = const Value.absent(),
    this.romaji = const Value.absent(),
    this.english = const Value.absent(),
    this.exampleJapanese = const Value.absent(),
    this.exampleReading = const Value.absent(),
    this.exampleRomaji = const Value.absent(),
    this.exampleEnglish = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VocabularyCompanion.insert({
    required String id,
    required String japanese,
    required String reading,
    required String romaji,
    required String english,
    this.exampleJapanese = const Value.absent(),
    this.exampleReading = const Value.absent(),
    this.exampleRomaji = const Value.absent(),
    this.exampleEnglish = const Value.absent(),
    required String lessonId,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       japanese = Value(japanese),
       reading = Value(reading),
       romaji = Value(romaji),
       english = Value(english),
       lessonId = Value(lessonId),
       position = Value(position);
  static Insertable<WordRow> custom({
    Expression<String>? id,
    Expression<String>? japanese,
    Expression<String>? reading,
    Expression<String>? romaji,
    Expression<String>? english,
    Expression<String>? exampleJapanese,
    Expression<String>? exampleReading,
    Expression<String>? exampleRomaji,
    Expression<String>? exampleEnglish,
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (japanese != null) 'japanese': japanese,
      if (reading != null) 'reading': reading,
      if (romaji != null) 'romaji': romaji,
      if (english != null) 'english': english,
      if (exampleJapanese != null) 'example_japanese': exampleJapanese,
      if (exampleReading != null) 'example_reading': exampleReading,
      if (exampleRomaji != null) 'example_romaji': exampleRomaji,
      if (exampleEnglish != null) 'example_english': exampleEnglish,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VocabularyCompanion copyWith({
    Value<String>? id,
    Value<String>? japanese,
    Value<String>? reading,
    Value<String>? romaji,
    Value<String>? english,
    Value<String?>? exampleJapanese,
    Value<String?>? exampleReading,
    Value<String?>? exampleRomaji,
    Value<String?>? exampleEnglish,
    Value<String>? lessonId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return VocabularyCompanion(
      id: id ?? this.id,
      japanese: japanese ?? this.japanese,
      reading: reading ?? this.reading,
      romaji: romaji ?? this.romaji,
      english: english ?? this.english,
      exampleJapanese: exampleJapanese ?? this.exampleJapanese,
      exampleReading: exampleReading ?? this.exampleReading,
      exampleRomaji: exampleRomaji ?? this.exampleRomaji,
      exampleEnglish: exampleEnglish ?? this.exampleEnglish,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (japanese.present) {
      map['japanese'] = Variable<String>(japanese.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (exampleJapanese.present) {
      map['example_japanese'] = Variable<String>(exampleJapanese.value);
    }
    if (exampleReading.present) {
      map['example_reading'] = Variable<String>(exampleReading.value);
    }
    if (exampleRomaji.present) {
      map['example_romaji'] = Variable<String>(exampleRomaji.value);
    }
    if (exampleEnglish.present) {
      map['example_english'] = Variable<String>(exampleEnglish.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyCompanion(')
          ..write('id: $id, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('exampleJapanese: $exampleJapanese, ')
          ..write('exampleReading: $exampleReading, ')
          ..write('exampleRomaji: $exampleRomaji, ')
          ..write('exampleEnglish: $exampleEnglish, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoundPointsTable extends SoundPoints
    with TableInfo<$SoundPointsTable, SoundPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    symbol,
    pattern,
    meaning,
    explanation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sound_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoundPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId};
  @override
  SoundPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoundPointRow(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
    );
  }

  @override
  $SoundPointsTable createAlias(String alias) {
    return $SoundPointsTable(attachedDatabase, alias);
  }
}

class SoundPointRow extends DataClass implements Insertable<SoundPointRow> {
  final String lessonId;
  final String symbol;
  final String pattern;
  final String meaning;
  final String explanation;
  const SoundPointRow({
    required this.lessonId,
    required this.symbol,
    required this.pattern,
    required this.meaning,
    required this.explanation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    map['symbol'] = Variable<String>(symbol);
    map['pattern'] = Variable<String>(pattern);
    map['meaning'] = Variable<String>(meaning);
    map['explanation'] = Variable<String>(explanation);
    return map;
  }

  SoundPointsCompanion toCompanion(bool nullToAbsent) {
    return SoundPointsCompanion(
      lessonId: Value(lessonId),
      symbol: Value(symbol),
      pattern: Value(pattern),
      meaning: Value(meaning),
      explanation: Value(explanation),
    );
  }

  factory SoundPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoundPointRow(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      symbol: serializer.fromJson<String>(json['symbol']),
      pattern: serializer.fromJson<String>(json['pattern']),
      meaning: serializer.fromJson<String>(json['meaning']),
      explanation: serializer.fromJson<String>(json['explanation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'symbol': serializer.toJson<String>(symbol),
      'pattern': serializer.toJson<String>(pattern),
      'meaning': serializer.toJson<String>(meaning),
      'explanation': serializer.toJson<String>(explanation),
    };
  }

  SoundPointRow copyWith({
    String? lessonId,
    String? symbol,
    String? pattern,
    String? meaning,
    String? explanation,
  }) => SoundPointRow(
    lessonId: lessonId ?? this.lessonId,
    symbol: symbol ?? this.symbol,
    pattern: pattern ?? this.pattern,
    meaning: meaning ?? this.meaning,
    explanation: explanation ?? this.explanation,
  );
  SoundPointRow copyWithCompanion(SoundPointsCompanion data) {
    return SoundPointRow(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoundPointRow(')
          ..write('lessonId: $lessonId, ')
          ..write('symbol: $symbol, ')
          ..write('pattern: $pattern, ')
          ..write('meaning: $meaning, ')
          ..write('explanation: $explanation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(lessonId, symbol, pattern, meaning, explanation);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoundPointRow &&
          other.lessonId == this.lessonId &&
          other.symbol == this.symbol &&
          other.pattern == this.pattern &&
          other.meaning == this.meaning &&
          other.explanation == this.explanation);
}

class SoundPointsCompanion extends UpdateCompanion<SoundPointRow> {
  final Value<String> lessonId;
  final Value<String> symbol;
  final Value<String> pattern;
  final Value<String> meaning;
  final Value<String> explanation;
  final Value<int> rowid;
  const SoundPointsCompanion({
    this.lessonId = const Value.absent(),
    this.symbol = const Value.absent(),
    this.pattern = const Value.absent(),
    this.meaning = const Value.absent(),
    this.explanation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoundPointsCompanion.insert({
    required String lessonId,
    required String symbol,
    required String pattern,
    required String meaning,
    required String explanation,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       symbol = Value(symbol),
       pattern = Value(pattern),
       meaning = Value(meaning),
       explanation = Value(explanation);
  static Insertable<SoundPointRow> custom({
    Expression<String>? lessonId,
    Expression<String>? symbol,
    Expression<String>? pattern,
    Expression<String>? meaning,
    Expression<String>? explanation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (symbol != null) 'symbol': symbol,
      if (pattern != null) 'pattern': pattern,
      if (meaning != null) 'meaning': meaning,
      if (explanation != null) 'explanation': explanation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoundPointsCompanion copyWith({
    Value<String>? lessonId,
    Value<String>? symbol,
    Value<String>? pattern,
    Value<String>? meaning,
    Value<String>? explanation,
    Value<int>? rowid,
  }) {
    return SoundPointsCompanion(
      lessonId: lessonId ?? this.lessonId,
      symbol: symbol ?? this.symbol,
      pattern: pattern ?? this.pattern,
      meaning: meaning ?? this.meaning,
      explanation: explanation ?? this.explanation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundPointsCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('symbol: $symbol, ')
          ..write('pattern: $pattern, ')
          ..write('meaning: $meaning, ')
          ..write('explanation: $explanation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoundWordsTable extends SoundWords
    with TableInfo<$SoundWordsTable, SoundWordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _japaneseMeta = const VerificationMeta(
    'japanese',
  );
  @override
  late final GeneratedColumn<String> japanese = GeneratedColumn<String>(
    'japanese',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<String> wrong = GeneratedColumn<String>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    japanese,
    romaji,
    english,
    wrong,
    lessonId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sound_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoundWordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('japanese')) {
      context.handle(
        _japaneseMeta,
        japanese.isAcceptableOrUnknown(data['japanese']!, _japaneseMeta),
      );
    } else if (isInserting) {
      context.missing(_japaneseMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SoundWordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoundWordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      japanese: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}japanese'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wrong'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SoundWordsTable createAlias(String alias) {
    return $SoundWordsTable(attachedDatabase, alias);
  }
}

class SoundWordRow extends DataClass implements Insertable<SoundWordRow> {
  final String id;
  final String japanese;
  final String romaji;
  final String english;

  /// Wrong spellings with their romaji: "きて=kite,きつて=kitsute".
  final String wrong;
  final String lessonId;
  final int position;
  const SoundWordRow({
    required this.id,
    required this.japanese,
    required this.romaji,
    required this.english,
    required this.wrong,
    required this.lessonId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['japanese'] = Variable<String>(japanese);
    map['romaji'] = Variable<String>(romaji);
    map['english'] = Variable<String>(english);
    map['wrong'] = Variable<String>(wrong);
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    return map;
  }

  SoundWordsCompanion toCompanion(bool nullToAbsent) {
    return SoundWordsCompanion(
      id: Value(id),
      japanese: Value(japanese),
      romaji: Value(romaji),
      english: Value(english),
      wrong: Value(wrong),
      lessonId: Value(lessonId),
      position: Value(position),
    );
  }

  factory SoundWordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoundWordRow(
      id: serializer.fromJson<String>(json['id']),
      japanese: serializer.fromJson<String>(json['japanese']),
      romaji: serializer.fromJson<String>(json['romaji']),
      english: serializer.fromJson<String>(json['english']),
      wrong: serializer.fromJson<String>(json['wrong']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'japanese': serializer.toJson<String>(japanese),
      'romaji': serializer.toJson<String>(romaji),
      'english': serializer.toJson<String>(english),
      'wrong': serializer.toJson<String>(wrong),
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
    };
  }

  SoundWordRow copyWith({
    String? id,
    String? japanese,
    String? romaji,
    String? english,
    String? wrong,
    String? lessonId,
    int? position,
  }) => SoundWordRow(
    id: id ?? this.id,
    japanese: japanese ?? this.japanese,
    romaji: romaji ?? this.romaji,
    english: english ?? this.english,
    wrong: wrong ?? this.wrong,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
  );
  SoundWordRow copyWithCompanion(SoundWordsCompanion data) {
    return SoundWordRow(
      id: data.id.present ? data.id.value : this.id,
      japanese: data.japanese.present ? data.japanese.value : this.japanese,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      english: data.english.present ? data.english.value : this.english,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoundWordRow(')
          ..write('id: $id, ')
          ..write('japanese: $japanese, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('wrong: $wrong, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, japanese, romaji, english, wrong, lessonId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoundWordRow &&
          other.id == this.id &&
          other.japanese == this.japanese &&
          other.romaji == this.romaji &&
          other.english == this.english &&
          other.wrong == this.wrong &&
          other.lessonId == this.lessonId &&
          other.position == this.position);
}

class SoundWordsCompanion extends UpdateCompanion<SoundWordRow> {
  final Value<String> id;
  final Value<String> japanese;
  final Value<String> romaji;
  final Value<String> english;
  final Value<String> wrong;
  final Value<String> lessonId;
  final Value<int> position;
  final Value<int> rowid;
  const SoundWordsCompanion({
    this.id = const Value.absent(),
    this.japanese = const Value.absent(),
    this.romaji = const Value.absent(),
    this.english = const Value.absent(),
    this.wrong = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoundWordsCompanion.insert({
    required String id,
    required String japanese,
    required String romaji,
    required String english,
    required String wrong,
    required String lessonId,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       japanese = Value(japanese),
       romaji = Value(romaji),
       english = Value(english),
       wrong = Value(wrong),
       lessonId = Value(lessonId),
       position = Value(position);
  static Insertable<SoundWordRow> custom({
    Expression<String>? id,
    Expression<String>? japanese,
    Expression<String>? romaji,
    Expression<String>? english,
    Expression<String>? wrong,
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (japanese != null) 'japanese': japanese,
      if (romaji != null) 'romaji': romaji,
      if (english != null) 'english': english,
      if (wrong != null) 'wrong': wrong,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoundWordsCompanion copyWith({
    Value<String>? id,
    Value<String>? japanese,
    Value<String>? romaji,
    Value<String>? english,
    Value<String>? wrong,
    Value<String>? lessonId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SoundWordsCompanion(
      id: id ?? this.id,
      japanese: japanese ?? this.japanese,
      romaji: romaji ?? this.romaji,
      english: english ?? this.english,
      wrong: wrong ?? this.wrong,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (japanese.present) {
      map['japanese'] = Variable<String>(japanese.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<String>(wrong.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundWordsCompanion(')
          ..write('id: $id, ')
          ..write('japanese: $japanese, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('wrong: $wrong, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrammarPointsTable extends GrammarPoints
    with TableInfo<$GrammarPointsTable, GrammarPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    symbol,
    pattern,
    meaning,
    explanation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId};
  @override
  GrammarPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarPointRow(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
    );
  }

  @override
  $GrammarPointsTable createAlias(String alias) {
    return $GrammarPointsTable(attachedDatabase, alias);
  }
}

class GrammarPointRow extends DataClass implements Insertable<GrammarPointRow> {
  final String lessonId;
  final String symbol;
  final String pattern;
  final String meaning;
  final String explanation;
  const GrammarPointRow({
    required this.lessonId,
    required this.symbol,
    required this.pattern,
    required this.meaning,
    required this.explanation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    map['symbol'] = Variable<String>(symbol);
    map['pattern'] = Variable<String>(pattern);
    map['meaning'] = Variable<String>(meaning);
    map['explanation'] = Variable<String>(explanation);
    return map;
  }

  GrammarPointsCompanion toCompanion(bool nullToAbsent) {
    return GrammarPointsCompanion(
      lessonId: Value(lessonId),
      symbol: Value(symbol),
      pattern: Value(pattern),
      meaning: Value(meaning),
      explanation: Value(explanation),
    );
  }

  factory GrammarPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarPointRow(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      symbol: serializer.fromJson<String>(json['symbol']),
      pattern: serializer.fromJson<String>(json['pattern']),
      meaning: serializer.fromJson<String>(json['meaning']),
      explanation: serializer.fromJson<String>(json['explanation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'symbol': serializer.toJson<String>(symbol),
      'pattern': serializer.toJson<String>(pattern),
      'meaning': serializer.toJson<String>(meaning),
      'explanation': serializer.toJson<String>(explanation),
    };
  }

  GrammarPointRow copyWith({
    String? lessonId,
    String? symbol,
    String? pattern,
    String? meaning,
    String? explanation,
  }) => GrammarPointRow(
    lessonId: lessonId ?? this.lessonId,
    symbol: symbol ?? this.symbol,
    pattern: pattern ?? this.pattern,
    meaning: meaning ?? this.meaning,
    explanation: explanation ?? this.explanation,
  );
  GrammarPointRow copyWithCompanion(GrammarPointsCompanion data) {
    return GrammarPointRow(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarPointRow(')
          ..write('lessonId: $lessonId, ')
          ..write('symbol: $symbol, ')
          ..write('pattern: $pattern, ')
          ..write('meaning: $meaning, ')
          ..write('explanation: $explanation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(lessonId, symbol, pattern, meaning, explanation);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarPointRow &&
          other.lessonId == this.lessonId &&
          other.symbol == this.symbol &&
          other.pattern == this.pattern &&
          other.meaning == this.meaning &&
          other.explanation == this.explanation);
}

class GrammarPointsCompanion extends UpdateCompanion<GrammarPointRow> {
  final Value<String> lessonId;
  final Value<String> symbol;
  final Value<String> pattern;
  final Value<String> meaning;
  final Value<String> explanation;
  final Value<int> rowid;
  const GrammarPointsCompanion({
    this.lessonId = const Value.absent(),
    this.symbol = const Value.absent(),
    this.pattern = const Value.absent(),
    this.meaning = const Value.absent(),
    this.explanation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrammarPointsCompanion.insert({
    required String lessonId,
    required String symbol,
    required String pattern,
    required String meaning,
    required String explanation,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       symbol = Value(symbol),
       pattern = Value(pattern),
       meaning = Value(meaning),
       explanation = Value(explanation);
  static Insertable<GrammarPointRow> custom({
    Expression<String>? lessonId,
    Expression<String>? symbol,
    Expression<String>? pattern,
    Expression<String>? meaning,
    Expression<String>? explanation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (symbol != null) 'symbol': symbol,
      if (pattern != null) 'pattern': pattern,
      if (meaning != null) 'meaning': meaning,
      if (explanation != null) 'explanation': explanation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrammarPointsCompanion copyWith({
    Value<String>? lessonId,
    Value<String>? symbol,
    Value<String>? pattern,
    Value<String>? meaning,
    Value<String>? explanation,
    Value<int>? rowid,
  }) {
    return GrammarPointsCompanion(
      lessonId: lessonId ?? this.lessonId,
      symbol: symbol ?? this.symbol,
      pattern: pattern ?? this.pattern,
      meaning: meaning ?? this.meaning,
      explanation: explanation ?? this.explanation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarPointsCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('symbol: $symbol, ')
          ..write('pattern: $pattern, ')
          ..write('meaning: $meaning, ')
          ..write('explanation: $explanation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrammarSentencesTable extends GrammarSentences
    with TableInfo<$GrammarSentencesTable, GrammarSentenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarSentencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _japaneseMeta = const VerificationMeta(
    'japanese',
  );
  @override
  late final GeneratedColumn<String> japanese = GeneratedColumn<String>(
    'japanese',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gapMeta = const VerificationMeta('gap');
  @override
  late final GeneratedColumn<int> gap = GeneratedColumn<int>(
    'gap',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<String> wrong = GeneratedColumn<String>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    japanese,
    reading,
    romaji,
    english,
    gap,
    wrong,
    lessonId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_sentences';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarSentenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('japanese')) {
      context.handle(
        _japaneseMeta,
        japanese.isAcceptableOrUnknown(data['japanese']!, _japaneseMeta),
      );
    } else if (isInserting) {
      context.missing(_japaneseMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('gap')) {
      context.handle(
        _gapMeta,
        gap.isAcceptableOrUnknown(data['gap']!, _gapMeta),
      );
    } else if (isInserting) {
      context.missing(_gapMeta);
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GrammarSentenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarSentenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      japanese: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}japanese'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      gap: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gap'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wrong'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $GrammarSentencesTable createAlias(String alias) {
    return $GrammarSentencesTable(attachedDatabase, alias);
  }
}

class GrammarSentenceRow extends DataClass
    implements Insertable<GrammarSentenceRow> {
  final String id;
  final String japanese;
  final String reading;
  final String romaji;
  final String english;
  final int gap;

  /// Wrong choices for the gap, separated by commas.
  final String wrong;
  final String lessonId;
  final int position;
  const GrammarSentenceRow({
    required this.id,
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
    required this.gap,
    required this.wrong,
    required this.lessonId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['japanese'] = Variable<String>(japanese);
    map['reading'] = Variable<String>(reading);
    map['romaji'] = Variable<String>(romaji);
    map['english'] = Variable<String>(english);
    map['gap'] = Variable<int>(gap);
    map['wrong'] = Variable<String>(wrong);
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    return map;
  }

  GrammarSentencesCompanion toCompanion(bool nullToAbsent) {
    return GrammarSentencesCompanion(
      id: Value(id),
      japanese: Value(japanese),
      reading: Value(reading),
      romaji: Value(romaji),
      english: Value(english),
      gap: Value(gap),
      wrong: Value(wrong),
      lessonId: Value(lessonId),
      position: Value(position),
    );
  }

  factory GrammarSentenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarSentenceRow(
      id: serializer.fromJson<String>(json['id']),
      japanese: serializer.fromJson<String>(json['japanese']),
      reading: serializer.fromJson<String>(json['reading']),
      romaji: serializer.fromJson<String>(json['romaji']),
      english: serializer.fromJson<String>(json['english']),
      gap: serializer.fromJson<int>(json['gap']),
      wrong: serializer.fromJson<String>(json['wrong']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'japanese': serializer.toJson<String>(japanese),
      'reading': serializer.toJson<String>(reading),
      'romaji': serializer.toJson<String>(romaji),
      'english': serializer.toJson<String>(english),
      'gap': serializer.toJson<int>(gap),
      'wrong': serializer.toJson<String>(wrong),
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
    };
  }

  GrammarSentenceRow copyWith({
    String? id,
    String? japanese,
    String? reading,
    String? romaji,
    String? english,
    int? gap,
    String? wrong,
    String? lessonId,
    int? position,
  }) => GrammarSentenceRow(
    id: id ?? this.id,
    japanese: japanese ?? this.japanese,
    reading: reading ?? this.reading,
    romaji: romaji ?? this.romaji,
    english: english ?? this.english,
    gap: gap ?? this.gap,
    wrong: wrong ?? this.wrong,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
  );
  GrammarSentenceRow copyWithCompanion(GrammarSentencesCompanion data) {
    return GrammarSentenceRow(
      id: data.id.present ? data.id.value : this.id,
      japanese: data.japanese.present ? data.japanese.value : this.japanese,
      reading: data.reading.present ? data.reading.value : this.reading,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      english: data.english.present ? data.english.value : this.english,
      gap: data.gap.present ? data.gap.value : this.gap,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarSentenceRow(')
          ..write('id: $id, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('gap: $gap, ')
          ..write('wrong: $wrong, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    japanese,
    reading,
    romaji,
    english,
    gap,
    wrong,
    lessonId,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarSentenceRow &&
          other.id == this.id &&
          other.japanese == this.japanese &&
          other.reading == this.reading &&
          other.romaji == this.romaji &&
          other.english == this.english &&
          other.gap == this.gap &&
          other.wrong == this.wrong &&
          other.lessonId == this.lessonId &&
          other.position == this.position);
}

class GrammarSentencesCompanion extends UpdateCompanion<GrammarSentenceRow> {
  final Value<String> id;
  final Value<String> japanese;
  final Value<String> reading;
  final Value<String> romaji;
  final Value<String> english;
  final Value<int> gap;
  final Value<String> wrong;
  final Value<String> lessonId;
  final Value<int> position;
  final Value<int> rowid;
  const GrammarSentencesCompanion({
    this.id = const Value.absent(),
    this.japanese = const Value.absent(),
    this.reading = const Value.absent(),
    this.romaji = const Value.absent(),
    this.english = const Value.absent(),
    this.gap = const Value.absent(),
    this.wrong = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrammarSentencesCompanion.insert({
    required String id,
    required String japanese,
    required String reading,
    required String romaji,
    required String english,
    required int gap,
    required String wrong,
    required String lessonId,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       japanese = Value(japanese),
       reading = Value(reading),
       romaji = Value(romaji),
       english = Value(english),
       gap = Value(gap),
       wrong = Value(wrong),
       lessonId = Value(lessonId),
       position = Value(position);
  static Insertable<GrammarSentenceRow> custom({
    Expression<String>? id,
    Expression<String>? japanese,
    Expression<String>? reading,
    Expression<String>? romaji,
    Expression<String>? english,
    Expression<int>? gap,
    Expression<String>? wrong,
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (japanese != null) 'japanese': japanese,
      if (reading != null) 'reading': reading,
      if (romaji != null) 'romaji': romaji,
      if (english != null) 'english': english,
      if (gap != null) 'gap': gap,
      if (wrong != null) 'wrong': wrong,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrammarSentencesCompanion copyWith({
    Value<String>? id,
    Value<String>? japanese,
    Value<String>? reading,
    Value<String>? romaji,
    Value<String>? english,
    Value<int>? gap,
    Value<String>? wrong,
    Value<String>? lessonId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return GrammarSentencesCompanion(
      id: id ?? this.id,
      japanese: japanese ?? this.japanese,
      reading: reading ?? this.reading,
      romaji: romaji ?? this.romaji,
      english: english ?? this.english,
      gap: gap ?? this.gap,
      wrong: wrong ?? this.wrong,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (japanese.present) {
      map['japanese'] = Variable<String>(japanese.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (gap.present) {
      map['gap'] = Variable<int>(gap.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<String>(wrong.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarSentencesCompanion(')
          ..write('id: $id, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('gap: $gap, ')
          ..write('wrong: $wrong, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrammarChangesTable extends GrammarChanges
    with TableInfo<$GrammarChangesTable, GrammarChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromFormMeta = const VerificationMeta(
    'fromForm',
  );
  @override
  late final GeneratedColumn<String> fromForm = GeneratedColumn<String>(
    'from_form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toFormMeta = const VerificationMeta('toForm');
  @override
  late final GeneratedColumn<String> toForm = GeneratedColumn<String>(
    'to_form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alsoMeta = const VerificationMeta('also');
  @override
  late final GeneratedColumn<String> also = GeneratedColumn<String>(
    'also',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    position,
    fromForm,
    toForm,
    romaji,
    english,
    also,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('from_form')) {
      context.handle(
        _fromFormMeta,
        fromForm.isAcceptableOrUnknown(data['from_form']!, _fromFormMeta),
      );
    } else if (isInserting) {
      context.missing(_fromFormMeta);
    }
    if (data.containsKey('to_form')) {
      context.handle(
        _toFormMeta,
        toForm.isAcceptableOrUnknown(data['to_form']!, _toFormMeta),
      );
    } else if (isInserting) {
      context.missing(_toFormMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('also')) {
      context.handle(
        _alsoMeta,
        also.isAcceptableOrUnknown(data['also']!, _alsoMeta),
      );
    } else if (isInserting) {
      context.missing(_alsoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId, position};
  @override
  GrammarChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarChangeRow(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      fromForm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_form'],
      )!,
      toForm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_form'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      also: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}also'],
      )!,
    );
  }

  @override
  $GrammarChangesTable createAlias(String alias) {
    return $GrammarChangesTable(attachedDatabase, alias);
  }
}

class GrammarChangeRow extends DataClass
    implements Insertable<GrammarChangeRow> {
  final String lessonId;
  final int position;
  final String fromForm;
  final String toForm;
  final String romaji;
  final String english;

  /// Other right answers, separated by commas.
  final String also;
  const GrammarChangeRow({
    required this.lessonId,
    required this.position,
    required this.fromForm,
    required this.toForm,
    required this.romaji,
    required this.english,
    required this.also,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    map['from_form'] = Variable<String>(fromForm);
    map['to_form'] = Variable<String>(toForm);
    map['romaji'] = Variable<String>(romaji);
    map['english'] = Variable<String>(english);
    map['also'] = Variable<String>(also);
    return map;
  }

  GrammarChangesCompanion toCompanion(bool nullToAbsent) {
    return GrammarChangesCompanion(
      lessonId: Value(lessonId),
      position: Value(position),
      fromForm: Value(fromForm),
      toForm: Value(toForm),
      romaji: Value(romaji),
      english: Value(english),
      also: Value(also),
    );
  }

  factory GrammarChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarChangeRow(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
      fromForm: serializer.fromJson<String>(json['fromForm']),
      toForm: serializer.fromJson<String>(json['toForm']),
      romaji: serializer.fromJson<String>(json['romaji']),
      english: serializer.fromJson<String>(json['english']),
      also: serializer.fromJson<String>(json['also']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
      'fromForm': serializer.toJson<String>(fromForm),
      'toForm': serializer.toJson<String>(toForm),
      'romaji': serializer.toJson<String>(romaji),
      'english': serializer.toJson<String>(english),
      'also': serializer.toJson<String>(also),
    };
  }

  GrammarChangeRow copyWith({
    String? lessonId,
    int? position,
    String? fromForm,
    String? toForm,
    String? romaji,
    String? english,
    String? also,
  }) => GrammarChangeRow(
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
    fromForm: fromForm ?? this.fromForm,
    toForm: toForm ?? this.toForm,
    romaji: romaji ?? this.romaji,
    english: english ?? this.english,
    also: also ?? this.also,
  );
  GrammarChangeRow copyWithCompanion(GrammarChangesCompanion data) {
    return GrammarChangeRow(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
      fromForm: data.fromForm.present ? data.fromForm.value : this.fromForm,
      toForm: data.toForm.present ? data.toForm.value : this.toForm,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      english: data.english.present ? data.english.value : this.english,
      also: data.also.present ? data.also.value : this.also,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarChangeRow(')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('fromForm: $fromForm, ')
          ..write('toForm: $toForm, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('also: $also')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(lessonId, position, fromForm, toForm, romaji, english, also);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarChangeRow &&
          other.lessonId == this.lessonId &&
          other.position == this.position &&
          other.fromForm == this.fromForm &&
          other.toForm == this.toForm &&
          other.romaji == this.romaji &&
          other.english == this.english &&
          other.also == this.also);
}

class GrammarChangesCompanion extends UpdateCompanion<GrammarChangeRow> {
  final Value<String> lessonId;
  final Value<int> position;
  final Value<String> fromForm;
  final Value<String> toForm;
  final Value<String> romaji;
  final Value<String> english;
  final Value<String> also;
  final Value<int> rowid;
  const GrammarChangesCompanion({
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.fromForm = const Value.absent(),
    this.toForm = const Value.absent(),
    this.romaji = const Value.absent(),
    this.english = const Value.absent(),
    this.also = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrammarChangesCompanion.insert({
    required String lessonId,
    required int position,
    required String fromForm,
    required String toForm,
    required String romaji,
    required String english,
    required String also,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       position = Value(position),
       fromForm = Value(fromForm),
       toForm = Value(toForm),
       romaji = Value(romaji),
       english = Value(english),
       also = Value(also);
  static Insertable<GrammarChangeRow> custom({
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<String>? fromForm,
    Expression<String>? toForm,
    Expression<String>? romaji,
    Expression<String>? english,
    Expression<String>? also,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (fromForm != null) 'from_form': fromForm,
      if (toForm != null) 'to_form': toForm,
      if (romaji != null) 'romaji': romaji,
      if (english != null) 'english': english,
      if (also != null) 'also': also,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrammarChangesCompanion copyWith({
    Value<String>? lessonId,
    Value<int>? position,
    Value<String>? fromForm,
    Value<String>? toForm,
    Value<String>? romaji,
    Value<String>? english,
    Value<String>? also,
    Value<int>? rowid,
  }) {
    return GrammarChangesCompanion(
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      fromForm: fromForm ?? this.fromForm,
      toForm: toForm ?? this.toForm,
      romaji: romaji ?? this.romaji,
      english: english ?? this.english,
      also: also ?? this.also,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (fromForm.present) {
      map['from_form'] = Variable<String>(fromForm.value);
    }
    if (toForm.present) {
      map['to_form'] = Variable<String>(toForm.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (also.present) {
      map['also'] = Variable<String>(also.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarChangesCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('fromForm: $fromForm, ')
          ..write('toForm: $toForm, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('also: $also, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KanjiCharactersTable extends KanjiCharacters
    with TableInfo<$KanjiCharactersTable, KanjiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KanjiCharactersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _characterMeta = const VerificationMeta(
    'character',
  );
  @override
  late final GeneratedColumn<String> character = GeneratedColumn<String>(
    'character',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onReadingsMeta = const VerificationMeta(
    'onReadings',
  );
  @override
  late final GeneratedColumn<String> onReadings = GeneratedColumn<String>(
    'on_readings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kunReadingsMeta = const VerificationMeta(
    'kunReadings',
  );
  @override
  late final GeneratedColumn<String> kunReadings = GeneratedColumn<String>(
    'kun_readings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    character,
    meaning,
    onReadings,
    kunReadings,
    level,
    lessonId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kanji_characters';
  @override
  VerificationContext validateIntegrity(
    Insertable<KanjiRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('character')) {
      context.handle(
        _characterMeta,
        character.isAcceptableOrUnknown(data['character']!, _characterMeta),
      );
    } else if (isInserting) {
      context.missing(_characterMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('on_readings')) {
      context.handle(
        _onReadingsMeta,
        onReadings.isAcceptableOrUnknown(data['on_readings']!, _onReadingsMeta),
      );
    } else if (isInserting) {
      context.missing(_onReadingsMeta);
    }
    if (data.containsKey('kun_readings')) {
      context.handle(
        _kunReadingsMeta,
        kunReadings.isAcceptableOrUnknown(
          data['kun_readings']!,
          _kunReadingsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_kunReadingsMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {character};
  @override
  KanjiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KanjiRow(
      character: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      onReadings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}on_readings'],
      )!,
      kunReadings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kun_readings'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $KanjiCharactersTable createAlias(String alias) {
    return $KanjiCharactersTable(attachedDatabase, alias);
  }
}

class KanjiRow extends DataClass implements Insertable<KanjiRow> {
  final String character;
  final String meaning;

  /// Readings, separated by commas.
  final String onReadings;
  final String kunReadings;
  final String level;
  final String lessonId;
  final int position;
  const KanjiRow({
    required this.character,
    required this.meaning,
    required this.onReadings,
    required this.kunReadings,
    required this.level,
    required this.lessonId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['character'] = Variable<String>(character);
    map['meaning'] = Variable<String>(meaning);
    map['on_readings'] = Variable<String>(onReadings);
    map['kun_readings'] = Variable<String>(kunReadings);
    map['level'] = Variable<String>(level);
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    return map;
  }

  KanjiCharactersCompanion toCompanion(bool nullToAbsent) {
    return KanjiCharactersCompanion(
      character: Value(character),
      meaning: Value(meaning),
      onReadings: Value(onReadings),
      kunReadings: Value(kunReadings),
      level: Value(level),
      lessonId: Value(lessonId),
      position: Value(position),
    );
  }

  factory KanjiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KanjiRow(
      character: serializer.fromJson<String>(json['character']),
      meaning: serializer.fromJson<String>(json['meaning']),
      onReadings: serializer.fromJson<String>(json['onReadings']),
      kunReadings: serializer.fromJson<String>(json['kunReadings']),
      level: serializer.fromJson<String>(json['level']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'character': serializer.toJson<String>(character),
      'meaning': serializer.toJson<String>(meaning),
      'onReadings': serializer.toJson<String>(onReadings),
      'kunReadings': serializer.toJson<String>(kunReadings),
      'level': serializer.toJson<String>(level),
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
    };
  }

  KanjiRow copyWith({
    String? character,
    String? meaning,
    String? onReadings,
    String? kunReadings,
    String? level,
    String? lessonId,
    int? position,
  }) => KanjiRow(
    character: character ?? this.character,
    meaning: meaning ?? this.meaning,
    onReadings: onReadings ?? this.onReadings,
    kunReadings: kunReadings ?? this.kunReadings,
    level: level ?? this.level,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
  );
  KanjiRow copyWithCompanion(KanjiCharactersCompanion data) {
    return KanjiRow(
      character: data.character.present ? data.character.value : this.character,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      onReadings: data.onReadings.present
          ? data.onReadings.value
          : this.onReadings,
      kunReadings: data.kunReadings.present
          ? data.kunReadings.value
          : this.kunReadings,
      level: data.level.present ? data.level.value : this.level,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KanjiRow(')
          ..write('character: $character, ')
          ..write('meaning: $meaning, ')
          ..write('onReadings: $onReadings, ')
          ..write('kunReadings: $kunReadings, ')
          ..write('level: $level, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    character,
    meaning,
    onReadings,
    kunReadings,
    level,
    lessonId,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KanjiRow &&
          other.character == this.character &&
          other.meaning == this.meaning &&
          other.onReadings == this.onReadings &&
          other.kunReadings == this.kunReadings &&
          other.level == this.level &&
          other.lessonId == this.lessonId &&
          other.position == this.position);
}

class KanjiCharactersCompanion extends UpdateCompanion<KanjiRow> {
  final Value<String> character;
  final Value<String> meaning;
  final Value<String> onReadings;
  final Value<String> kunReadings;
  final Value<String> level;
  final Value<String> lessonId;
  final Value<int> position;
  final Value<int> rowid;
  const KanjiCharactersCompanion({
    this.character = const Value.absent(),
    this.meaning = const Value.absent(),
    this.onReadings = const Value.absent(),
    this.kunReadings = const Value.absent(),
    this.level = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KanjiCharactersCompanion.insert({
    required String character,
    required String meaning,
    required String onReadings,
    required String kunReadings,
    required String level,
    required String lessonId,
    required int position,
    this.rowid = const Value.absent(),
  }) : character = Value(character),
       meaning = Value(meaning),
       onReadings = Value(onReadings),
       kunReadings = Value(kunReadings),
       level = Value(level),
       lessonId = Value(lessonId),
       position = Value(position);
  static Insertable<KanjiRow> custom({
    Expression<String>? character,
    Expression<String>? meaning,
    Expression<String>? onReadings,
    Expression<String>? kunReadings,
    Expression<String>? level,
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (character != null) 'character': character,
      if (meaning != null) 'meaning': meaning,
      if (onReadings != null) 'on_readings': onReadings,
      if (kunReadings != null) 'kun_readings': kunReadings,
      if (level != null) 'level': level,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KanjiCharactersCompanion copyWith({
    Value<String>? character,
    Value<String>? meaning,
    Value<String>? onReadings,
    Value<String>? kunReadings,
    Value<String>? level,
    Value<String>? lessonId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return KanjiCharactersCompanion(
      character: character ?? this.character,
      meaning: meaning ?? this.meaning,
      onReadings: onReadings ?? this.onReadings,
      kunReadings: kunReadings ?? this.kunReadings,
      level: level ?? this.level,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (character.present) {
      map['character'] = Variable<String>(character.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (onReadings.present) {
      map['on_readings'] = Variable<String>(onReadings.value);
    }
    if (kunReadings.present) {
      map['kun_readings'] = Variable<String>(kunReadings.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KanjiCharactersCompanion(')
          ..write('character: $character, ')
          ..write('meaning: $meaning, ')
          ..write('onReadings: $onReadings, ')
          ..write('kunReadings: $kunReadings, ')
          ..write('level: $level, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KanjiWordsTable extends KanjiWords
    with TableInfo<$KanjiWordsTable, KanjiWordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KanjiWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _characterMeta = const VerificationMeta(
    'character',
  );
  @override
  late final GeneratedColumn<String> character = GeneratedColumn<String>(
    'character',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kanji_characters (character)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _japaneseMeta = const VerificationMeta(
    'japanese',
  );
  @override
  late final GeneratedColumn<String> japanese = GeneratedColumn<String>(
    'japanese',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    character,
    position,
    japanese,
    reading,
    romaji,
    english,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kanji_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<KanjiWordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('character')) {
      context.handle(
        _characterMeta,
        character.isAcceptableOrUnknown(data['character']!, _characterMeta),
      );
    } else if (isInserting) {
      context.missing(_characterMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('japanese')) {
      context.handle(
        _japaneseMeta,
        japanese.isAcceptableOrUnknown(data['japanese']!, _japaneseMeta),
      );
    } else if (isInserting) {
      context.missing(_japaneseMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {character, position};
  @override
  KanjiWordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KanjiWordRow(
      character: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      japanese: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}japanese'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
    );
  }

  @override
  $KanjiWordsTable createAlias(String alias) {
    return $KanjiWordsTable(attachedDatabase, alias);
  }
}

class KanjiWordRow extends DataClass implements Insertable<KanjiWordRow> {
  final String character;
  final int position;
  final String japanese;
  final String reading;
  final String romaji;
  final String english;
  const KanjiWordRow({
    required this.character,
    required this.position,
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['character'] = Variable<String>(character);
    map['position'] = Variable<int>(position);
    map['japanese'] = Variable<String>(japanese);
    map['reading'] = Variable<String>(reading);
    map['romaji'] = Variable<String>(romaji);
    map['english'] = Variable<String>(english);
    return map;
  }

  KanjiWordsCompanion toCompanion(bool nullToAbsent) {
    return KanjiWordsCompanion(
      character: Value(character),
      position: Value(position),
      japanese: Value(japanese),
      reading: Value(reading),
      romaji: Value(romaji),
      english: Value(english),
    );
  }

  factory KanjiWordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KanjiWordRow(
      character: serializer.fromJson<String>(json['character']),
      position: serializer.fromJson<int>(json['position']),
      japanese: serializer.fromJson<String>(json['japanese']),
      reading: serializer.fromJson<String>(json['reading']),
      romaji: serializer.fromJson<String>(json['romaji']),
      english: serializer.fromJson<String>(json['english']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'character': serializer.toJson<String>(character),
      'position': serializer.toJson<int>(position),
      'japanese': serializer.toJson<String>(japanese),
      'reading': serializer.toJson<String>(reading),
      'romaji': serializer.toJson<String>(romaji),
      'english': serializer.toJson<String>(english),
    };
  }

  KanjiWordRow copyWith({
    String? character,
    int? position,
    String? japanese,
    String? reading,
    String? romaji,
    String? english,
  }) => KanjiWordRow(
    character: character ?? this.character,
    position: position ?? this.position,
    japanese: japanese ?? this.japanese,
    reading: reading ?? this.reading,
    romaji: romaji ?? this.romaji,
    english: english ?? this.english,
  );
  KanjiWordRow copyWithCompanion(KanjiWordsCompanion data) {
    return KanjiWordRow(
      character: data.character.present ? data.character.value : this.character,
      position: data.position.present ? data.position.value : this.position,
      japanese: data.japanese.present ? data.japanese.value : this.japanese,
      reading: data.reading.present ? data.reading.value : this.reading,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      english: data.english.present ? data.english.value : this.english,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KanjiWordRow(')
          ..write('character: $character, ')
          ..write('position: $position, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(character, position, japanese, reading, romaji, english);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KanjiWordRow &&
          other.character == this.character &&
          other.position == this.position &&
          other.japanese == this.japanese &&
          other.reading == this.reading &&
          other.romaji == this.romaji &&
          other.english == this.english);
}

class KanjiWordsCompanion extends UpdateCompanion<KanjiWordRow> {
  final Value<String> character;
  final Value<int> position;
  final Value<String> japanese;
  final Value<String> reading;
  final Value<String> romaji;
  final Value<String> english;
  final Value<int> rowid;
  const KanjiWordsCompanion({
    this.character = const Value.absent(),
    this.position = const Value.absent(),
    this.japanese = const Value.absent(),
    this.reading = const Value.absent(),
    this.romaji = const Value.absent(),
    this.english = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KanjiWordsCompanion.insert({
    required String character,
    required int position,
    required String japanese,
    required String reading,
    required String romaji,
    required String english,
    this.rowid = const Value.absent(),
  }) : character = Value(character),
       position = Value(position),
       japanese = Value(japanese),
       reading = Value(reading),
       romaji = Value(romaji),
       english = Value(english);
  static Insertable<KanjiWordRow> custom({
    Expression<String>? character,
    Expression<int>? position,
    Expression<String>? japanese,
    Expression<String>? reading,
    Expression<String>? romaji,
    Expression<String>? english,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (character != null) 'character': character,
      if (position != null) 'position': position,
      if (japanese != null) 'japanese': japanese,
      if (reading != null) 'reading': reading,
      if (romaji != null) 'romaji': romaji,
      if (english != null) 'english': english,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KanjiWordsCompanion copyWith({
    Value<String>? character,
    Value<int>? position,
    Value<String>? japanese,
    Value<String>? reading,
    Value<String>? romaji,
    Value<String>? english,
    Value<int>? rowid,
  }) {
    return KanjiWordsCompanion(
      character: character ?? this.character,
      position: position ?? this.position,
      japanese: japanese ?? this.japanese,
      reading: reading ?? this.reading,
      romaji: romaji ?? this.romaji,
      english: english ?? this.english,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (character.present) {
      map['character'] = Variable<String>(character.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (japanese.present) {
      map['japanese'] = Variable<String>(japanese.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KanjiWordsCompanion(')
          ..write('character: $character, ')
          ..write('position: $position, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DialoguesTable extends Dialogues
    with TableInfo<$DialoguesTable, DialogueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DialoguesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _partnerMeta = const VerificationMeta(
    'partner',
  );
  @override
  late final GeneratedColumn<String> partner = GeneratedColumn<String>(
    'partner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sceneMeta = const VerificationMeta('scene');
  @override
  late final GeneratedColumn<String> scene = GeneratedColumn<String>(
    'scene',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [lessonId, partner, scene];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dialogues';
  @override
  VerificationContext validateIntegrity(
    Insertable<DialogueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('partner')) {
      context.handle(
        _partnerMeta,
        partner.isAcceptableOrUnknown(data['partner']!, _partnerMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerMeta);
    }
    if (data.containsKey('scene')) {
      context.handle(
        _sceneMeta,
        scene.isAcceptableOrUnknown(data['scene']!, _sceneMeta),
      );
    } else if (isInserting) {
      context.missing(_sceneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId};
  @override
  DialogueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DialogueRow(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      partner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner'],
      )!,
      scene: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scene'],
      )!,
    );
  }

  @override
  $DialoguesTable createAlias(String alias) {
    return $DialoguesTable(attachedDatabase, alias);
  }
}

class DialogueRow extends DataClass implements Insertable<DialogueRow> {
  final String lessonId;
  final String partner;
  final String scene;
  const DialogueRow({
    required this.lessonId,
    required this.partner,
    required this.scene,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    map['partner'] = Variable<String>(partner);
    map['scene'] = Variable<String>(scene);
    return map;
  }

  DialoguesCompanion toCompanion(bool nullToAbsent) {
    return DialoguesCompanion(
      lessonId: Value(lessonId),
      partner: Value(partner),
      scene: Value(scene),
    );
  }

  factory DialogueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DialogueRow(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      partner: serializer.fromJson<String>(json['partner']),
      scene: serializer.fromJson<String>(json['scene']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'partner': serializer.toJson<String>(partner),
      'scene': serializer.toJson<String>(scene),
    };
  }

  DialogueRow copyWith({String? lessonId, String? partner, String? scene}) =>
      DialogueRow(
        lessonId: lessonId ?? this.lessonId,
        partner: partner ?? this.partner,
        scene: scene ?? this.scene,
      );
  DialogueRow copyWithCompanion(DialoguesCompanion data) {
    return DialogueRow(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      partner: data.partner.present ? data.partner.value : this.partner,
      scene: data.scene.present ? data.scene.value : this.scene,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DialogueRow(')
          ..write('lessonId: $lessonId, ')
          ..write('partner: $partner, ')
          ..write('scene: $scene')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(lessonId, partner, scene);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DialogueRow &&
          other.lessonId == this.lessonId &&
          other.partner == this.partner &&
          other.scene == this.scene);
}

class DialoguesCompanion extends UpdateCompanion<DialogueRow> {
  final Value<String> lessonId;
  final Value<String> partner;
  final Value<String> scene;
  final Value<int> rowid;
  const DialoguesCompanion({
    this.lessonId = const Value.absent(),
    this.partner = const Value.absent(),
    this.scene = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DialoguesCompanion.insert({
    required String lessonId,
    required String partner,
    required String scene,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       partner = Value(partner),
       scene = Value(scene);
  static Insertable<DialogueRow> custom({
    Expression<String>? lessonId,
    Expression<String>? partner,
    Expression<String>? scene,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (partner != null) 'partner': partner,
      if (scene != null) 'scene': scene,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DialoguesCompanion copyWith({
    Value<String>? lessonId,
    Value<String>? partner,
    Value<String>? scene,
    Value<int>? rowid,
  }) {
    return DialoguesCompanion(
      lessonId: lessonId ?? this.lessonId,
      partner: partner ?? this.partner,
      scene: scene ?? this.scene,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (partner.present) {
      map['partner'] = Variable<String>(partner.value);
    }
    if (scene.present) {
      map['scene'] = Variable<String>(scene.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DialoguesCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('partner: $partner, ')
          ..write('scene: $scene, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DialogueLinesTable extends DialogueLines
    with TableInfo<$DialogueLinesTable, DialogueLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DialogueLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isLearnerMeta = const VerificationMeta(
    'isLearner',
  );
  @override
  late final GeneratedColumn<bool> isLearner = GeneratedColumn<bool>(
    'is_learner',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_learner" IN (0, 1))',
    ),
  );
  static const VerificationMeta _japaneseMeta = const VerificationMeta(
    'japanese',
  );
  @override
  late final GeneratedColumn<String> japanese = GeneratedColumn<String>(
    'japanese',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _romajiMeta = const VerificationMeta('romaji');
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gapMeta = const VerificationMeta('gap');
  @override
  late final GeneratedColumn<int> gap = GeneratedColumn<int>(
    'gap',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<String> wrong = GeneratedColumn<String>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isLearner,
    japanese,
    reading,
    romaji,
    english,
    gap,
    wrong,
    lessonId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dialogue_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<DialogueLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('is_learner')) {
      context.handle(
        _isLearnerMeta,
        isLearner.isAcceptableOrUnknown(data['is_learner']!, _isLearnerMeta),
      );
    } else if (isInserting) {
      context.missing(_isLearnerMeta);
    }
    if (data.containsKey('japanese')) {
      context.handle(
        _japaneseMeta,
        japanese.isAcceptableOrUnknown(data['japanese']!, _japaneseMeta),
      );
    } else if (isInserting) {
      context.missing(_japaneseMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMeta);
    }
    if (data.containsKey('romaji')) {
      context.handle(
        _romajiMeta,
        romaji.isAcceptableOrUnknown(data['romaji']!, _romajiMeta),
      );
    } else if (isInserting) {
      context.missing(_romajiMeta);
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('gap')) {
      context.handle(
        _gapMeta,
        gap.isAcceptableOrUnknown(data['gap']!, _gapMeta),
      );
    } else if (isInserting) {
      context.missing(_gapMeta);
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DialogueLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DialogueLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      isLearner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_learner'],
      )!,
      japanese: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}japanese'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english'],
      )!,
      gap: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gap'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wrong'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $DialogueLinesTable createAlias(String alias) {
    return $DialogueLinesTable(attachedDatabase, alias);
  }
}

class DialogueLineRow extends DataClass implements Insertable<DialogueLineRow> {
  final String id;
  final bool isLearner;
  final String japanese;
  final String reading;
  final String romaji;
  final String english;
  final int gap;

  /// Wrong choices for the gap, separated by commas, some with "=meaning".
  final String wrong;
  final String lessonId;
  final int position;
  const DialogueLineRow({
    required this.id,
    required this.isLearner,
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
    required this.gap,
    required this.wrong,
    required this.lessonId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['is_learner'] = Variable<bool>(isLearner);
    map['japanese'] = Variable<String>(japanese);
    map['reading'] = Variable<String>(reading);
    map['romaji'] = Variable<String>(romaji);
    map['english'] = Variable<String>(english);
    map['gap'] = Variable<int>(gap);
    map['wrong'] = Variable<String>(wrong);
    map['lesson_id'] = Variable<String>(lessonId);
    map['position'] = Variable<int>(position);
    return map;
  }

  DialogueLinesCompanion toCompanion(bool nullToAbsent) {
    return DialogueLinesCompanion(
      id: Value(id),
      isLearner: Value(isLearner),
      japanese: Value(japanese),
      reading: Value(reading),
      romaji: Value(romaji),
      english: Value(english),
      gap: Value(gap),
      wrong: Value(wrong),
      lessonId: Value(lessonId),
      position: Value(position),
    );
  }

  factory DialogueLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DialogueLineRow(
      id: serializer.fromJson<String>(json['id']),
      isLearner: serializer.fromJson<bool>(json['isLearner']),
      japanese: serializer.fromJson<String>(json['japanese']),
      reading: serializer.fromJson<String>(json['reading']),
      romaji: serializer.fromJson<String>(json['romaji']),
      english: serializer.fromJson<String>(json['english']),
      gap: serializer.fromJson<int>(json['gap']),
      wrong: serializer.fromJson<String>(json['wrong']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isLearner': serializer.toJson<bool>(isLearner),
      'japanese': serializer.toJson<String>(japanese),
      'reading': serializer.toJson<String>(reading),
      'romaji': serializer.toJson<String>(romaji),
      'english': serializer.toJson<String>(english),
      'gap': serializer.toJson<int>(gap),
      'wrong': serializer.toJson<String>(wrong),
      'lessonId': serializer.toJson<String>(lessonId),
      'position': serializer.toJson<int>(position),
    };
  }

  DialogueLineRow copyWith({
    String? id,
    bool? isLearner,
    String? japanese,
    String? reading,
    String? romaji,
    String? english,
    int? gap,
    String? wrong,
    String? lessonId,
    int? position,
  }) => DialogueLineRow(
    id: id ?? this.id,
    isLearner: isLearner ?? this.isLearner,
    japanese: japanese ?? this.japanese,
    reading: reading ?? this.reading,
    romaji: romaji ?? this.romaji,
    english: english ?? this.english,
    gap: gap ?? this.gap,
    wrong: wrong ?? this.wrong,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
  );
  DialogueLineRow copyWithCompanion(DialogueLinesCompanion data) {
    return DialogueLineRow(
      id: data.id.present ? data.id.value : this.id,
      isLearner: data.isLearner.present ? data.isLearner.value : this.isLearner,
      japanese: data.japanese.present ? data.japanese.value : this.japanese,
      reading: data.reading.present ? data.reading.value : this.reading,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      english: data.english.present ? data.english.value : this.english,
      gap: data.gap.present ? data.gap.value : this.gap,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DialogueLineRow(')
          ..write('id: $id, ')
          ..write('isLearner: $isLearner, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('gap: $gap, ')
          ..write('wrong: $wrong, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    isLearner,
    japanese,
    reading,
    romaji,
    english,
    gap,
    wrong,
    lessonId,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DialogueLineRow &&
          other.id == this.id &&
          other.isLearner == this.isLearner &&
          other.japanese == this.japanese &&
          other.reading == this.reading &&
          other.romaji == this.romaji &&
          other.english == this.english &&
          other.gap == this.gap &&
          other.wrong == this.wrong &&
          other.lessonId == this.lessonId &&
          other.position == this.position);
}

class DialogueLinesCompanion extends UpdateCompanion<DialogueLineRow> {
  final Value<String> id;
  final Value<bool> isLearner;
  final Value<String> japanese;
  final Value<String> reading;
  final Value<String> romaji;
  final Value<String> english;
  final Value<int> gap;
  final Value<String> wrong;
  final Value<String> lessonId;
  final Value<int> position;
  final Value<int> rowid;
  const DialogueLinesCompanion({
    this.id = const Value.absent(),
    this.isLearner = const Value.absent(),
    this.japanese = const Value.absent(),
    this.reading = const Value.absent(),
    this.romaji = const Value.absent(),
    this.english = const Value.absent(),
    this.gap = const Value.absent(),
    this.wrong = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DialogueLinesCompanion.insert({
    required String id,
    required bool isLearner,
    required String japanese,
    required String reading,
    required String romaji,
    required String english,
    required int gap,
    required String wrong,
    required String lessonId,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       isLearner = Value(isLearner),
       japanese = Value(japanese),
       reading = Value(reading),
       romaji = Value(romaji),
       english = Value(english),
       gap = Value(gap),
       wrong = Value(wrong),
       lessonId = Value(lessonId),
       position = Value(position);
  static Insertable<DialogueLineRow> custom({
    Expression<String>? id,
    Expression<bool>? isLearner,
    Expression<String>? japanese,
    Expression<String>? reading,
    Expression<String>? romaji,
    Expression<String>? english,
    Expression<int>? gap,
    Expression<String>? wrong,
    Expression<String>? lessonId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isLearner != null) 'is_learner': isLearner,
      if (japanese != null) 'japanese': japanese,
      if (reading != null) 'reading': reading,
      if (romaji != null) 'romaji': romaji,
      if (english != null) 'english': english,
      if (gap != null) 'gap': gap,
      if (wrong != null) 'wrong': wrong,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DialogueLinesCompanion copyWith({
    Value<String>? id,
    Value<bool>? isLearner,
    Value<String>? japanese,
    Value<String>? reading,
    Value<String>? romaji,
    Value<String>? english,
    Value<int>? gap,
    Value<String>? wrong,
    Value<String>? lessonId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return DialogueLinesCompanion(
      id: id ?? this.id,
      isLearner: isLearner ?? this.isLearner,
      japanese: japanese ?? this.japanese,
      reading: reading ?? this.reading,
      romaji: romaji ?? this.romaji,
      english: english ?? this.english,
      gap: gap ?? this.gap,
      wrong: wrong ?? this.wrong,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isLearner.present) {
      map['is_learner'] = Variable<bool>(isLearner.value);
    }
    if (japanese.present) {
      map['japanese'] = Variable<String>(japanese.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (gap.present) {
      map['gap'] = Variable<int>(gap.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<String>(wrong.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DialogueLinesCompanion(')
          ..write('id: $id, ')
          ..write('isLearner: $isLearner, ')
          ..write('japanese: $japanese, ')
          ..write('reading: $reading, ')
          ..write('romaji: $romaji, ')
          ..write('english: $english, ')
          ..write('gap: $gap, ')
          ..write('wrong: $wrong, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserRow({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserRow copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserRow(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const SettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SettingRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      SettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LessonProgressTable extends LessonProgress
    with TableInfo<$LessonProgressTable, LessonProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstCompletedOnMeta = const VerificationMeta(
    'firstCompletedOn',
  );
  @override
  late final GeneratedColumn<String> firstCompletedOn = GeneratedColumn<String>(
    'first_completed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestAccuracyMeta = const VerificationMeta(
    'bestAccuracy',
  );
  @override
  late final GeneratedColumn<double> bestAccuracy = GeneratedColumn<double>(
    'best_accuracy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completionsMeta = const VerificationMeta(
    'completions',
  );
  @override
  late final GeneratedColumn<int> completions = GeneratedColumn<int>(
    'completions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    firstCompletedOn,
    bestAccuracy,
    completions,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('first_completed_on')) {
      context.handle(
        _firstCompletedOnMeta,
        firstCompletedOn.isAcceptableOrUnknown(
          data['first_completed_on']!,
          _firstCompletedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstCompletedOnMeta);
    }
    if (data.containsKey('best_accuracy')) {
      context.handle(
        _bestAccuracyMeta,
        bestAccuracy.isAcceptableOrUnknown(
          data['best_accuracy']!,
          _bestAccuracyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bestAccuracyMeta);
    }
    if (data.containsKey('completions')) {
      context.handle(
        _completionsMeta,
        completions.isAcceptableOrUnknown(
          data['completions']!,
          _completionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completionsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId};
  @override
  LessonProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonProgressRow(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      firstCompletedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_completed_on'],
      )!,
      bestAccuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}best_accuracy'],
      )!,
      completions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completions'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LessonProgressTable createAlias(String alias) {
    return $LessonProgressTable(attachedDatabase, alias);
  }
}

class LessonProgressRow extends DataClass
    implements Insertable<LessonProgressRow> {
  final String lessonId;
  final String firstCompletedOn;
  final double bestAccuracy;
  final int completions;
  final DateTime updatedAt;
  const LessonProgressRow({
    required this.lessonId,
    required this.firstCompletedOn,
    required this.bestAccuracy,
    required this.completions,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    map['first_completed_on'] = Variable<String>(firstCompletedOn);
    map['best_accuracy'] = Variable<double>(bestAccuracy);
    map['completions'] = Variable<int>(completions);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LessonProgressCompanion toCompanion(bool nullToAbsent) {
    return LessonProgressCompanion(
      lessonId: Value(lessonId),
      firstCompletedOn: Value(firstCompletedOn),
      bestAccuracy: Value(bestAccuracy),
      completions: Value(completions),
      updatedAt: Value(updatedAt),
    );
  }

  factory LessonProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonProgressRow(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      firstCompletedOn: serializer.fromJson<String>(json['firstCompletedOn']),
      bestAccuracy: serializer.fromJson<double>(json['bestAccuracy']),
      completions: serializer.fromJson<int>(json['completions']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'firstCompletedOn': serializer.toJson<String>(firstCompletedOn),
      'bestAccuracy': serializer.toJson<double>(bestAccuracy),
      'completions': serializer.toJson<int>(completions),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LessonProgressRow copyWith({
    String? lessonId,
    String? firstCompletedOn,
    double? bestAccuracy,
    int? completions,
    DateTime? updatedAt,
  }) => LessonProgressRow(
    lessonId: lessonId ?? this.lessonId,
    firstCompletedOn: firstCompletedOn ?? this.firstCompletedOn,
    bestAccuracy: bestAccuracy ?? this.bestAccuracy,
    completions: completions ?? this.completions,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LessonProgressRow copyWithCompanion(LessonProgressCompanion data) {
    return LessonProgressRow(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      firstCompletedOn: data.firstCompletedOn.present
          ? data.firstCompletedOn.value
          : this.firstCompletedOn,
      bestAccuracy: data.bestAccuracy.present
          ? data.bestAccuracy.value
          : this.bestAccuracy,
      completions: data.completions.present
          ? data.completions.value
          : this.completions,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressRow(')
          ..write('lessonId: $lessonId, ')
          ..write('firstCompletedOn: $firstCompletedOn, ')
          ..write('bestAccuracy: $bestAccuracy, ')
          ..write('completions: $completions, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    lessonId,
    firstCompletedOn,
    bestAccuracy,
    completions,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonProgressRow &&
          other.lessonId == this.lessonId &&
          other.firstCompletedOn == this.firstCompletedOn &&
          other.bestAccuracy == this.bestAccuracy &&
          other.completions == this.completions &&
          other.updatedAt == this.updatedAt);
}

class LessonProgressCompanion extends UpdateCompanion<LessonProgressRow> {
  final Value<String> lessonId;
  final Value<String> firstCompletedOn;
  final Value<double> bestAccuracy;
  final Value<int> completions;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LessonProgressCompanion({
    this.lessonId = const Value.absent(),
    this.firstCompletedOn = const Value.absent(),
    this.bestAccuracy = const Value.absent(),
    this.completions = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonProgressCompanion.insert({
    required String lessonId,
    required String firstCompletedOn,
    required double bestAccuracy,
    required int completions,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       firstCompletedOn = Value(firstCompletedOn),
       bestAccuracy = Value(bestAccuracy),
       completions = Value(completions),
       updatedAt = Value(updatedAt);
  static Insertable<LessonProgressRow> custom({
    Expression<String>? lessonId,
    Expression<String>? firstCompletedOn,
    Expression<double>? bestAccuracy,
    Expression<int>? completions,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (firstCompletedOn != null) 'first_completed_on': firstCompletedOn,
      if (bestAccuracy != null) 'best_accuracy': bestAccuracy,
      if (completions != null) 'completions': completions,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonProgressCompanion copyWith({
    Value<String>? lessonId,
    Value<String>? firstCompletedOn,
    Value<double>? bestAccuracy,
    Value<int>? completions,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LessonProgressCompanion(
      lessonId: lessonId ?? this.lessonId,
      firstCompletedOn: firstCompletedOn ?? this.firstCompletedOn,
      bestAccuracy: bestAccuracy ?? this.bestAccuracy,
      completions: completions ?? this.completions,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (firstCompletedOn.present) {
      map['first_completed_on'] = Variable<String>(firstCompletedOn.value);
    }
    if (bestAccuracy.present) {
      map['best_accuracy'] = Variable<double>(bestAccuracy.value);
    }
    if (completions.present) {
      map['completions'] = Variable<int>(completions.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('firstCompletedOn: $firstCompletedOn, ')
          ..write('bestAccuracy: $bestAccuracy, ')
          ..write('completions: $completions, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $XpTransactionsTable extends XpTransactions
    with TableInfo<$XpTransactionsTable, XpRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _earnedOnMeta = const VerificationMeta(
    'earnedOn',
  );
  @override
  late final GeneratedColumn<String> earnedOn = GeneratedColumn<String>(
    'earned_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    source,
    earnedOn,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('earned_on')) {
      context.handle(
        _earnedOnMeta,
        earnedOn.isAcceptableOrUnknown(data['earned_on']!, _earnedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_earnedOnMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XpRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      earnedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}earned_on'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $XpTransactionsTable createAlias(String alias) {
    return $XpTransactionsTable(attachedDatabase, alias);
  }
}

class XpRow extends DataClass implements Insertable<XpRow> {
  final String id;
  final int amount;
  final String source;
  final String earnedOn;
  final DateTime createdAt;
  const XpRow({
    required this.id,
    required this.amount,
    required this.source,
    required this.earnedOn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount'] = Variable<int>(amount);
    map['source'] = Variable<String>(source);
    map['earned_on'] = Variable<String>(earnedOn);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  XpTransactionsCompanion toCompanion(bool nullToAbsent) {
    return XpTransactionsCompanion(
      id: Value(id),
      amount: Value(amount),
      source: Value(source),
      earnedOn: Value(earnedOn),
      createdAt: Value(createdAt),
    );
  }

  factory XpRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpRow(
      id: serializer.fromJson<String>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      source: serializer.fromJson<String>(json['source']),
      earnedOn: serializer.fromJson<String>(json['earnedOn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amount': serializer.toJson<int>(amount),
      'source': serializer.toJson<String>(source),
      'earnedOn': serializer.toJson<String>(earnedOn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  XpRow copyWith({
    String? id,
    int? amount,
    String? source,
    String? earnedOn,
    DateTime? createdAt,
  }) => XpRow(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    source: source ?? this.source,
    earnedOn: earnedOn ?? this.earnedOn,
    createdAt: createdAt ?? this.createdAt,
  );
  XpRow copyWithCompanion(XpTransactionsCompanion data) {
    return XpRow(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      source: data.source.present ? data.source.value : this.source,
      earnedOn: data.earnedOn.present ? data.earnedOn.value : this.earnedOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpRow(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('source: $source, ')
          ..write('earnedOn: $earnedOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amount, source, earnedOn, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpRow &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.source == this.source &&
          other.earnedOn == this.earnedOn &&
          other.createdAt == this.createdAt);
}

class XpTransactionsCompanion extends UpdateCompanion<XpRow> {
  final Value<String> id;
  final Value<int> amount;
  final Value<String> source;
  final Value<String> earnedOn;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const XpTransactionsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.source = const Value.absent(),
    this.earnedOn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  XpTransactionsCompanion.insert({
    required String id,
    required int amount,
    required String source,
    required String earnedOn,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amount = Value(amount),
       source = Value(source),
       earnedOn = Value(earnedOn),
       createdAt = Value(createdAt);
  static Insertable<XpRow> custom({
    Expression<String>? id,
    Expression<int>? amount,
    Expression<String>? source,
    Expression<String>? earnedOn,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (source != null) 'source': source,
      if (earnedOn != null) 'earned_on': earnedOn,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  XpTransactionsCompanion copyWith({
    Value<String>? id,
    Value<int>? amount,
    Value<String>? source,
    Value<String>? earnedOn,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return XpTransactionsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      source: source ?? this.source,
      earnedOn: earnedOn ?? this.earnedOn,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (earnedOn.present) {
      map['earned_on'] = Variable<String>(earnedOn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('source: $source, ')
          ..write('earnedOn: $earnedOn, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreakDaysTable extends StreakDays
    with TableInfo<$StreakDaysTable, StreakDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excusedMeta = const VerificationMeta(
    'excused',
  );
  @override
  late final GeneratedColumn<bool> excused = GeneratedColumn<bool>(
    'excused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, excused, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<StreakDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('excused')) {
      context.handle(
        _excusedMeta,
        excused.isAcceptableOrUnknown(data['excused']!, _excusedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  StreakDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreakDayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      excused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excused'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StreakDaysTable createAlias(String alias) {
    return $StreakDaysTable(attachedDatabase, alias);
  }
}

class StreakDayRow extends DataClass implements Insertable<StreakDayRow> {
  final String day;

  /// A missed day covered by an absence note, rather than a day with a lesson.
  final bool excused;
  final DateTime createdAt;
  const StreakDayRow({
    required this.day,
    required this.excused,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['excused'] = Variable<bool>(excused);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StreakDaysCompanion toCompanion(bool nullToAbsent) {
    return StreakDaysCompanion(
      day: Value(day),
      excused: Value(excused),
      createdAt: Value(createdAt),
    );
  }

  factory StreakDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreakDayRow(
      day: serializer.fromJson<String>(json['day']),
      excused: serializer.fromJson<bool>(json['excused']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'excused': serializer.toJson<bool>(excused),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StreakDayRow copyWith({String? day, bool? excused, DateTime? createdAt}) =>
      StreakDayRow(
        day: day ?? this.day,
        excused: excused ?? this.excused,
        createdAt: createdAt ?? this.createdAt,
      );
  StreakDayRow copyWithCompanion(StreakDaysCompanion data) {
    return StreakDayRow(
      day: data.day.present ? data.day.value : this.day,
      excused: data.excused.present ? data.excused.value : this.excused,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreakDayRow(')
          ..write('day: $day, ')
          ..write('excused: $excused, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, excused, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreakDayRow &&
          other.day == this.day &&
          other.excused == this.excused &&
          other.createdAt == this.createdAt);
}

class StreakDaysCompanion extends UpdateCompanion<StreakDayRow> {
  final Value<String> day;
  final Value<bool> excused;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StreakDaysCompanion({
    this.day = const Value.absent(),
    this.excused = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StreakDaysCompanion.insert({
    required String day,
    this.excused = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       createdAt = Value(createdAt);
  static Insertable<StreakDayRow> custom({
    Expression<String>? day,
    Expression<bool>? excused,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (excused != null) 'excused': excused,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StreakDaysCompanion copyWith({
    Value<String>? day,
    Value<bool>? excused,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StreakDaysCompanion(
      day: day ?? this.day,
      excused: excused ?? this.excused,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (excused.present) {
      map['excused'] = Variable<bool>(excused.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakDaysCompanion(')
          ..write('day: $day, ')
          ..write('excused: $excused, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestRewardsTable extends QuestRewards
    with TableInfo<$QuestRewardsTable, QuestRewardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestRewardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questMeta = const VerificationMeta('quest');
  @override
  late final GeneratedColumn<String> quest = GeneratedColumn<String>(
    'quest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, quest, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quest_rewards';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestRewardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('quest')) {
      context.handle(
        _questMeta,
        quest.isAcceptableOrUnknown(data['quest']!, _questMeta),
      );
    } else if (isInserting) {
      context.missing(_questMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, quest};
  @override
  QuestRewardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestRewardRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      quest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quest'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QuestRewardsTable createAlias(String alias) {
    return $QuestRewardsTable(attachedDatabase, alias);
  }
}

class QuestRewardRow extends DataClass implements Insertable<QuestRewardRow> {
  final String day;
  final String quest;
  final DateTime createdAt;
  const QuestRewardRow({
    required this.day,
    required this.quest,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['quest'] = Variable<String>(quest);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QuestRewardsCompanion toCompanion(bool nullToAbsent) {
    return QuestRewardsCompanion(
      day: Value(day),
      quest: Value(quest),
      createdAt: Value(createdAt),
    );
  }

  factory QuestRewardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestRewardRow(
      day: serializer.fromJson<String>(json['day']),
      quest: serializer.fromJson<String>(json['quest']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'quest': serializer.toJson<String>(quest),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QuestRewardRow copyWith({String? day, String? quest, DateTime? createdAt}) =>
      QuestRewardRow(
        day: day ?? this.day,
        quest: quest ?? this.quest,
        createdAt: createdAt ?? this.createdAt,
      );
  QuestRewardRow copyWithCompanion(QuestRewardsCompanion data) {
    return QuestRewardRow(
      day: data.day.present ? data.day.value : this.day,
      quest: data.quest.present ? data.quest.value : this.quest,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestRewardRow(')
          ..write('day: $day, ')
          ..write('quest: $quest, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, quest, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestRewardRow &&
          other.day == this.day &&
          other.quest == this.quest &&
          other.createdAt == this.createdAt);
}

class QuestRewardsCompanion extends UpdateCompanion<QuestRewardRow> {
  final Value<String> day;
  final Value<String> quest;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const QuestRewardsCompanion({
    this.day = const Value.absent(),
    this.quest = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestRewardsCompanion.insert({
    required String day,
    required String quest,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       quest = Value(quest),
       createdAt = Value(createdAt);
  static Insertable<QuestRewardRow> custom({
    Expression<String>? day,
    Expression<String>? quest,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (quest != null) 'quest': quest,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestRewardsCompanion copyWith({
    Value<String>? day,
    Value<String>? quest,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return QuestRewardsCompanion(
      day: day ?? this.day,
      quest: quest ?? this.quest,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (quest.present) {
      map['quest'] = Variable<String>(quest.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestRewardsCompanion(')
          ..write('day: $day, ')
          ..write('quest: $quest, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementUnlocksTable extends AchievementUnlocks
    with TableInfo<$AchievementUnlocksTable, AchievementUnlockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementUnlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedOnMeta = const VerificationMeta(
    'unlockedOn',
  );
  @override
  late final GeneratedColumn<String> unlockedOn = GeneratedColumn<String>(
    'unlocked_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, unlockedOn, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement_unlocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementUnlockRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unlocked_on')) {
      context.handle(
        _unlockedOnMeta,
        unlockedOn.isAcceptableOrUnknown(data['unlocked_on']!, _unlockedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedOnMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AchievementUnlockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementUnlockRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unlockedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unlocked_on'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AchievementUnlocksTable createAlias(String alias) {
    return $AchievementUnlocksTable(attachedDatabase, alias);
  }
}

class AchievementUnlockRow extends DataClass
    implements Insertable<AchievementUnlockRow> {
  final String id;
  final String unlockedOn;
  final DateTime createdAt;
  const AchievementUnlockRow({
    required this.id,
    required this.unlockedOn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unlocked_on'] = Variable<String>(unlockedOn);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AchievementUnlocksCompanion toCompanion(bool nullToAbsent) {
    return AchievementUnlocksCompanion(
      id: Value(id),
      unlockedOn: Value(unlockedOn),
      createdAt: Value(createdAt),
    );
  }

  factory AchievementUnlockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementUnlockRow(
      id: serializer.fromJson<String>(json['id']),
      unlockedOn: serializer.fromJson<String>(json['unlockedOn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unlockedOn': serializer.toJson<String>(unlockedOn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AchievementUnlockRow copyWith({
    String? id,
    String? unlockedOn,
    DateTime? createdAt,
  }) => AchievementUnlockRow(
    id: id ?? this.id,
    unlockedOn: unlockedOn ?? this.unlockedOn,
    createdAt: createdAt ?? this.createdAt,
  );
  AchievementUnlockRow copyWithCompanion(AchievementUnlocksCompanion data) {
    return AchievementUnlockRow(
      id: data.id.present ? data.id.value : this.id,
      unlockedOn: data.unlockedOn.present
          ? data.unlockedOn.value
          : this.unlockedOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementUnlockRow(')
          ..write('id: $id, ')
          ..write('unlockedOn: $unlockedOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, unlockedOn, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementUnlockRow &&
          other.id == this.id &&
          other.unlockedOn == this.unlockedOn &&
          other.createdAt == this.createdAt);
}

class AchievementUnlocksCompanion
    extends UpdateCompanion<AchievementUnlockRow> {
  final Value<String> id;
  final Value<String> unlockedOn;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AchievementUnlocksCompanion({
    this.id = const Value.absent(),
    this.unlockedOn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementUnlocksCompanion.insert({
    required String id,
    required String unlockedOn,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unlockedOn = Value(unlockedOn),
       createdAt = Value(createdAt);
  static Insertable<AchievementUnlockRow> custom({
    Expression<String>? id,
    Expression<String>? unlockedOn,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unlockedOn != null) 'unlocked_on': unlockedOn,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementUnlocksCompanion copyWith({
    Value<String>? id,
    Value<String>? unlockedOn,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AchievementUnlocksCompanion(
      id: id ?? this.id,
      unlockedOn: unlockedOn ?? this.unlockedOn,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unlockedOn.present) {
      map['unlocked_on'] = Variable<String>(unlockedOn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementUnlocksCompanion(')
          ..write('id: $id, ')
          ..write('unlockedOn: $unlockedOn, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewSchedulesTable extends ReviewSchedules
    with TableInfo<$ReviewSchedulesTable, ReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueOnMeta = const VerificationMeta('dueOn');
  @override
  late final GeneratedColumn<String> dueOn = GeneratedColumn<String>(
    'due_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mistakesMeta = const VerificationMeta(
    'mistakes',
  );
  @override
  late final GeneratedColumn<int> mistakes = GeneratedColumn<int>(
    'mistakes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isMissedMeta = const VerificationMeta(
    'isMissed',
  );
  @override
  late final GeneratedColumn<bool> isMissed = GeneratedColumn<bool>(
    'is_missed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_missed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    step,
    dueOn,
    mistakes,
    isMissed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('due_on')) {
      context.handle(
        _dueOnMeta,
        dueOn.isAcceptableOrUnknown(data['due_on']!, _dueOnMeta),
      );
    } else if (isInserting) {
      context.missing(_dueOnMeta);
    }
    if (data.containsKey('mistakes')) {
      context.handle(
        _mistakesMeta,
        mistakes.isAcceptableOrUnknown(data['mistakes']!, _mistakesMeta),
      );
    } else if (isInserting) {
      context.missing(_mistakesMeta);
    }
    if (data.containsKey('is_missed')) {
      context.handle(
        _isMissedMeta,
        isMissed.isAcceptableOrUnknown(data['is_missed']!, _isMissedMeta),
      );
    } else if (isInserting) {
      context.missing(_isMissedMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  ReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      dueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_on'],
      )!,
      mistakes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mistakes'],
      )!,
      isMissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_missed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReviewSchedulesTable createAlias(String alias) {
    return $ReviewSchedulesTable(attachedDatabase, alias);
  }
}

class ReviewRow extends DataClass implements Insertable<ReviewRow> {
  final String itemId;
  final int step;
  final String dueOn;
  final int mistakes;
  final bool isMissed;
  final DateTime updatedAt;
  const ReviewRow({
    required this.itemId,
    required this.step,
    required this.dueOn,
    required this.mistakes,
    required this.isMissed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['step'] = Variable<int>(step);
    map['due_on'] = Variable<String>(dueOn);
    map['mistakes'] = Variable<int>(mistakes);
    map['is_missed'] = Variable<bool>(isMissed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReviewSchedulesCompanion toCompanion(bool nullToAbsent) {
    return ReviewSchedulesCompanion(
      itemId: Value(itemId),
      step: Value(step),
      dueOn: Value(dueOn),
      mistakes: Value(mistakes),
      isMissed: Value(isMissed),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReviewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      step: serializer.fromJson<int>(json['step']),
      dueOn: serializer.fromJson<String>(json['dueOn']),
      mistakes: serializer.fromJson<int>(json['mistakes']),
      isMissed: serializer.fromJson<bool>(json['isMissed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'step': serializer.toJson<int>(step),
      'dueOn': serializer.toJson<String>(dueOn),
      'mistakes': serializer.toJson<int>(mistakes),
      'isMissed': serializer.toJson<bool>(isMissed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReviewRow copyWith({
    String? itemId,
    int? step,
    String? dueOn,
    int? mistakes,
    bool? isMissed,
    DateTime? updatedAt,
  }) => ReviewRow(
    itemId: itemId ?? this.itemId,
    step: step ?? this.step,
    dueOn: dueOn ?? this.dueOn,
    mistakes: mistakes ?? this.mistakes,
    isMissed: isMissed ?? this.isMissed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReviewRow copyWithCompanion(ReviewSchedulesCompanion data) {
    return ReviewRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      step: data.step.present ? data.step.value : this.step,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      mistakes: data.mistakes.present ? data.mistakes.value : this.mistakes,
      isMissed: data.isMissed.present ? data.isMissed.value : this.isMissed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRow(')
          ..write('itemId: $itemId, ')
          ..write('step: $step, ')
          ..write('dueOn: $dueOn, ')
          ..write('mistakes: $mistakes, ')
          ..write('isMissed: $isMissed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(itemId, step, dueOn, mistakes, isMissed, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewRow &&
          other.itemId == this.itemId &&
          other.step == this.step &&
          other.dueOn == this.dueOn &&
          other.mistakes == this.mistakes &&
          other.isMissed == this.isMissed &&
          other.updatedAt == this.updatedAt);
}

class ReviewSchedulesCompanion extends UpdateCompanion<ReviewRow> {
  final Value<String> itemId;
  final Value<int> step;
  final Value<String> dueOn;
  final Value<int> mistakes;
  final Value<bool> isMissed;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReviewSchedulesCompanion({
    this.itemId = const Value.absent(),
    this.step = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.mistakes = const Value.absent(),
    this.isMissed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewSchedulesCompanion.insert({
    required String itemId,
    required int step,
    required String dueOn,
    required int mistakes,
    required bool isMissed,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       step = Value(step),
       dueOn = Value(dueOn),
       mistakes = Value(mistakes),
       isMissed = Value(isMissed),
       updatedAt = Value(updatedAt);
  static Insertable<ReviewRow> custom({
    Expression<String>? itemId,
    Expression<int>? step,
    Expression<String>? dueOn,
    Expression<int>? mistakes,
    Expression<bool>? isMissed,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (step != null) 'step': step,
      if (dueOn != null) 'due_on': dueOn,
      if (mistakes != null) 'mistakes': mistakes,
      if (isMissed != null) 'is_missed': isMissed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewSchedulesCompanion copyWith({
    Value<String>? itemId,
    Value<int>? step,
    Value<String>? dueOn,
    Value<int>? mistakes,
    Value<bool>? isMissed,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReviewSchedulesCompanion(
      itemId: itemId ?? this.itemId,
      step: step ?? this.step,
      dueOn: dueOn ?? this.dueOn,
      mistakes: mistakes ?? this.mistakes,
      isMissed: isMissed ?? this.isMissed,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<String>(dueOn.value);
    }
    if (mistakes.present) {
      map['mistakes'] = Variable<int>(mistakes.value);
    }
    if (isMissed.present) {
      map['is_missed'] = Variable<bool>(isMissed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewSchedulesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('step: $step, ')
          ..write('dueOn: $dueOn, ')
          ..write('mistakes: $mistakes, ')
          ..write('isMissed: $isMissed, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CoursesTable courses = $CoursesTable(this);
  late final $UnitsTable units = $UnitsTable(this);
  late final $LessonsTable lessons = $LessonsTable(this);
  late final $KanaCharactersTable kanaCharacters = $KanaCharactersTable(this);
  late final $VocabularyTable vocabulary = $VocabularyTable(this);
  late final $SoundPointsTable soundPoints = $SoundPointsTable(this);
  late final $SoundWordsTable soundWords = $SoundWordsTable(this);
  late final $GrammarPointsTable grammarPoints = $GrammarPointsTable(this);
  late final $GrammarSentencesTable grammarSentences = $GrammarSentencesTable(
    this,
  );
  late final $GrammarChangesTable grammarChanges = $GrammarChangesTable(this);
  late final $KanjiCharactersTable kanjiCharacters = $KanjiCharactersTable(
    this,
  );
  late final $KanjiWordsTable kanjiWords = $KanjiWordsTable(this);
  late final $DialoguesTable dialogues = $DialoguesTable(this);
  late final $DialogueLinesTable dialogueLines = $DialogueLinesTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $LessonProgressTable lessonProgress = $LessonProgressTable(this);
  late final $XpTransactionsTable xpTransactions = $XpTransactionsTable(this);
  late final $StreakDaysTable streakDays = $StreakDaysTable(this);
  late final $QuestRewardsTable questRewards = $QuestRewardsTable(this);
  late final $AchievementUnlocksTable achievementUnlocks =
      $AchievementUnlocksTable(this);
  late final $ReviewSchedulesTable reviewSchedules = $ReviewSchedulesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    courses,
    units,
    lessons,
    kanaCharacters,
    vocabulary,
    soundPoints,
    soundWords,
    grammarPoints,
    grammarSentences,
    grammarChanges,
    kanjiCharacters,
    kanjiWords,
    dialogues,
    dialogueLines,
    users,
    settings,
    lessonProgress,
    xpTransactions,
    streakDays,
    questRewards,
    achievementUnlocks,
    reviewSchedules,
  ];
}

typedef $$CoursesTableCreateCompanionBuilder = CoursesCompanion Function({
  required String id,
  required String title,
  Value<int> rowid,
});
typedef $$CoursesTableUpdateCompanionBuilder = CoursesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<int> rowid,
});

final class $$CoursesTableReferences
    extends BaseReferences<_$AppDatabase, $CoursesTable, CourseRow> {
  $$CoursesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UnitsTable, List<UnitRow>> _unitsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.units,
    aliasName: 'courses__id__units__course_id',
  );

  $$UnitsTableProcessedTableManager get unitsRefs {
    final manager = $$UnitsTableTableManager(
      $_db,
      $_db.units,
    ).filter((f) => f.courseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_unitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CoursesTableFilterComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> unitsRefs(
    Expression<bool> Function($$UnitsTableFilterComposer f) f,
  ) {
    final $$UnitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.courseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitsTableFilterComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  Expression<T> unitsRefs<T extends Object>(
    Expression<T> Function($$UnitsTableAnnotationComposer a) f,
  ) {
    final $$UnitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.courseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitsTableAnnotationComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CoursesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoursesTable,
          CourseRow,
          $$CoursesTableFilterComposer,
          $$CoursesTableOrderingComposer,
          $$CoursesTableAnnotationComposer,
          $$CoursesTableCreateCompanionBuilder,
          $$CoursesTableUpdateCompanionBuilder,
          (CourseRow, $$CoursesTableReferences),
          CourseRow,
          PrefetchHooks Function({bool unitsRefs})
        > {
  $$CoursesTableTableManager(_$AppDatabase db, $CoursesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CoursesCompanion(id: id, title: title, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<int> rowid = const Value.absent(),
          }) => CoursesCompanion.insert(id: id, title: title, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoursesTable, CourseRow>(table),
                  $$CoursesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({unitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (unitsRefs) db.units],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (unitsRefs)
                    await $_getPrefetchedDataByColumns<
                      CourseRow,
                      $CoursesTable,
                      UnitRow,
                      $UnitsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CoursesTableReferences._unitsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$CoursesTableReferences(db, table, p0).unitsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'course_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CoursesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoursesTable,
      CourseRow,
      $$CoursesTableFilterComposer,
      $$CoursesTableOrderingComposer,
      $$CoursesTableAnnotationComposer,
      $$CoursesTableCreateCompanionBuilder,
      $$CoursesTableUpdateCompanionBuilder,
      (CourseRow, $$CoursesTableReferences),
      CourseRow,
      PrefetchHooks Function({bool unitsRefs})
    >;
typedef $$UnitsTableCreateCompanionBuilder = UnitsCompanion Function({
  required String id,
  required String courseId,
  required int position,
  required String stage,
  Value<String?> icon,
  required String title,
  required String subtitle,
  Value<int> rowid,
});
typedef $$UnitsTableUpdateCompanionBuilder = UnitsCompanion Function({
  Value<String> id,
  Value<String> courseId,
  Value<int> position,
  Value<String> stage,
  Value<String?> icon,
  Value<String> title,
  Value<String> subtitle,
  Value<int> rowid,
});

final class $$UnitsTableReferences
    extends BaseReferences<_$AppDatabase, $UnitsTable, UnitRow> {
  $$UnitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CoursesTable _courseIdTable(_$AppDatabase db) =>
      db.courses.createAlias('units__course_id__courses__id');

  $$CoursesTableProcessedTableManager get courseId {
    final $_column = $_itemColumn<String>('course_id')!;

    final manager = $$CoursesTableTableManager(
      $_db,
      $_db.courses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_courseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LessonsTable, List<LessonRow>> _lessonsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.lessons,
    aliasName: 'units__id__lessons__unit_id',
  );

  $$LessonsTableProcessedTableManager get lessonsRefs {
    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.unitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lessonsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UnitsTableFilterComposer extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  $$CoursesTableFilterComposer get courseId {
    final $$CoursesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableFilterComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lessonsRefs(
    Expression<bool> Function($$LessonsTableFilterComposer f) f,
  ) {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.unitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  $$CoursesTableOrderingComposer get courseId {
    final $$CoursesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableOrderingComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  $$CoursesTableAnnotationComposer get courseId {
    final $$CoursesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableAnnotationComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lessonsRefs<T extends Object>(
    Expression<T> Function($$LessonsTableAnnotationComposer a) f,
  ) {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.unitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UnitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnitsTable,
          UnitRow,
          $$UnitsTableFilterComposer,
          $$UnitsTableOrderingComposer,
          $$UnitsTableAnnotationComposer,
          $$UnitsTableCreateCompanionBuilder,
          $$UnitsTableUpdateCompanionBuilder,
          (UnitRow, $$UnitsTableReferences),
          UnitRow,
          PrefetchHooks Function({bool courseId, bool lessonsRefs})
        > {
  $$UnitsTableTableManager(_$AppDatabase db, $UnitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion(
                id: id,
                courseId: courseId,
                position: position,
                stage: stage,
                icon: icon,
                title: title,
                subtitle: subtitle,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required int position,
                required String stage,
                Value<String?> icon = const Value.absent(),
                required String title,
                required String subtitle,
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion.insert(
                id: id,
                courseId: courseId,
                position: position,
                stage: stage,
                icon: icon,
                title: title,
                subtitle: subtitle,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnitsTable, UnitRow>(table),
                  $$UnitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({courseId = false, lessonsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (lessonsRefs) db.lessons],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (courseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.courseId,
                        referencedTable: $$UnitsTableReferences._courseIdTable(
                          db,
                        ),
                        referencedColumn: $$UnitsTableReferences
                            ._courseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (lessonsRefs)
                    await $_getPrefetchedDataByColumns<
                      UnitRow,
                      $UnitsTable,
                      LessonRow,
                      $LessonsTable
                    >(
                      currentTable: table,
                      referencedTable: $$UnitsTableReferences._lessonsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$UnitsTableReferences(db, table, p0).lessonsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'unit_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnitsTable,
      UnitRow,
      $$UnitsTableFilterComposer,
      $$UnitsTableOrderingComposer,
      $$UnitsTableAnnotationComposer,
      $$UnitsTableCreateCompanionBuilder,
      $$UnitsTableUpdateCompanionBuilder,
      (UnitRow, $$UnitsTableReferences),
      UnitRow,
      PrefetchHooks Function({bool courseId, bool lessonsRefs})
    >;
typedef $$LessonsTableCreateCompanionBuilder = LessonsCompanion Function({
  required String id,
  required String unitId,
  required int position,
  required String title,
  required String subtitle,
  required int xpReward,
  Value<int> rowid,
});
typedef $$LessonsTableUpdateCompanionBuilder = LessonsCompanion Function({
  Value<String> id,
  Value<String> unitId,
  Value<int> position,
  Value<String> title,
  Value<String> subtitle,
  Value<int> xpReward,
  Value<int> rowid,
});

final class $$LessonsTableReferences
    extends BaseReferences<_$AppDatabase, $LessonsTable, LessonRow> {
  $$LessonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UnitsTable _unitIdTable(_$AppDatabase db) =>
      db.units.createAlias('lessons__unit_id__units__id');

  $$UnitsTableProcessedTableManager get unitId {
    final $_column = $_itemColumn<String>('unit_id')!;

    final manager = $$UnitsTableTableManager(
      $_db,
      $_db.units,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_unitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$KanaCharactersTable, List<KanaRow>>
  _kanaCharactersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kanaCharacters,
    aliasName: 'lessons__id__kana_characters__lesson_id',
  );

  $$KanaCharactersTableProcessedTableManager get kanaCharactersRefs {
    final manager = $$KanaCharactersTableTableManager(
      $_db,
      $_db.kanaCharacters,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_kanaCharactersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VocabularyTable, List<WordRow>>
  _vocabularyRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.vocabulary,
    aliasName: 'lessons__id__vocabulary__lesson_id',
  );

  $$VocabularyTableProcessedTableManager get vocabularyRefs {
    final manager = $$VocabularyTableTableManager(
      $_db,
      $_db.vocabulary,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_vocabularyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundPointsTable, List<SoundPointRow>>
  _soundPointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundPoints,
    aliasName: 'lessons__id__sound_points__lesson_id',
  );

  $$SoundPointsTableProcessedTableManager get soundPointsRefs {
    final manager = $$SoundPointsTableTableManager(
      $_db,
      $_db.soundPoints,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundPointsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SoundWordsTable, List<SoundWordRow>>
  _soundWordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.soundWords,
    aliasName: 'lessons__id__sound_words__lesson_id',
  );

  $$SoundWordsTableProcessedTableManager get soundWordsRefs {
    final manager = $$SoundWordsTableTableManager(
      $_db,
      $_db.soundWords,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_soundWordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrammarPointsTable, List<GrammarPointRow>>
  _grammarPointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.grammarPoints,
    aliasName: 'lessons__id__grammar_points__lesson_id',
  );

  $$GrammarPointsTableProcessedTableManager get grammarPointsRefs {
    final manager = $$GrammarPointsTableTableManager(
      $_db,
      $_db.grammarPoints,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_grammarPointsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrammarSentencesTable, List<GrammarSentenceRow>>
  _grammarSentencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.grammarSentences,
    aliasName: 'lessons__id__grammar_sentences__lesson_id',
  );

  $$GrammarSentencesTableProcessedTableManager get grammarSentencesRefs {
    final manager = $$GrammarSentencesTableTableManager(
      $_db,
      $_db.grammarSentences,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _grammarSentencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrammarChangesTable, List<GrammarChangeRow>>
  _grammarChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.grammarChanges,
    aliasName: 'lessons__id__grammar_changes__lesson_id',
  );

  $$GrammarChangesTableProcessedTableManager get grammarChangesRefs {
    final manager = $$GrammarChangesTableTableManager(
      $_db,
      $_db.grammarChanges,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_grammarChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KanjiCharactersTable, List<KanjiRow>>
  _kanjiCharactersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kanjiCharacters,
    aliasName: 'lessons__id__kanji_characters__lesson_id',
  );

  $$KanjiCharactersTableProcessedTableManager get kanjiCharactersRefs {
    final manager = $$KanjiCharactersTableTableManager(
      $_db,
      $_db.kanjiCharacters,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _kanjiCharactersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DialoguesTable, List<DialogueRow>>
  _dialoguesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dialogues,
    aliasName: 'lessons__id__dialogues__lesson_id',
  );

  $$DialoguesTableProcessedTableManager get dialoguesRefs {
    final manager = $$DialoguesTableTableManager(
      $_db,
      $_db.dialogues,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dialoguesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DialogueLinesTable, List<DialogueLineRow>>
  _dialogueLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dialogueLines,
    aliasName: 'lessons__id__dialogue_lines__lesson_id',
  );

  $$DialogueLinesTableProcessedTableManager get dialogueLinesRefs {
    final manager = $$DialogueLinesTableTableManager(
      $_db,
      $_db.dialogueLines,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dialogueLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LessonsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpReward => $composableBuilder(
    column: $table.xpReward,
    builder: (column) => ColumnFilters(column),
  );

  $$UnitsTableFilterComposer get unitId {
    final $$UnitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitId,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitsTableFilterComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> kanaCharactersRefs(
    Expression<bool> Function($$KanaCharactersTableFilterComposer f) f,
  ) {
    final $$KanaCharactersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kanaCharacters,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanaCharactersTableFilterComposer(
            $db: $db,
            $table: $db.kanaCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vocabularyRefs(
    Expression<bool> Function($$VocabularyTableFilterComposer f) f,
  ) {
    final $$VocabularyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vocabulary,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VocabularyTableFilterComposer(
            $db: $db,
            $table: $db.vocabulary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundPointsRefs(
    Expression<bool> Function($$SoundPointsTableFilterComposer f) f,
  ) {
    final $$SoundPointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundPoints,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundPointsTableFilterComposer(
            $db: $db,
            $table: $db.soundPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> soundWordsRefs(
    Expression<bool> Function($$SoundWordsTableFilterComposer f) f,
  ) {
    final $$SoundWordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundWords,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundWordsTableFilterComposer(
            $db: $db,
            $table: $db.soundWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grammarPointsRefs(
    Expression<bool> Function($$GrammarPointsTableFilterComposer f) f,
  ) {
    final $$GrammarPointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarPoints,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarPointsTableFilterComposer(
            $db: $db,
            $table: $db.grammarPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grammarSentencesRefs(
    Expression<bool> Function($$GrammarSentencesTableFilterComposer f) f,
  ) {
    final $$GrammarSentencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableFilterComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grammarChangesRefs(
    Expression<bool> Function($$GrammarChangesTableFilterComposer f) f,
  ) {
    final $$GrammarChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarChanges,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarChangesTableFilterComposer(
            $db: $db,
            $table: $db.grammarChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kanjiCharactersRefs(
    Expression<bool> Function($$KanjiCharactersTableFilterComposer f) f,
  ) {
    final $$KanjiCharactersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kanjiCharacters,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiCharactersTableFilterComposer(
            $db: $db,
            $table: $db.kanjiCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dialoguesRefs(
    Expression<bool> Function($$DialoguesTableFilterComposer f) f,
  ) {
    final $$DialoguesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dialogues,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DialoguesTableFilterComposer(
            $db: $db,
            $table: $db.dialogues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dialogueLinesRefs(
    Expression<bool> Function($$DialogueLinesTableFilterComposer f) f,
  ) {
    final $$DialogueLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dialogueLines,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DialogueLinesTableFilterComposer(
            $db: $db,
            $table: $db.dialogueLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpReward => $composableBuilder(
    column: $table.xpReward,
    builder: (column) => ColumnOrderings(column),
  );

  $$UnitsTableOrderingComposer get unitId {
    final $$UnitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitId,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitsTableOrderingComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<int> get xpReward =>
      $composableBuilder(column: $table.xpReward, builder: (column) => column);

  $$UnitsTableAnnotationComposer get unitId {
    final $$UnitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitId,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitsTableAnnotationComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> kanaCharactersRefs<T extends Object>(
    Expression<T> Function($$KanaCharactersTableAnnotationComposer a) f,
  ) {
    final $$KanaCharactersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kanaCharacters,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanaCharactersTableAnnotationComposer(
            $db: $db,
            $table: $db.kanaCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vocabularyRefs<T extends Object>(
    Expression<T> Function($$VocabularyTableAnnotationComposer a) f,
  ) {
    final $$VocabularyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vocabulary,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VocabularyTableAnnotationComposer(
            $db: $db,
            $table: $db.vocabulary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> soundPointsRefs<T extends Object>(
    Expression<T> Function($$SoundPointsTableAnnotationComposer a) f,
  ) {
    final $$SoundPointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundPoints,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundPointsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> soundWordsRefs<T extends Object>(
    Expression<T> Function($$SoundWordsTableAnnotationComposer a) f,
  ) {
    final $$SoundWordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.soundWords,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundWordsTableAnnotationComposer(
            $db: $db,
            $table: $db.soundWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> grammarPointsRefs<T extends Object>(
    Expression<T> Function($$GrammarPointsTableAnnotationComposer a) f,
  ) {
    final $$GrammarPointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarPoints,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarPointsTableAnnotationComposer(
            $db: $db,
            $table: $db.grammarPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> grammarSentencesRefs<T extends Object>(
    Expression<T> Function($$GrammarSentencesTableAnnotationComposer a) f,
  ) {
    final $$GrammarSentencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableAnnotationComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> grammarChangesRefs<T extends Object>(
    Expression<T> Function($$GrammarChangesTableAnnotationComposer a) f,
  ) {
    final $$GrammarChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarChanges,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.grammarChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> kanjiCharactersRefs<T extends Object>(
    Expression<T> Function($$KanjiCharactersTableAnnotationComposer a) f,
  ) {
    final $$KanjiCharactersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kanjiCharacters,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiCharactersTableAnnotationComposer(
            $db: $db,
            $table: $db.kanjiCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dialoguesRefs<T extends Object>(
    Expression<T> Function($$DialoguesTableAnnotationComposer a) f,
  ) {
    final $$DialoguesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dialogues,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DialoguesTableAnnotationComposer(
            $db: $db,
            $table: $db.dialogues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dialogueLinesRefs<T extends Object>(
    Expression<T> Function($$DialogueLinesTableAnnotationComposer a) f,
  ) {
    final $$DialogueLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dialogueLines,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DialogueLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.dialogueLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonsTable,
          LessonRow,
          $$LessonsTableFilterComposer,
          $$LessonsTableOrderingComposer,
          $$LessonsTableAnnotationComposer,
          $$LessonsTableCreateCompanionBuilder,
          $$LessonsTableUpdateCompanionBuilder,
          (LessonRow, $$LessonsTableReferences),
          LessonRow,
          PrefetchHooks Function({
            bool unitId,
            bool kanaCharactersRefs,
            bool vocabularyRefs,
            bool soundPointsRefs,
            bool soundWordsRefs,
            bool grammarPointsRefs,
            bool grammarSentencesRefs,
            bool grammarChangesRefs,
            bool kanjiCharactersRefs,
            bool dialoguesRefs,
            bool dialogueLinesRefs,
          })
        > {
  $$LessonsTableTableManager(_$AppDatabase db, $LessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<int> xpReward = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonsCompanion(
                id: id,
                unitId: unitId,
                position: position,
                title: title,
                subtitle: subtitle,
                xpReward: xpReward,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String unitId,
                required int position,
                required String title,
                required String subtitle,
                required int xpReward,
                Value<int> rowid = const Value.absent(),
              }) => LessonsCompanion.insert(
                id: id,
                unitId: unitId,
                position: position,
                title: title,
                subtitle: subtitle,
                xpReward: xpReward,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonsTable, LessonRow>(table),
                  $$LessonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                unitId = false,
                kanaCharactersRefs = false,
                vocabularyRefs = false,
                soundPointsRefs = false,
                soundWordsRefs = false,
                grammarPointsRefs = false,
                grammarSentencesRefs = false,
                grammarChangesRefs = false,
                kanjiCharactersRefs = false,
                dialoguesRefs = false,
                dialogueLinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (kanaCharactersRefs) db.kanaCharacters,
                    if (vocabularyRefs) db.vocabulary,
                    if (soundPointsRefs) db.soundPoints,
                    if (soundWordsRefs) db.soundWords,
                    if (grammarPointsRefs) db.grammarPoints,
                    if (grammarSentencesRefs) db.grammarSentences,
                    if (grammarChangesRefs) db.grammarChanges,
                    if (kanjiCharactersRefs) db.kanjiCharacters,
                    if (dialoguesRefs) db.dialogues,
                    if (dialogueLinesRefs) db.dialogueLines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (unitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.unitId,
                            referencedTable: $$LessonsTableReferences
                                ._unitIdTable(db),
                            referencedColumn: $$LessonsTableReferences
                                ._unitIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (kanaCharactersRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          KanaRow,
                          $KanaCharactersTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._kanaCharactersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).kanaCharactersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (vocabularyRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          WordRow,
                          $VocabularyTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._vocabularyRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).vocabularyRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (soundPointsRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          SoundPointRow,
                          $SoundPointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._soundPointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).soundPointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (soundWordsRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          SoundWordRow,
                          $SoundWordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._soundWordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).soundWordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (grammarPointsRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          GrammarPointRow,
                          $GrammarPointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._grammarPointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).grammarPointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (grammarSentencesRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          GrammarSentenceRow,
                          $GrammarSentencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._grammarSentencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).grammarSentencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (grammarChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          GrammarChangeRow,
                          $GrammarChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._grammarChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).grammarChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (kanjiCharactersRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          KanjiRow,
                          $KanjiCharactersTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._kanjiCharactersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).kanjiCharactersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (dialoguesRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          DialogueRow,
                          $DialoguesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._dialoguesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).dialoguesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (dialogueLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          LessonRow,
                          $LessonsTable,
                          DialogueLineRow,
                          $DialogueLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._dialogueLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).dialogueLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonsTable,
      LessonRow,
      $$LessonsTableFilterComposer,
      $$LessonsTableOrderingComposer,
      $$LessonsTableAnnotationComposer,
      $$LessonsTableCreateCompanionBuilder,
      $$LessonsTableUpdateCompanionBuilder,
      (LessonRow, $$LessonsTableReferences),
      LessonRow,
      PrefetchHooks Function({
        bool unitId,
        bool kanaCharactersRefs,
        bool vocabularyRefs,
        bool soundPointsRefs,
        bool soundWordsRefs,
        bool grammarPointsRefs,
        bool grammarSentencesRefs,
        bool grammarChangesRefs,
        bool kanjiCharactersRefs,
        bool dialoguesRefs,
        bool dialogueLinesRefs,
      })
    >;
typedef $$KanaCharactersTableCreateCompanionBuilder =
    KanaCharactersCompanion Function({
      required String character,
      required String script,
      required String romaji,
      required String lessonId,
      required int position,
      Value<int> rowid,
    });
typedef $$KanaCharactersTableUpdateCompanionBuilder =
    KanaCharactersCompanion Function({
      Value<String> character,
      Value<String> script,
      Value<String> romaji,
      Value<String> lessonId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$KanaCharactersTableReferences
    extends BaseReferences<_$AppDatabase, $KanaCharactersTable, KanaRow> {
  $$KanaCharactersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('kana_characters__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KanaCharactersTableFilterComposer
    extends Composer<_$AppDatabase, $KanaCharactersTable> {
  $$KanaCharactersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get script => $composableBuilder(
    column: $table.script,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanaCharactersTableOrderingComposer
    extends Composer<_$AppDatabase, $KanaCharactersTable> {
  $$KanaCharactersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get script => $composableBuilder(
    column: $table.script,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanaCharactersTableAnnotationComposer
    extends Composer<_$AppDatabase, $KanaCharactersTable> {
  $$KanaCharactersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get character =>
      $composableBuilder(column: $table.character, builder: (column) => column);

  GeneratedColumn<String> get script =>
      $composableBuilder(column: $table.script, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanaCharactersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KanaCharactersTable,
          KanaRow,
          $$KanaCharactersTableFilterComposer,
          $$KanaCharactersTableOrderingComposer,
          $$KanaCharactersTableAnnotationComposer,
          $$KanaCharactersTableCreateCompanionBuilder,
          $$KanaCharactersTableUpdateCompanionBuilder,
          (KanaRow, $$KanaCharactersTableReferences),
          KanaRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$KanaCharactersTableTableManager(
    _$AppDatabase db,
    $KanaCharactersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KanaCharactersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KanaCharactersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KanaCharactersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> character = const Value.absent(),
                Value<String> script = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KanaCharactersCompanion(
                character: character,
                script: script,
                romaji: romaji,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String character,
                required String script,
                required String romaji,
                required String lessonId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => KanaCharactersCompanion.insert(
                character: character,
                script: script,
                romaji: romaji,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KanaCharactersTable, KanaRow>(table),
                  $$KanaCharactersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$KanaCharactersTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$KanaCharactersTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$KanaCharactersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KanaCharactersTable,
      KanaRow,
      $$KanaCharactersTableFilterComposer,
      $$KanaCharactersTableOrderingComposer,
      $$KanaCharactersTableAnnotationComposer,
      $$KanaCharactersTableCreateCompanionBuilder,
      $$KanaCharactersTableUpdateCompanionBuilder,
      (KanaRow, $$KanaCharactersTableReferences),
      KanaRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$VocabularyTableCreateCompanionBuilder = VocabularyCompanion Function({
  required String id,
  required String japanese,
  required String reading,
  required String romaji,
  required String english,
  Value<String?> exampleJapanese,
  Value<String?> exampleReading,
  Value<String?> exampleRomaji,
  Value<String?> exampleEnglish,
  required String lessonId,
  required int position,
  Value<int> rowid,
});
typedef $$VocabularyTableUpdateCompanionBuilder = VocabularyCompanion Function({
  Value<String> id,
  Value<String> japanese,
  Value<String> reading,
  Value<String> romaji,
  Value<String> english,
  Value<String?> exampleJapanese,
  Value<String?> exampleReading,
  Value<String?> exampleRomaji,
  Value<String?> exampleEnglish,
  Value<String> lessonId,
  Value<int> position,
  Value<int> rowid,
});

final class $$VocabularyTableReferences
    extends BaseReferences<_$AppDatabase, $VocabularyTable, WordRow> {
  $$VocabularyTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('vocabulary__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VocabularyTableFilterComposer
    extends Composer<_$AppDatabase, $VocabularyTable> {
  $$VocabularyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleJapanese => $composableBuilder(
    column: $table.exampleJapanese,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleReading => $composableBuilder(
    column: $table.exampleReading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleRomaji => $composableBuilder(
    column: $table.exampleRomaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEnglish => $composableBuilder(
    column: $table.exampleEnglish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VocabularyTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabularyTable> {
  $$VocabularyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleJapanese => $composableBuilder(
    column: $table.exampleJapanese,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleReading => $composableBuilder(
    column: $table.exampleReading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleRomaji => $composableBuilder(
    column: $table.exampleRomaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEnglish => $composableBuilder(
    column: $table.exampleEnglish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VocabularyTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabularyTable> {
  $$VocabularyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get japanese =>
      $composableBuilder(column: $table.japanese, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<String> get exampleJapanese => $composableBuilder(
    column: $table.exampleJapanese,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleReading => $composableBuilder(
    column: $table.exampleReading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleRomaji => $composableBuilder(
    column: $table.exampleRomaji,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleEnglish => $composableBuilder(
    column: $table.exampleEnglish,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VocabularyTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VocabularyTable,
          WordRow,
          $$VocabularyTableFilterComposer,
          $$VocabularyTableOrderingComposer,
          $$VocabularyTableAnnotationComposer,
          $$VocabularyTableCreateCompanionBuilder,
          $$VocabularyTableUpdateCompanionBuilder,
          (WordRow, $$VocabularyTableReferences),
          WordRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$VocabularyTableTableManager(_$AppDatabase db, $VocabularyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabularyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabularyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabularyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> japanese = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<String?> exampleJapanese = const Value.absent(),
                Value<String?> exampleReading = const Value.absent(),
                Value<String?> exampleRomaji = const Value.absent(),
                Value<String?> exampleEnglish = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VocabularyCompanion(
                id: id,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                exampleJapanese: exampleJapanese,
                exampleReading: exampleReading,
                exampleRomaji: exampleRomaji,
                exampleEnglish: exampleEnglish,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String japanese,
                required String reading,
                required String romaji,
                required String english,
                Value<String?> exampleJapanese = const Value.absent(),
                Value<String?> exampleReading = const Value.absent(),
                Value<String?> exampleRomaji = const Value.absent(),
                Value<String?> exampleEnglish = const Value.absent(),
                required String lessonId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => VocabularyCompanion.insert(
                id: id,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                exampleJapanese: exampleJapanese,
                exampleReading: exampleReading,
                exampleRomaji: exampleRomaji,
                exampleEnglish: exampleEnglish,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VocabularyTable, WordRow>(table),
                  $$VocabularyTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$VocabularyTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$VocabularyTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VocabularyTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VocabularyTable,
      WordRow,
      $$VocabularyTableFilterComposer,
      $$VocabularyTableOrderingComposer,
      $$VocabularyTableAnnotationComposer,
      $$VocabularyTableCreateCompanionBuilder,
      $$VocabularyTableUpdateCompanionBuilder,
      (WordRow, $$VocabularyTableReferences),
      WordRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$SoundPointsTableCreateCompanionBuilder =
    SoundPointsCompanion Function({
      required String lessonId,
      required String symbol,
      required String pattern,
      required String meaning,
      required String explanation,
      Value<int> rowid,
    });
typedef $$SoundPointsTableUpdateCompanionBuilder =
    SoundPointsCompanion Function({
      Value<String> lessonId,
      Value<String> symbol,
      Value<String> pattern,
      Value<String> meaning,
      Value<String> explanation,
      Value<int> rowid,
    });

final class $$SoundPointsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundPointsTable, SoundPointRow> {
  $$SoundPointsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('sound_points__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SoundPointsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundPointsTable> {
  $$SoundPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundPointsTable> {
  $$SoundPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundPointsTable> {
  $$SoundPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundPointsTable,
          SoundPointRow,
          $$SoundPointsTableFilterComposer,
          $$SoundPointsTableOrderingComposer,
          $$SoundPointsTableAnnotationComposer,
          $$SoundPointsTableCreateCompanionBuilder,
          $$SoundPointsTableUpdateCompanionBuilder,
          (SoundPointRow, $$SoundPointsTableReferences),
          SoundPointRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$SoundPointsTableTableManager(_$AppDatabase db, $SoundPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoundPointsCompanion(
                lessonId: lessonId,
                symbol: symbol,
                pattern: pattern,
                meaning: meaning,
                explanation: explanation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required String symbol,
                required String pattern,
                required String meaning,
                required String explanation,
                Value<int> rowid = const Value.absent(),
              }) => SoundPointsCompanion.insert(
                lessonId: lessonId,
                symbol: symbol,
                pattern: pattern,
                meaning: meaning,
                explanation: explanation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SoundPointsTable, SoundPointRow>(table),
                  $$SoundPointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$SoundPointsTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$SoundPointsTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SoundPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundPointsTable,
      SoundPointRow,
      $$SoundPointsTableFilterComposer,
      $$SoundPointsTableOrderingComposer,
      $$SoundPointsTableAnnotationComposer,
      $$SoundPointsTableCreateCompanionBuilder,
      $$SoundPointsTableUpdateCompanionBuilder,
      (SoundPointRow, $$SoundPointsTableReferences),
      SoundPointRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$SoundWordsTableCreateCompanionBuilder = SoundWordsCompanion Function({
  required String id,
  required String japanese,
  required String romaji,
  required String english,
  required String wrong,
  required String lessonId,
  required int position,
  Value<int> rowid,
});
typedef $$SoundWordsTableUpdateCompanionBuilder = SoundWordsCompanion Function({
  Value<String> id,
  Value<String> japanese,
  Value<String> romaji,
  Value<String> english,
  Value<String> wrong,
  Value<String> lessonId,
  Value<int> position,
  Value<int> rowid,
});

final class $$SoundWordsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundWordsTable, SoundWordRow> {
  $$SoundWordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('sound_words__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SoundWordsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundWordsTable> {
  $$SoundWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundWordsTable> {
  $$SoundWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundWordsTable> {
  $$SoundWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get japanese =>
      $composableBuilder(column: $table.japanese, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<String> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SoundWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundWordsTable,
          SoundWordRow,
          $$SoundWordsTableFilterComposer,
          $$SoundWordsTableOrderingComposer,
          $$SoundWordsTableAnnotationComposer,
          $$SoundWordsTableCreateCompanionBuilder,
          $$SoundWordsTableUpdateCompanionBuilder,
          (SoundWordRow, $$SoundWordsTableReferences),
          SoundWordRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$SoundWordsTableTableManager(_$AppDatabase db, $SoundWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> japanese = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<String> wrong = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoundWordsCompanion(
                id: id,
                japanese: japanese,
                romaji: romaji,
                english: english,
                wrong: wrong,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String japanese,
                required String romaji,
                required String english,
                required String wrong,
                required String lessonId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => SoundWordsCompanion.insert(
                id: id,
                japanese: japanese,
                romaji: romaji,
                english: english,
                wrong: wrong,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SoundWordsTable, SoundWordRow>(table),
                  $$SoundWordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$SoundWordsTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$SoundWordsTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SoundWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundWordsTable,
      SoundWordRow,
      $$SoundWordsTableFilterComposer,
      $$SoundWordsTableOrderingComposer,
      $$SoundWordsTableAnnotationComposer,
      $$SoundWordsTableCreateCompanionBuilder,
      $$SoundWordsTableUpdateCompanionBuilder,
      (SoundWordRow, $$SoundWordsTableReferences),
      SoundWordRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$GrammarPointsTableCreateCompanionBuilder =
    GrammarPointsCompanion Function({
      required String lessonId,
      required String symbol,
      required String pattern,
      required String meaning,
      required String explanation,
      Value<int> rowid,
    });
typedef $$GrammarPointsTableUpdateCompanionBuilder =
    GrammarPointsCompanion Function({
      Value<String> lessonId,
      Value<String> symbol,
      Value<String> pattern,
      Value<String> meaning,
      Value<String> explanation,
      Value<int> rowid,
    });

final class $$GrammarPointsTableReferences
    extends
        BaseReferences<_$AppDatabase, $GrammarPointsTable, GrammarPointRow> {
  $$GrammarPointsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('grammar_points__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrammarPointsTableFilterComposer
    extends Composer<_$AppDatabase, $GrammarPointsTable> {
  $$GrammarPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $GrammarPointsTable> {
  $$GrammarPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrammarPointsTable> {
  $$GrammarPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrammarPointsTable,
          GrammarPointRow,
          $$GrammarPointsTableFilterComposer,
          $$GrammarPointsTableOrderingComposer,
          $$GrammarPointsTableAnnotationComposer,
          $$GrammarPointsTableCreateCompanionBuilder,
          $$GrammarPointsTableUpdateCompanionBuilder,
          (GrammarPointRow, $$GrammarPointsTableReferences),
          GrammarPointRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$GrammarPointsTableTableManager(_$AppDatabase db, $GrammarPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarPointsCompanion(
                lessonId: lessonId,
                symbol: symbol,
                pattern: pattern,
                meaning: meaning,
                explanation: explanation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required String symbol,
                required String pattern,
                required String meaning,
                required String explanation,
                Value<int> rowid = const Value.absent(),
              }) => GrammarPointsCompanion.insert(
                lessonId: lessonId,
                symbol: symbol,
                pattern: pattern,
                meaning: meaning,
                explanation: explanation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrammarPointsTable, GrammarPointRow>(table),
                  $$GrammarPointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$GrammarPointsTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$GrammarPointsTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GrammarPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrammarPointsTable,
      GrammarPointRow,
      $$GrammarPointsTableFilterComposer,
      $$GrammarPointsTableOrderingComposer,
      $$GrammarPointsTableAnnotationComposer,
      $$GrammarPointsTableCreateCompanionBuilder,
      $$GrammarPointsTableUpdateCompanionBuilder,
      (GrammarPointRow, $$GrammarPointsTableReferences),
      GrammarPointRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$GrammarSentencesTableCreateCompanionBuilder =
    GrammarSentencesCompanion Function({
      required String id,
      required String japanese,
      required String reading,
      required String romaji,
      required String english,
      required int gap,
      required String wrong,
      required String lessonId,
      required int position,
      Value<int> rowid,
    });
typedef $$GrammarSentencesTableUpdateCompanionBuilder =
    GrammarSentencesCompanion Function({
      Value<String> id,
      Value<String> japanese,
      Value<String> reading,
      Value<String> romaji,
      Value<String> english,
      Value<int> gap,
      Value<String> wrong,
      Value<String> lessonId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$GrammarSentencesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $GrammarSentencesTable,
          GrammarSentenceRow
        > {
  $$GrammarSentencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('grammar_sentences__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrammarSentencesTableFilterComposer
    extends Composer<_$AppDatabase, $GrammarSentencesTable> {
  $$GrammarSentencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gap => $composableBuilder(
    column: $table.gap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarSentencesTableOrderingComposer
    extends Composer<_$AppDatabase, $GrammarSentencesTable> {
  $$GrammarSentencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gap => $composableBuilder(
    column: $table.gap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarSentencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrammarSentencesTable> {
  $$GrammarSentencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get japanese =>
      $composableBuilder(column: $table.japanese, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<int> get gap =>
      $composableBuilder(column: $table.gap, builder: (column) => column);

  GeneratedColumn<String> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarSentencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrammarSentencesTable,
          GrammarSentenceRow,
          $$GrammarSentencesTableFilterComposer,
          $$GrammarSentencesTableOrderingComposer,
          $$GrammarSentencesTableAnnotationComposer,
          $$GrammarSentencesTableCreateCompanionBuilder,
          $$GrammarSentencesTableUpdateCompanionBuilder,
          (GrammarSentenceRow, $$GrammarSentencesTableReferences),
          GrammarSentenceRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$GrammarSentencesTableTableManager(
    _$AppDatabase db,
    $GrammarSentencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarSentencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarSentencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarSentencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> japanese = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<int> gap = const Value.absent(),
                Value<String> wrong = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarSentencesCompanion(
                id: id,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                gap: gap,
                wrong: wrong,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String japanese,
                required String reading,
                required String romaji,
                required String english,
                required int gap,
                required String wrong,
                required String lessonId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => GrammarSentencesCompanion.insert(
                id: id,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                gap: gap,
                wrong: wrong,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrammarSentencesTable, GrammarSentenceRow>(
                    table,
                  ),
                  $$GrammarSentencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$GrammarSentencesTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$GrammarSentencesTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GrammarSentencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrammarSentencesTable,
      GrammarSentenceRow,
      $$GrammarSentencesTableFilterComposer,
      $$GrammarSentencesTableOrderingComposer,
      $$GrammarSentencesTableAnnotationComposer,
      $$GrammarSentencesTableCreateCompanionBuilder,
      $$GrammarSentencesTableUpdateCompanionBuilder,
      (GrammarSentenceRow, $$GrammarSentencesTableReferences),
      GrammarSentenceRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$GrammarChangesTableCreateCompanionBuilder =
    GrammarChangesCompanion Function({
      required String lessonId,
      required int position,
      required String fromForm,
      required String toForm,
      required String romaji,
      required String english,
      required String also,
      Value<int> rowid,
    });
typedef $$GrammarChangesTableUpdateCompanionBuilder =
    GrammarChangesCompanion Function({
      Value<String> lessonId,
      Value<int> position,
      Value<String> fromForm,
      Value<String> toForm,
      Value<String> romaji,
      Value<String> english,
      Value<String> also,
      Value<int> rowid,
    });

final class $$GrammarChangesTableReferences
    extends
        BaseReferences<_$AppDatabase, $GrammarChangesTable, GrammarChangeRow> {
  $$GrammarChangesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('grammar_changes__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrammarChangesTableFilterComposer
    extends Composer<_$AppDatabase, $GrammarChangesTable> {
  $$GrammarChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromForm => $composableBuilder(
    column: $table.fromForm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toForm => $composableBuilder(
    column: $table.toForm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get also => $composableBuilder(
    column: $table.also,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $GrammarChangesTable> {
  $$GrammarChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromForm => $composableBuilder(
    column: $table.fromForm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toForm => $composableBuilder(
    column: $table.toForm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get also => $composableBuilder(
    column: $table.also,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrammarChangesTable> {
  $$GrammarChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get fromForm =>
      $composableBuilder(column: $table.fromForm, builder: (column) => column);

  GeneratedColumn<String> get toForm =>
      $composableBuilder(column: $table.toForm, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<String> get also =>
      $composableBuilder(column: $table.also, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrammarChangesTable,
          GrammarChangeRow,
          $$GrammarChangesTableFilterComposer,
          $$GrammarChangesTableOrderingComposer,
          $$GrammarChangesTableAnnotationComposer,
          $$GrammarChangesTableCreateCompanionBuilder,
          $$GrammarChangesTableUpdateCompanionBuilder,
          (GrammarChangeRow, $$GrammarChangesTableReferences),
          GrammarChangeRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$GrammarChangesTableTableManager(
    _$AppDatabase db,
    $GrammarChangesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> fromForm = const Value.absent(),
                Value<String> toForm = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<String> also = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarChangesCompanion(
                lessonId: lessonId,
                position: position,
                fromForm: fromForm,
                toForm: toForm,
                romaji: romaji,
                english: english,
                also: also,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required int position,
                required String fromForm,
                required String toForm,
                required String romaji,
                required String english,
                required String also,
                Value<int> rowid = const Value.absent(),
              }) => GrammarChangesCompanion.insert(
                lessonId: lessonId,
                position: position,
                fromForm: fromForm,
                toForm: toForm,
                romaji: romaji,
                english: english,
                also: also,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrammarChangesTable, GrammarChangeRow>(table),
                  $$GrammarChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$GrammarChangesTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$GrammarChangesTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GrammarChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrammarChangesTable,
      GrammarChangeRow,
      $$GrammarChangesTableFilterComposer,
      $$GrammarChangesTableOrderingComposer,
      $$GrammarChangesTableAnnotationComposer,
      $$GrammarChangesTableCreateCompanionBuilder,
      $$GrammarChangesTableUpdateCompanionBuilder,
      (GrammarChangeRow, $$GrammarChangesTableReferences),
      GrammarChangeRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$KanjiCharactersTableCreateCompanionBuilder =
    KanjiCharactersCompanion Function({
      required String character,
      required String meaning,
      required String onReadings,
      required String kunReadings,
      required String level,
      required String lessonId,
      required int position,
      Value<int> rowid,
    });
typedef $$KanjiCharactersTableUpdateCompanionBuilder =
    KanjiCharactersCompanion Function({
      Value<String> character,
      Value<String> meaning,
      Value<String> onReadings,
      Value<String> kunReadings,
      Value<String> level,
      Value<String> lessonId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$KanjiCharactersTableReferences
    extends BaseReferences<_$AppDatabase, $KanjiCharactersTable, KanjiRow> {
  $$KanjiCharactersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('kanji_characters__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$KanjiWordsTable, List<KanjiWordRow>>
  _kanjiWordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kanjiWords,
    aliasName: 'kanji_characters__character__kanji_words__character',
  );

  $$KanjiWordsTableProcessedTableManager get kanjiWordsRefs {
    final manager = $$KanjiWordsTableTableManager($_db, $_db.kanjiWords).filter(
      (f) =>
          f.character.character.sqlEquals($_itemColumn<String>('character')!),
    );

    final cache = $_typedResult.readTableOrNull(_kanjiWordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KanjiCharactersTableFilterComposer
    extends Composer<_$AppDatabase, $KanjiCharactersTable> {
  $$KanjiCharactersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onReadings => $composableBuilder(
    column: $table.onReadings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kunReadings => $composableBuilder(
    column: $table.kunReadings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> kanjiWordsRefs(
    Expression<bool> Function($$KanjiWordsTableFilterComposer f) f,
  ) {
    final $$KanjiWordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.character,
      referencedTable: $db.kanjiWords,
      getReferencedColumn: (t) => t.character,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiWordsTableFilterComposer(
            $db: $db,
            $table: $db.kanjiWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KanjiCharactersTableOrderingComposer
    extends Composer<_$AppDatabase, $KanjiCharactersTable> {
  $$KanjiCharactersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onReadings => $composableBuilder(
    column: $table.onReadings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kunReadings => $composableBuilder(
    column: $table.kunReadings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanjiCharactersTableAnnotationComposer
    extends Composer<_$AppDatabase, $KanjiCharactersTable> {
  $$KanjiCharactersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get character =>
      $composableBuilder(column: $table.character, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get onReadings => $composableBuilder(
    column: $table.onReadings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kunReadings => $composableBuilder(
    column: $table.kunReadings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> kanjiWordsRefs<T extends Object>(
    Expression<T> Function($$KanjiWordsTableAnnotationComposer a) f,
  ) {
    final $$KanjiWordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.character,
      referencedTable: $db.kanjiWords,
      getReferencedColumn: (t) => t.character,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiWordsTableAnnotationComposer(
            $db: $db,
            $table: $db.kanjiWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KanjiCharactersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KanjiCharactersTable,
          KanjiRow,
          $$KanjiCharactersTableFilterComposer,
          $$KanjiCharactersTableOrderingComposer,
          $$KanjiCharactersTableAnnotationComposer,
          $$KanjiCharactersTableCreateCompanionBuilder,
          $$KanjiCharactersTableUpdateCompanionBuilder,
          (KanjiRow, $$KanjiCharactersTableReferences),
          KanjiRow,
          PrefetchHooks Function({bool lessonId, bool kanjiWordsRefs})
        > {
  $$KanjiCharactersTableTableManager(
    _$AppDatabase db,
    $KanjiCharactersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KanjiCharactersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KanjiCharactersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KanjiCharactersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> character = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String> onReadings = const Value.absent(),
                Value<String> kunReadings = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KanjiCharactersCompanion(
                character: character,
                meaning: meaning,
                onReadings: onReadings,
                kunReadings: kunReadings,
                level: level,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String character,
                required String meaning,
                required String onReadings,
                required String kunReadings,
                required String level,
                required String lessonId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => KanjiCharactersCompanion.insert(
                character: character,
                meaning: meaning,
                onReadings: onReadings,
                kunReadings: kunReadings,
                level: level,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KanjiCharactersTable, KanjiRow>(table),
                  $$KanjiCharactersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false, kanjiWordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (kanjiWordsRefs) db.kanjiWords],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$KanjiCharactersTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$KanjiCharactersTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (kanjiWordsRefs)
                    await $_getPrefetchedDataByColumns<
                      KanjiRow,
                      $KanjiCharactersTable,
                      KanjiWordRow,
                      $KanjiWordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$KanjiCharactersTableReferences
                          ._kanjiWordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$KanjiCharactersTableReferences(
                            db,
                            table,
                            p0,
                          ).kanjiWordsRefs,
                      currentColumn: 'character',
                      referencedColumn: 'character',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KanjiCharactersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KanjiCharactersTable,
      KanjiRow,
      $$KanjiCharactersTableFilterComposer,
      $$KanjiCharactersTableOrderingComposer,
      $$KanjiCharactersTableAnnotationComposer,
      $$KanjiCharactersTableCreateCompanionBuilder,
      $$KanjiCharactersTableUpdateCompanionBuilder,
      (KanjiRow, $$KanjiCharactersTableReferences),
      KanjiRow,
      PrefetchHooks Function({bool lessonId, bool kanjiWordsRefs})
    >;
typedef $$KanjiWordsTableCreateCompanionBuilder = KanjiWordsCompanion Function({
  required String character,
  required int position,
  required String japanese,
  required String reading,
  required String romaji,
  required String english,
  Value<int> rowid,
});
typedef $$KanjiWordsTableUpdateCompanionBuilder = KanjiWordsCompanion Function({
  Value<String> character,
  Value<int> position,
  Value<String> japanese,
  Value<String> reading,
  Value<String> romaji,
  Value<String> english,
  Value<int> rowid,
});

final class $$KanjiWordsTableReferences
    extends BaseReferences<_$AppDatabase, $KanjiWordsTable, KanjiWordRow> {
  $$KanjiWordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KanjiCharactersTable _characterTable(_$AppDatabase db) => db
      .kanjiCharacters
      .createAlias('kanji_words__character__kanji_characters__character');

  $$KanjiCharactersTableProcessedTableManager get character {
    final $_column = $_itemColumn<String>('character')!;

    final manager = $$KanjiCharactersTableTableManager(
      $_db,
      $_db.kanjiCharacters,
    ).filter((f) => f.character.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_characterTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KanjiWordsTableFilterComposer
    extends Composer<_$AppDatabase, $KanjiWordsTable> {
  $$KanjiWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  $$KanjiCharactersTableFilterComposer get character {
    final $$KanjiCharactersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.character,
      referencedTable: $db.kanjiCharacters,
      getReferencedColumn: (t) => t.character,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiCharactersTableFilterComposer(
            $db: $db,
            $table: $db.kanjiCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanjiWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $KanjiWordsTable> {
  $$KanjiWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  $$KanjiCharactersTableOrderingComposer get character {
    final $$KanjiCharactersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.character,
      referencedTable: $db.kanjiCharacters,
      getReferencedColumn: (t) => t.character,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiCharactersTableOrderingComposer(
            $db: $db,
            $table: $db.kanjiCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanjiWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KanjiWordsTable> {
  $$KanjiWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get japanese =>
      $composableBuilder(column: $table.japanese, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  $$KanjiCharactersTableAnnotationComposer get character {
    final $$KanjiCharactersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.character,
      referencedTable: $db.kanjiCharacters,
      getReferencedColumn: (t) => t.character,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KanjiCharactersTableAnnotationComposer(
            $db: $db,
            $table: $db.kanjiCharacters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KanjiWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KanjiWordsTable,
          KanjiWordRow,
          $$KanjiWordsTableFilterComposer,
          $$KanjiWordsTableOrderingComposer,
          $$KanjiWordsTableAnnotationComposer,
          $$KanjiWordsTableCreateCompanionBuilder,
          $$KanjiWordsTableUpdateCompanionBuilder,
          (KanjiWordRow, $$KanjiWordsTableReferences),
          KanjiWordRow,
          PrefetchHooks Function({bool character})
        > {
  $$KanjiWordsTableTableManager(_$AppDatabase db, $KanjiWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KanjiWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KanjiWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KanjiWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> character = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> japanese = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KanjiWordsCompanion(
                character: character,
                position: position,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String character,
                required int position,
                required String japanese,
                required String reading,
                required String romaji,
                required String english,
                Value<int> rowid = const Value.absent(),
              }) => KanjiWordsCompanion.insert(
                character: character,
                position: position,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KanjiWordsTable, KanjiWordRow>(table),
                  $$KanjiWordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({character = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (character) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.character,
                        referencedTable: $$KanjiWordsTableReferences
                            ._characterTable(db),
                        referencedColumn: $$KanjiWordsTableReferences
                            ._characterTable(db)
                            .character,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$KanjiWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KanjiWordsTable,
      KanjiWordRow,
      $$KanjiWordsTableFilterComposer,
      $$KanjiWordsTableOrderingComposer,
      $$KanjiWordsTableAnnotationComposer,
      $$KanjiWordsTableCreateCompanionBuilder,
      $$KanjiWordsTableUpdateCompanionBuilder,
      (KanjiWordRow, $$KanjiWordsTableReferences),
      KanjiWordRow,
      PrefetchHooks Function({bool character})
    >;
typedef $$DialoguesTableCreateCompanionBuilder = DialoguesCompanion Function({
  required String lessonId,
  required String partner,
  required String scene,
  Value<int> rowid,
});
typedef $$DialoguesTableUpdateCompanionBuilder = DialoguesCompanion Function({
  Value<String> lessonId,
  Value<String> partner,
  Value<String> scene,
  Value<int> rowid,
});

final class $$DialoguesTableReferences
    extends BaseReferences<_$AppDatabase, $DialoguesTable, DialogueRow> {
  $$DialoguesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('dialogues__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DialoguesTableFilterComposer
    extends Composer<_$AppDatabase, $DialoguesTable> {
  $$DialoguesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get partner => $composableBuilder(
    column: $table.partner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scene => $composableBuilder(
    column: $table.scene,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DialoguesTableOrderingComposer
    extends Composer<_$AppDatabase, $DialoguesTable> {
  $$DialoguesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get partner => $composableBuilder(
    column: $table.partner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scene => $composableBuilder(
    column: $table.scene,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DialoguesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DialoguesTable> {
  $$DialoguesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get partner =>
      $composableBuilder(column: $table.partner, builder: (column) => column);

  GeneratedColumn<String> get scene =>
      $composableBuilder(column: $table.scene, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DialoguesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DialoguesTable,
          DialogueRow,
          $$DialoguesTableFilterComposer,
          $$DialoguesTableOrderingComposer,
          $$DialoguesTableAnnotationComposer,
          $$DialoguesTableCreateCompanionBuilder,
          $$DialoguesTableUpdateCompanionBuilder,
          (DialogueRow, $$DialoguesTableReferences),
          DialogueRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$DialoguesTableTableManager(_$AppDatabase db, $DialoguesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DialoguesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DialoguesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DialoguesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<String> partner = const Value.absent(),
                Value<String> scene = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DialoguesCompanion(
                lessonId: lessonId,
                partner: partner,
                scene: scene,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required String partner,
                required String scene,
                Value<int> rowid = const Value.absent(),
              }) => DialoguesCompanion.insert(
                lessonId: lessonId,
                partner: partner,
                scene: scene,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DialoguesTable, DialogueRow>(table),
                  $$DialoguesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$DialoguesTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$DialoguesTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DialoguesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DialoguesTable,
      DialogueRow,
      $$DialoguesTableFilterComposer,
      $$DialoguesTableOrderingComposer,
      $$DialoguesTableAnnotationComposer,
      $$DialoguesTableCreateCompanionBuilder,
      $$DialoguesTableUpdateCompanionBuilder,
      (DialogueRow, $$DialoguesTableReferences),
      DialogueRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$DialogueLinesTableCreateCompanionBuilder =
    DialogueLinesCompanion Function({
      required String id,
      required bool isLearner,
      required String japanese,
      required String reading,
      required String romaji,
      required String english,
      required int gap,
      required String wrong,
      required String lessonId,
      required int position,
      Value<int> rowid,
    });
typedef $$DialogueLinesTableUpdateCompanionBuilder =
    DialogueLinesCompanion Function({
      Value<String> id,
      Value<bool> isLearner,
      Value<String> japanese,
      Value<String> reading,
      Value<String> romaji,
      Value<String> english,
      Value<int> gap,
      Value<String> wrong,
      Value<String> lessonId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$DialogueLinesTableReferences
    extends
        BaseReferences<_$AppDatabase, $DialogueLinesTable, DialogueLineRow> {
  $$DialogueLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('dialogue_lines__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<String>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DialogueLinesTableFilterComposer
    extends Composer<_$AppDatabase, $DialogueLinesTable> {
  $$DialogueLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLearner => $composableBuilder(
    column: $table.isLearner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gap => $composableBuilder(
    column: $table.gap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DialogueLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $DialogueLinesTable> {
  $$DialogueLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLearner => $composableBuilder(
    column: $table.isLearner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get japanese => $composableBuilder(
    column: $table.japanese,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romaji => $composableBuilder(
    column: $table.romaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gap => $composableBuilder(
    column: $table.gap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DialogueLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DialogueLinesTable> {
  $$DialogueLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isLearner =>
      $composableBuilder(column: $table.isLearner, builder: (column) => column);

  GeneratedColumn<String> get japanese =>
      $composableBuilder(column: $table.japanese, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get romaji =>
      $composableBuilder(column: $table.romaji, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<int> get gap =>
      $composableBuilder(column: $table.gap, builder: (column) => column);

  GeneratedColumn<String> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DialogueLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DialogueLinesTable,
          DialogueLineRow,
          $$DialogueLinesTableFilterComposer,
          $$DialogueLinesTableOrderingComposer,
          $$DialogueLinesTableAnnotationComposer,
          $$DialogueLinesTableCreateCompanionBuilder,
          $$DialogueLinesTableUpdateCompanionBuilder,
          (DialogueLineRow, $$DialogueLinesTableReferences),
          DialogueLineRow,
          PrefetchHooks Function({bool lessonId})
        > {
  $$DialogueLinesTableTableManager(_$AppDatabase db, $DialogueLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DialogueLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DialogueLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DialogueLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> isLearner = const Value.absent(),
                Value<String> japanese = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> romaji = const Value.absent(),
                Value<String> english = const Value.absent(),
                Value<int> gap = const Value.absent(),
                Value<String> wrong = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DialogueLinesCompanion(
                id: id,
                isLearner: isLearner,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                gap: gap,
                wrong: wrong,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required bool isLearner,
                required String japanese,
                required String reading,
                required String romaji,
                required String english,
                required int gap,
                required String wrong,
                required String lessonId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => DialogueLinesCompanion.insert(
                id: id,
                isLearner: isLearner,
                japanese: japanese,
                reading: reading,
                romaji: romaji,
                english: english,
                gap: gap,
                wrong: wrong,
                lessonId: lessonId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DialogueLinesTable, DialogueLineRow>(table),
                  $$DialogueLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$DialogueLinesTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$DialogueLinesTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DialogueLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DialogueLinesTable,
      DialogueLineRow,
      $$DialogueLinesTableFilterComposer,
      $$DialogueLinesTableOrderingComposer,
      $$DialogueLinesTableAnnotationComposer,
      $$DialogueLinesTableCreateCompanionBuilder,
      $$DialogueLinesTableUpdateCompanionBuilder,
      (DialogueLineRow, $$DialogueLinesTableReferences),
      DialogueLineRow,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String name,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          UserRow,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (UserRow, BaseReferences<_$AppDatabase, $UsersTable, UserRow>),
          UserRow,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, UserRow>(table),
                  BaseReferences<_$AppDatabase, $UsersTable, UserRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      UserRow,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (UserRow, BaseReferences<_$AppDatabase, $UsersTable, UserRow>),
      UserRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$LessonProgressTableCreateCompanionBuilder =
    LessonProgressCompanion Function({
      required String lessonId,
      required String firstCompletedOn,
      required double bestAccuracy,
      required int completions,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LessonProgressTableUpdateCompanionBuilder =
    LessonProgressCompanion Function({
      Value<String> lessonId,
      Value<String> firstCompletedOn,
      Value<double> bestAccuracy,
      Value<int> completions,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LessonProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LessonProgressTable> {
  $$LessonProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstCompletedOn => $composableBuilder(
    column: $table.firstCompletedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bestAccuracy => $composableBuilder(
    column: $table.bestAccuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonProgressTable> {
  $$LessonProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstCompletedOn => $composableBuilder(
    column: $table.firstCompletedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bestAccuracy => $composableBuilder(
    column: $table.bestAccuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonProgressTable> {
  $$LessonProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get firstCompletedOn => $composableBuilder(
    column: $table.firstCompletedOn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bestAccuracy => $composableBuilder(
    column: $table.bestAccuracy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LessonProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonProgressTable,
          LessonProgressRow,
          $$LessonProgressTableFilterComposer,
          $$LessonProgressTableOrderingComposer,
          $$LessonProgressTableAnnotationComposer,
          $$LessonProgressTableCreateCompanionBuilder,
          $$LessonProgressTableUpdateCompanionBuilder,
          (
            LessonProgressRow,
            BaseReferences<
              _$AppDatabase,
              $LessonProgressTable,
              LessonProgressRow
            >,
          ),
          LessonProgressRow,
          PrefetchHooks Function()
        > {
  $$LessonProgressTableTableManager(
    _$AppDatabase db,
    $LessonProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<String> firstCompletedOn = const Value.absent(),
                Value<double> bestAccuracy = const Value.absent(),
                Value<int> completions = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressCompanion(
                lessonId: lessonId,
                firstCompletedOn: firstCompletedOn,
                bestAccuracy: bestAccuracy,
                completions: completions,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required String firstCompletedOn,
                required double bestAccuracy,
                required int completions,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressCompanion.insert(
                lessonId: lessonId,
                firstCompletedOn: firstCompletedOn,
                bestAccuracy: bestAccuracy,
                completions: completions,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonProgressTable, LessonProgressRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LessonProgressTable,
                    LessonProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonProgressTable,
      LessonProgressRow,
      $$LessonProgressTableFilterComposer,
      $$LessonProgressTableOrderingComposer,
      $$LessonProgressTableAnnotationComposer,
      $$LessonProgressTableCreateCompanionBuilder,
      $$LessonProgressTableUpdateCompanionBuilder,
      (
        LessonProgressRow,
        BaseReferences<_$AppDatabase, $LessonProgressTable, LessonProgressRow>,
      ),
      LessonProgressRow,
      PrefetchHooks Function()
    >;
typedef $$XpTransactionsTableCreateCompanionBuilder =
    XpTransactionsCompanion Function({
      required String id,
      required int amount,
      required String source,
      required String earnedOn,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$XpTransactionsTableUpdateCompanionBuilder =
    XpTransactionsCompanion Function({
      Value<String> id,
      Value<int> amount,
      Value<String> source,
      Value<String> earnedOn,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$XpTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $XpTransactionsTable> {
  $$XpTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get earnedOn => $composableBuilder(
    column: $table.earnedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$XpTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $XpTransactionsTable> {
  $$XpTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get earnedOn => $composableBuilder(
    column: $table.earnedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$XpTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $XpTransactionsTable> {
  $$XpTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get earnedOn =>
      $composableBuilder(column: $table.earnedOn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$XpTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $XpTransactionsTable,
          XpRow,
          $$XpTransactionsTableFilterComposer,
          $$XpTransactionsTableOrderingComposer,
          $$XpTransactionsTableAnnotationComposer,
          $$XpTransactionsTableCreateCompanionBuilder,
          $$XpTransactionsTableUpdateCompanionBuilder,
          (XpRow, BaseReferences<_$AppDatabase, $XpTransactionsTable, XpRow>),
          XpRow,
          PrefetchHooks Function()
        > {
  $$XpTransactionsTableTableManager(
    _$AppDatabase db,
    $XpTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XpTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XpTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XpTransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> earnedOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => XpTransactionsCompanion(
                id: id,
                amount: amount,
                source: source,
                earnedOn: earnedOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amount,
                required String source,
                required String earnedOn,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => XpTransactionsCompanion.insert(
                id: id,
                amount: amount,
                source: source,
                earnedOn: earnedOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XpTransactionsTable, XpRow>(table),
                  BaseReferences<_$AppDatabase, $XpTransactionsTable, XpRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$XpTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $XpTransactionsTable,
      XpRow,
      $$XpTransactionsTableFilterComposer,
      $$XpTransactionsTableOrderingComposer,
      $$XpTransactionsTableAnnotationComposer,
      $$XpTransactionsTableCreateCompanionBuilder,
      $$XpTransactionsTableUpdateCompanionBuilder,
      (XpRow, BaseReferences<_$AppDatabase, $XpTransactionsTable, XpRow>),
      XpRow,
      PrefetchHooks Function()
    >;
typedef $$StreakDaysTableCreateCompanionBuilder = StreakDaysCompanion Function({
  required String day,
  Value<bool> excused,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$StreakDaysTableUpdateCompanionBuilder = StreakDaysCompanion Function({
  Value<String> day,
  Value<bool> excused,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$StreakDaysTableFilterComposer
    extends Composer<_$AppDatabase, $StreakDaysTable> {
  $$StreakDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excused => $composableBuilder(
    column: $table.excused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StreakDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $StreakDaysTable> {
  $$StreakDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excused => $composableBuilder(
    column: $table.excused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StreakDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreakDaysTable> {
  $$StreakDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get excused =>
      $composableBuilder(column: $table.excused, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StreakDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreakDaysTable,
          StreakDayRow,
          $$StreakDaysTableFilterComposer,
          $$StreakDaysTableOrderingComposer,
          $$StreakDaysTableAnnotationComposer,
          $$StreakDaysTableCreateCompanionBuilder,
          $$StreakDaysTableUpdateCompanionBuilder,
          (
            StreakDayRow,
            BaseReferences<_$AppDatabase, $StreakDaysTable, StreakDayRow>,
          ),
          StreakDayRow,
          PrefetchHooks Function()
        > {
  $$StreakDaysTableTableManager(_$AppDatabase db, $StreakDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreakDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreakDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreakDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<bool> excused = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StreakDaysCompanion(
                day: day,
                excused: excused,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<bool> excused = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StreakDaysCompanion.insert(
                day: day,
                excused: excused,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StreakDaysTable, StreakDayRow>(table),
                  BaseReferences<_$AppDatabase, $StreakDaysTable, StreakDayRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StreakDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreakDaysTable,
      StreakDayRow,
      $$StreakDaysTableFilterComposer,
      $$StreakDaysTableOrderingComposer,
      $$StreakDaysTableAnnotationComposer,
      $$StreakDaysTableCreateCompanionBuilder,
      $$StreakDaysTableUpdateCompanionBuilder,
      (
        StreakDayRow,
        BaseReferences<_$AppDatabase, $StreakDaysTable, StreakDayRow>,
      ),
      StreakDayRow,
      PrefetchHooks Function()
    >;
typedef $$QuestRewardsTableCreateCompanionBuilder =
    QuestRewardsCompanion Function({
      required String day,
      required String quest,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$QuestRewardsTableUpdateCompanionBuilder =
    QuestRewardsCompanion Function({
      Value<String> day,
      Value<String> quest,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$QuestRewardsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestRewardsTable> {
  $$QuestRewardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quest => $composableBuilder(
    column: $table.quest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestRewardsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestRewardsTable> {
  $$QuestRewardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quest => $composableBuilder(
    column: $table.quest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestRewardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestRewardsTable> {
  $$QuestRewardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get quest =>
      $composableBuilder(column: $table.quest, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QuestRewardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestRewardsTable,
          QuestRewardRow,
          $$QuestRewardsTableFilterComposer,
          $$QuestRewardsTableOrderingComposer,
          $$QuestRewardsTableAnnotationComposer,
          $$QuestRewardsTableCreateCompanionBuilder,
          $$QuestRewardsTableUpdateCompanionBuilder,
          (
            QuestRewardRow,
            BaseReferences<_$AppDatabase, $QuestRewardsTable, QuestRewardRow>,
          ),
          QuestRewardRow,
          PrefetchHooks Function()
        > {
  $$QuestRewardsTableTableManager(_$AppDatabase db, $QuestRewardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestRewardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestRewardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestRewardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> quest = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestRewardsCompanion(
                day: day,
                quest: quest,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String quest,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => QuestRewardsCompanion.insert(
                day: day,
                quest: quest,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestRewardsTable, QuestRewardRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QuestRewardsTable,
                    QuestRewardRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestRewardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestRewardsTable,
      QuestRewardRow,
      $$QuestRewardsTableFilterComposer,
      $$QuestRewardsTableOrderingComposer,
      $$QuestRewardsTableAnnotationComposer,
      $$QuestRewardsTableCreateCompanionBuilder,
      $$QuestRewardsTableUpdateCompanionBuilder,
      (
        QuestRewardRow,
        BaseReferences<_$AppDatabase, $QuestRewardsTable, QuestRewardRow>,
      ),
      QuestRewardRow,
      PrefetchHooks Function()
    >;
typedef $$AchievementUnlocksTableCreateCompanionBuilder =
    AchievementUnlocksCompanion Function({
      required String id,
      required String unlockedOn,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AchievementUnlocksTableUpdateCompanionBuilder =
    AchievementUnlocksCompanion Function({
      Value<String> id,
      Value<String> unlockedOn,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AchievementUnlocksTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTable> {
  $$AchievementUnlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unlockedOn => $composableBuilder(
    column: $table.unlockedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementUnlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTable> {
  $$AchievementUnlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unlockedOn => $composableBuilder(
    column: $table.unlockedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementUnlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTable> {
  $$AchievementUnlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get unlockedOn => $composableBuilder(
    column: $table.unlockedOn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AchievementUnlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementUnlocksTable,
          AchievementUnlockRow,
          $$AchievementUnlocksTableFilterComposer,
          $$AchievementUnlocksTableOrderingComposer,
          $$AchievementUnlocksTableAnnotationComposer,
          $$AchievementUnlocksTableCreateCompanionBuilder,
          $$AchievementUnlocksTableUpdateCompanionBuilder,
          (
            AchievementUnlockRow,
            BaseReferences<
              _$AppDatabase,
              $AchievementUnlocksTable,
              AchievementUnlockRow
            >,
          ),
          AchievementUnlockRow,
          PrefetchHooks Function()
        > {
  $$AchievementUnlocksTableTableManager(
    _$AppDatabase db,
    $AchievementUnlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementUnlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementUnlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementUnlocksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> unlockedOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementUnlocksCompanion(
                id: id,
                unlockedOn: unlockedOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String unlockedOn,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AchievementUnlocksCompanion.insert(
                id: id,
                unlockedOn: unlockedOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementUnlocksTable, AchievementUnlockRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AchievementUnlocksTable,
                    AchievementUnlockRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementUnlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementUnlocksTable,
      AchievementUnlockRow,
      $$AchievementUnlocksTableFilterComposer,
      $$AchievementUnlocksTableOrderingComposer,
      $$AchievementUnlocksTableAnnotationComposer,
      $$AchievementUnlocksTableCreateCompanionBuilder,
      $$AchievementUnlocksTableUpdateCompanionBuilder,
      (
        AchievementUnlockRow,
        BaseReferences<
          _$AppDatabase,
          $AchievementUnlocksTable,
          AchievementUnlockRow
        >,
      ),
      AchievementUnlockRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewSchedulesTableCreateCompanionBuilder =
    ReviewSchedulesCompanion Function({
      required String itemId,
      required int step,
      required String dueOn,
      required int mistakes,
      required bool isMissed,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReviewSchedulesTableUpdateCompanionBuilder =
    ReviewSchedulesCompanion Function({
      Value<String> itemId,
      Value<int> step,
      Value<String> dueOn,
      Value<int> mistakes,
      Value<bool> isMissed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ReviewSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewSchedulesTable> {
  $$ReviewSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mistakes => $composableBuilder(
    column: $table.mistakes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMissed => $composableBuilder(
    column: $table.isMissed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewSchedulesTable> {
  $$ReviewSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mistakes => $composableBuilder(
    column: $table.mistakes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMissed => $composableBuilder(
    column: $table.isMissed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewSchedulesTable> {
  $$ReviewSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<String> get dueOn =>
      $composableBuilder(column: $table.dueOn, builder: (column) => column);

  GeneratedColumn<int> get mistakes =>
      $composableBuilder(column: $table.mistakes, builder: (column) => column);

  GeneratedColumn<bool> get isMissed =>
      $composableBuilder(column: $table.isMissed, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReviewSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewSchedulesTable,
          ReviewRow,
          $$ReviewSchedulesTableFilterComposer,
          $$ReviewSchedulesTableOrderingComposer,
          $$ReviewSchedulesTableAnnotationComposer,
          $$ReviewSchedulesTableCreateCompanionBuilder,
          $$ReviewSchedulesTableUpdateCompanionBuilder,
          (
            ReviewRow,
            BaseReferences<_$AppDatabase, $ReviewSchedulesTable, ReviewRow>,
          ),
          ReviewRow,
          PrefetchHooks Function()
        > {
  $$ReviewSchedulesTableTableManager(
    _$AppDatabase db,
    $ReviewSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<String> dueOn = const Value.absent(),
                Value<int> mistakes = const Value.absent(),
                Value<bool> isMissed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewSchedulesCompanion(
                itemId: itemId,
                step: step,
                dueOn: dueOn,
                mistakes: mistakes,
                isMissed: isMissed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required int step,
                required String dueOn,
                required int mistakes,
                required bool isMissed,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReviewSchedulesCompanion.insert(
                itemId: itemId,
                step: step,
                dueOn: dueOn,
                mistakes: mistakes,
                isMissed: isMissed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewSchedulesTable, ReviewRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReviewSchedulesTable,
                    ReviewRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewSchedulesTable,
      ReviewRow,
      $$ReviewSchedulesTableFilterComposer,
      $$ReviewSchedulesTableOrderingComposer,
      $$ReviewSchedulesTableAnnotationComposer,
      $$ReviewSchedulesTableCreateCompanionBuilder,
      $$ReviewSchedulesTableUpdateCompanionBuilder,
      (
        ReviewRow,
        BaseReferences<_$AppDatabase, $ReviewSchedulesTable, ReviewRow>,
      ),
      ReviewRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CoursesTableTableManager get courses =>
      $$CoursesTableTableManager(_db, _db.courses);
  $$UnitsTableTableManager get units =>
      $$UnitsTableTableManager(_db, _db.units);
  $$LessonsTableTableManager get lessons =>
      $$LessonsTableTableManager(_db, _db.lessons);
  $$KanaCharactersTableTableManager get kanaCharacters =>
      $$KanaCharactersTableTableManager(_db, _db.kanaCharacters);
  $$VocabularyTableTableManager get vocabulary =>
      $$VocabularyTableTableManager(_db, _db.vocabulary);
  $$SoundPointsTableTableManager get soundPoints =>
      $$SoundPointsTableTableManager(_db, _db.soundPoints);
  $$SoundWordsTableTableManager get soundWords =>
      $$SoundWordsTableTableManager(_db, _db.soundWords);
  $$GrammarPointsTableTableManager get grammarPoints =>
      $$GrammarPointsTableTableManager(_db, _db.grammarPoints);
  $$GrammarSentencesTableTableManager get grammarSentences =>
      $$GrammarSentencesTableTableManager(_db, _db.grammarSentences);
  $$GrammarChangesTableTableManager get grammarChanges =>
      $$GrammarChangesTableTableManager(_db, _db.grammarChanges);
  $$KanjiCharactersTableTableManager get kanjiCharacters =>
      $$KanjiCharactersTableTableManager(_db, _db.kanjiCharacters);
  $$KanjiWordsTableTableManager get kanjiWords =>
      $$KanjiWordsTableTableManager(_db, _db.kanjiWords);
  $$DialoguesTableTableManager get dialogues =>
      $$DialoguesTableTableManager(_db, _db.dialogues);
  $$DialogueLinesTableTableManager get dialogueLines =>
      $$DialogueLinesTableTableManager(_db, _db.dialogueLines);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$LessonProgressTableTableManager get lessonProgress =>
      $$LessonProgressTableTableManager(_db, _db.lessonProgress);
  $$XpTransactionsTableTableManager get xpTransactions =>
      $$XpTransactionsTableTableManager(_db, _db.xpTransactions);
  $$StreakDaysTableTableManager get streakDays =>
      $$StreakDaysTableTableManager(_db, _db.streakDays);
  $$QuestRewardsTableTableManager get questRewards =>
      $$QuestRewardsTableTableManager(_db, _db.questRewards);
  $$AchievementUnlocksTableTableManager get achievementUnlocks =>
      $$AchievementUnlocksTableTableManager(_db, _db.achievementUnlocks);
  $$ReviewSchedulesTableTableManager get reviewSchedules =>
      $$ReviewSchedulesTableTableManager(_db, _db.reviewSchedules);
}
