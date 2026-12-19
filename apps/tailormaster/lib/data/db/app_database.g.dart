// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerCodeMeta = const VerificationMeta(
    'customerCode',
  );
  @override
  late final GeneratedColumn<String> customerCode = GeneratedColumn<String>(
    'customer_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    customerCode,
    name,
    phone,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_code')) {
      context.handle(
        _customerCodeMeta,
        customerCode.isAcceptableOrUnknown(
          data['customer_code']!,
          _customerCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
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
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final String id;
  final String customerCode;
  final String name;
  final String? phone;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Customer({
    required this.id,
    required this.customerCode,
    required this.name,
    this.phone,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_code'] = Variable<String>(customerCode);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      customerCode: Value(customerCode),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<String>(json['id']),
      customerCode: serializer.fromJson<String>(json['customerCode']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerCode': serializer.toJson<String>(customerCode),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Customer copyWith({
    String? id,
    String? customerCode,
    String? name,
    Value<String?> phone = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Customer(
    id: id ?? this.id,
    customerCode: customerCode ?? this.customerCode,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      customerCode: data.customerCode.present
          ? data.customerCode.value
          : this.customerCode,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('customerCode: $customerCode, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, customerCode, name, phone, notes, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.customerCode == this.customerCode &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<String> id;
  final Value<String> customerCode;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.customerCode = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String customerCode,
    required String name,
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerCode = Value(customerCode),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Customer> custom({
    Expression<String>? id,
    Expression<String>? customerCode,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerCode != null) 'customer_code': customerCode,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? customerCode,
    Value<String>? name,
    Value<String?>? phone,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      customerCode: customerCode ?? this.customerCode,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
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
    if (customerCode.present) {
      map['customer_code'] = Variable<String>(customerCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('customerCode: $customerCode, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementProfilesTable extends MeasurementProfiles
    with TableInfo<$MeasurementProfilesTable, MeasurementProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _garmentCategoryMeta = const VerificationMeta(
    'garmentCategory',
  );
  @override
  late final GeneratedColumn<String> garmentCategory = GeneratedColumn<String>(
    'garment_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('blouse'),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presetSizeMeta = const VerificationMeta(
    'presetSize',
  );
  @override
  late final GeneratedColumn<String> presetSize = GeneratedColumn<String>(
    'preset_size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('body'),
  );
  static const VerificationMeta _measurementsJsonMeta = const VerificationMeta(
    'measurementsJson',
  );
  @override
  late final GeneratedColumn<String> measurementsJson = GeneratedColumn<String>(
    'measurements_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    garmentCategory,
    label,
    presetSize,
    source,
    measurementsJson,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurement_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeasurementProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('garment_category')) {
      context.handle(
        _garmentCategoryMeta,
        garmentCategory.isAcceptableOrUnknown(
          data['garment_category']!,
          _garmentCategoryMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('preset_size')) {
      context.handle(
        _presetSizeMeta,
        presetSize.isAcceptableOrUnknown(data['preset_size']!, _presetSizeMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('measurements_json')) {
      context.handle(
        _measurementsJsonMeta,
        measurementsJson.isAcceptableOrUnknown(
          data['measurements_json']!,
          _measurementsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measurementsJsonMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  MeasurementProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      garmentCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_category'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      presetSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset_size'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      measurementsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measurements_json'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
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
  $MeasurementProfilesTable createAlias(String alias) {
    return $MeasurementProfilesTable(attachedDatabase, alias);
  }
}

class MeasurementProfile extends DataClass
    implements Insertable<MeasurementProfile> {
  final String id;
  final String? customerId;
  final String garmentCategory;
  final String label;
  final String? presetSize;
  final String source;
  final String measurementsJson;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MeasurementProfile({
    required this.id,
    this.customerId,
    required this.garmentCategory,
    required this.label,
    this.presetSize,
    required this.source,
    required this.measurementsJson,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['garment_category'] = Variable<String>(garmentCategory);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || presetSize != null) {
      map['preset_size'] = Variable<String>(presetSize);
    }
    map['source'] = Variable<String>(source);
    map['measurements_json'] = Variable<String>(measurementsJson);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MeasurementProfilesCompanion toCompanion(bool nullToAbsent) {
    return MeasurementProfilesCompanion(
      id: Value(id),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      garmentCategory: Value(garmentCategory),
      label: Value(label),
      presetSize: presetSize == null && nullToAbsent
          ? const Value.absent()
          : Value(presetSize),
      source: Value(source),
      measurementsJson: Value(measurementsJson),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MeasurementProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementProfile(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      garmentCategory: serializer.fromJson<String>(json['garmentCategory']),
      label: serializer.fromJson<String>(json['label']),
      presetSize: serializer.fromJson<String?>(json['presetSize']),
      source: serializer.fromJson<String>(json['source']),
      measurementsJson: serializer.fromJson<String>(json['measurementsJson']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String?>(customerId),
      'garmentCategory': serializer.toJson<String>(garmentCategory),
      'label': serializer.toJson<String>(label),
      'presetSize': serializer.toJson<String?>(presetSize),
      'source': serializer.toJson<String>(source),
      'measurementsJson': serializer.toJson<String>(measurementsJson),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MeasurementProfile copyWith({
    String? id,
    Value<String?> customerId = const Value.absent(),
    String? garmentCategory,
    String? label,
    Value<String?> presetSize = const Value.absent(),
    String? source,
    String? measurementsJson,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MeasurementProfile(
    id: id ?? this.id,
    customerId: customerId.present ? customerId.value : this.customerId,
    garmentCategory: garmentCategory ?? this.garmentCategory,
    label: label ?? this.label,
    presetSize: presetSize.present ? presetSize.value : this.presetSize,
    source: source ?? this.source,
    measurementsJson: measurementsJson ?? this.measurementsJson,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MeasurementProfile copyWithCompanion(MeasurementProfilesCompanion data) {
    return MeasurementProfile(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      garmentCategory: data.garmentCategory.present
          ? data.garmentCategory.value
          : this.garmentCategory,
      label: data.label.present ? data.label.value : this.label,
      presetSize: data.presetSize.present
          ? data.presetSize.value
          : this.presetSize,
      source: data.source.present ? data.source.value : this.source,
      measurementsJson: data.measurementsJson.present
          ? data.measurementsJson.value
          : this.measurementsJson,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementProfile(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('garmentCategory: $garmentCategory, ')
          ..write('label: $label, ')
          ..write('presetSize: $presetSize, ')
          ..write('source: $source, ')
          ..write('measurementsJson: $measurementsJson, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    garmentCategory,
    label,
    presetSize,
    source,
    measurementsJson,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementProfile &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.garmentCategory == this.garmentCategory &&
          other.label == this.label &&
          other.presetSize == this.presetSize &&
          other.source == this.source &&
          other.measurementsJson == this.measurementsJson &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MeasurementProfilesCompanion extends UpdateCompanion<MeasurementProfile> {
  final Value<String> id;
  final Value<String?> customerId;
  final Value<String> garmentCategory;
  final Value<String> label;
  final Value<String?> presetSize;
  final Value<String> source;
  final Value<String> measurementsJson;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MeasurementProfilesCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.garmentCategory = const Value.absent(),
    this.label = const Value.absent(),
    this.presetSize = const Value.absent(),
    this.source = const Value.absent(),
    this.measurementsJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementProfilesCompanion.insert({
    required String id,
    this.customerId = const Value.absent(),
    this.garmentCategory = const Value.absent(),
    required String label,
    this.presetSize = const Value.absent(),
    this.source = const Value.absent(),
    required String measurementsJson,
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       measurementsJson = Value(measurementsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MeasurementProfile> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? garmentCategory,
    Expression<String>? label,
    Expression<String>? presetSize,
    Expression<String>? source,
    Expression<String>? measurementsJson,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (garmentCategory != null) 'garment_category': garmentCategory,
      if (label != null) 'label': label,
      if (presetSize != null) 'preset_size': presetSize,
      if (source != null) 'source': source,
      if (measurementsJson != null) 'measurements_json': measurementsJson,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementProfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? customerId,
    Value<String>? garmentCategory,
    Value<String>? label,
    Value<String?>? presetSize,
    Value<String>? source,
    Value<String>? measurementsJson,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MeasurementProfilesCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      garmentCategory: garmentCategory ?? this.garmentCategory,
      label: label ?? this.label,
      presetSize: presetSize ?? this.presetSize,
      source: source ?? this.source,
      measurementsJson: measurementsJson ?? this.measurementsJson,
      notes: notes ?? this.notes,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (garmentCategory.present) {
      map['garment_category'] = Variable<String>(garmentCategory.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (presetSize.present) {
      map['preset_size'] = Variable<String>(presetSize.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (measurementsJson.present) {
      map['measurements_json'] = Variable<String>(measurementsJson.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('MeasurementProfilesCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('garmentCategory: $garmentCategory, ')
          ..write('label: $label, ')
          ..write('presetSize: $presetSize, ')
          ..write('source: $source, ')
          ..write('measurementsJson: $measurementsJson, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PatternDraftsTable extends PatternDrafts
    with TableInfo<$PatternDraftsTable, PatternDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatternDraftsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _measurementProfileIdMeta =
      const VerificationMeta('measurementProfileId');
  @override
  late final GeneratedColumn<String> measurementProfileId =
      GeneratedColumn<String>(
        'measurement_profile_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES measurement_profiles (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _garmentCategoryMeta = const VerificationMeta(
    'garmentCategory',
  );
  @override
  late final GeneratedColumn<String> garmentCategory = GeneratedColumn<String>(
    'garment_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('blouse'),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formulaVersionMeta = const VerificationMeta(
    'formulaVersion',
  );
  @override
  late final GeneratedColumn<String> formulaVersion = GeneratedColumn<String>(
    'formula_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedComponentsJsonMeta =
      const VerificationMeta('selectedComponentsJson');
  @override
  late final GeneratedColumn<String> selectedComponentsJson =
      GeneratedColumn<String>(
        'selected_components_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _measurementsSnapshotJsonMeta =
      const VerificationMeta('measurementsSnapshotJson');
  @override
  late final GeneratedColumn<String> measurementsSnapshotJson =
      GeneratedColumn<String>(
        'measurements_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _overridesJsonMeta = const VerificationMeta(
    'overridesJson',
  );
  @override
  late final GeneratedColumn<String> overridesJson = GeneratedColumn<String>(
    'overrides_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previewConfigJsonMeta = const VerificationMeta(
    'previewConfigJson',
  );
  @override
  late final GeneratedColumn<String> previewConfigJson =
      GeneratedColumn<String>(
        'preview_config_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _markingProgressJsonMeta =
      const VerificationMeta('markingProgressJson');
  @override
  late final GeneratedColumn<String> markingProgressJson =
      GeneratedColumn<String>(
        'marking_progress_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _thumbnailSvgMeta = const VerificationMeta(
    'thumbnailSvg',
  );
  @override
  late final GeneratedColumn<String> thumbnailSvg = GeneratedColumn<String>(
    'thumbnail_svg',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    customerId,
    measurementProfileId,
    garmentCategory,
    templateId,
    formulaVersion,
    selectedComponentsJson,
    measurementsSnapshotJson,
    overridesJson,
    previewConfigJson,
    markingProgressJson,
    thumbnailSvg,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pattern_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PatternDraft> instance, {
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
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('measurement_profile_id')) {
      context.handle(
        _measurementProfileIdMeta,
        measurementProfileId.isAcceptableOrUnknown(
          data['measurement_profile_id']!,
          _measurementProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('garment_category')) {
      context.handle(
        _garmentCategoryMeta,
        garmentCategory.isAcceptableOrUnknown(
          data['garment_category']!,
          _garmentCategoryMeta,
        ),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('formula_version')) {
      context.handle(
        _formulaVersionMeta,
        formulaVersion.isAcceptableOrUnknown(
          data['formula_version']!,
          _formulaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formulaVersionMeta);
    }
    if (data.containsKey('selected_components_json')) {
      context.handle(
        _selectedComponentsJsonMeta,
        selectedComponentsJson.isAcceptableOrUnknown(
          data['selected_components_json']!,
          _selectedComponentsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedComponentsJsonMeta);
    }
    if (data.containsKey('measurements_snapshot_json')) {
      context.handle(
        _measurementsSnapshotJsonMeta,
        measurementsSnapshotJson.isAcceptableOrUnknown(
          data['measurements_snapshot_json']!,
          _measurementsSnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measurementsSnapshotJsonMeta);
    }
    if (data.containsKey('overrides_json')) {
      context.handle(
        _overridesJsonMeta,
        overridesJson.isAcceptableOrUnknown(
          data['overrides_json']!,
          _overridesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_overridesJsonMeta);
    }
    if (data.containsKey('preview_config_json')) {
      context.handle(
        _previewConfigJsonMeta,
        previewConfigJson.isAcceptableOrUnknown(
          data['preview_config_json']!,
          _previewConfigJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previewConfigJsonMeta);
    }
    if (data.containsKey('marking_progress_json')) {
      context.handle(
        _markingProgressJsonMeta,
        markingProgressJson.isAcceptableOrUnknown(
          data['marking_progress_json']!,
          _markingProgressJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_markingProgressJsonMeta);
    }
    if (data.containsKey('thumbnail_svg')) {
      context.handle(
        _thumbnailSvgMeta,
        thumbnailSvg.isAcceptableOrUnknown(
          data['thumbnail_svg']!,
          _thumbnailSvgMeta,
        ),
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
  PatternDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PatternDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      measurementProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measurement_profile_id'],
      ),
      garmentCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_category'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      formulaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}formula_version'],
      )!,
      selectedComponentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_components_json'],
      )!,
      measurementsSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measurements_snapshot_json'],
      )!,
      overridesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overrides_json'],
      )!,
      previewConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview_config_json'],
      )!,
      markingProgressJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marking_progress_json'],
      )!,
      thumbnailSvg: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_svg'],
      ),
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
  $PatternDraftsTable createAlias(String alias) {
    return $PatternDraftsTable(attachedDatabase, alias);
  }
}

class PatternDraft extends DataClass implements Insertable<PatternDraft> {
  final String id;
  final String title;
  final String? customerId;
  final String? measurementProfileId;
  final String garmentCategory;
  final String templateId;
  final String formulaVersion;
  final String selectedComponentsJson;
  final String measurementsSnapshotJson;
  final String overridesJson;
  final String previewConfigJson;
  final String markingProgressJson;
  final String? thumbnailSvg;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PatternDraft({
    required this.id,
    required this.title,
    this.customerId,
    this.measurementProfileId,
    required this.garmentCategory,
    required this.templateId,
    required this.formulaVersion,
    required this.selectedComponentsJson,
    required this.measurementsSnapshotJson,
    required this.overridesJson,
    required this.previewConfigJson,
    required this.markingProgressJson,
    this.thumbnailSvg,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || measurementProfileId != null) {
      map['measurement_profile_id'] = Variable<String>(measurementProfileId);
    }
    map['garment_category'] = Variable<String>(garmentCategory);
    map['template_id'] = Variable<String>(templateId);
    map['formula_version'] = Variable<String>(formulaVersion);
    map['selected_components_json'] = Variable<String>(selectedComponentsJson);
    map['measurements_snapshot_json'] = Variable<String>(
      measurementsSnapshotJson,
    );
    map['overrides_json'] = Variable<String>(overridesJson);
    map['preview_config_json'] = Variable<String>(previewConfigJson);
    map['marking_progress_json'] = Variable<String>(markingProgressJson);
    if (!nullToAbsent || thumbnailSvg != null) {
      map['thumbnail_svg'] = Variable<String>(thumbnailSvg);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PatternDraftsCompanion toCompanion(bool nullToAbsent) {
    return PatternDraftsCompanion(
      id: Value(id),
      title: Value(title),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      measurementProfileId: measurementProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(measurementProfileId),
      garmentCategory: Value(garmentCategory),
      templateId: Value(templateId),
      formulaVersion: Value(formulaVersion),
      selectedComponentsJson: Value(selectedComponentsJson),
      measurementsSnapshotJson: Value(measurementsSnapshotJson),
      overridesJson: Value(overridesJson),
      previewConfigJson: Value(previewConfigJson),
      markingProgressJson: Value(markingProgressJson),
      thumbnailSvg: thumbnailSvg == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailSvg),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PatternDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PatternDraft(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      measurementProfileId: serializer.fromJson<String?>(
        json['measurementProfileId'],
      ),
      garmentCategory: serializer.fromJson<String>(json['garmentCategory']),
      templateId: serializer.fromJson<String>(json['templateId']),
      formulaVersion: serializer.fromJson<String>(json['formulaVersion']),
      selectedComponentsJson: serializer.fromJson<String>(
        json['selectedComponentsJson'],
      ),
      measurementsSnapshotJson: serializer.fromJson<String>(
        json['measurementsSnapshotJson'],
      ),
      overridesJson: serializer.fromJson<String>(json['overridesJson']),
      previewConfigJson: serializer.fromJson<String>(json['previewConfigJson']),
      markingProgressJson: serializer.fromJson<String>(
        json['markingProgressJson'],
      ),
      thumbnailSvg: serializer.fromJson<String?>(json['thumbnailSvg']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'customerId': serializer.toJson<String?>(customerId),
      'measurementProfileId': serializer.toJson<String?>(measurementProfileId),
      'garmentCategory': serializer.toJson<String>(garmentCategory),
      'templateId': serializer.toJson<String>(templateId),
      'formulaVersion': serializer.toJson<String>(formulaVersion),
      'selectedComponentsJson': serializer.toJson<String>(
        selectedComponentsJson,
      ),
      'measurementsSnapshotJson': serializer.toJson<String>(
        measurementsSnapshotJson,
      ),
      'overridesJson': serializer.toJson<String>(overridesJson),
      'previewConfigJson': serializer.toJson<String>(previewConfigJson),
      'markingProgressJson': serializer.toJson<String>(markingProgressJson),
      'thumbnailSvg': serializer.toJson<String?>(thumbnailSvg),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PatternDraft copyWith({
    String? id,
    String? title,
    Value<String?> customerId = const Value.absent(),
    Value<String?> measurementProfileId = const Value.absent(),
    String? garmentCategory,
    String? templateId,
    String? formulaVersion,
    String? selectedComponentsJson,
    String? measurementsSnapshotJson,
    String? overridesJson,
    String? previewConfigJson,
    String? markingProgressJson,
    Value<String?> thumbnailSvg = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PatternDraft(
    id: id ?? this.id,
    title: title ?? this.title,
    customerId: customerId.present ? customerId.value : this.customerId,
    measurementProfileId: measurementProfileId.present
        ? measurementProfileId.value
        : this.measurementProfileId,
    garmentCategory: garmentCategory ?? this.garmentCategory,
    templateId: templateId ?? this.templateId,
    formulaVersion: formulaVersion ?? this.formulaVersion,
    selectedComponentsJson:
        selectedComponentsJson ?? this.selectedComponentsJson,
    measurementsSnapshotJson:
        measurementsSnapshotJson ?? this.measurementsSnapshotJson,
    overridesJson: overridesJson ?? this.overridesJson,
    previewConfigJson: previewConfigJson ?? this.previewConfigJson,
    markingProgressJson: markingProgressJson ?? this.markingProgressJson,
    thumbnailSvg: thumbnailSvg.present ? thumbnailSvg.value : this.thumbnailSvg,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PatternDraft copyWithCompanion(PatternDraftsCompanion data) {
    return PatternDraft(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      measurementProfileId: data.measurementProfileId.present
          ? data.measurementProfileId.value
          : this.measurementProfileId,
      garmentCategory: data.garmentCategory.present
          ? data.garmentCategory.value
          : this.garmentCategory,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      formulaVersion: data.formulaVersion.present
          ? data.formulaVersion.value
          : this.formulaVersion,
      selectedComponentsJson: data.selectedComponentsJson.present
          ? data.selectedComponentsJson.value
          : this.selectedComponentsJson,
      measurementsSnapshotJson: data.measurementsSnapshotJson.present
          ? data.measurementsSnapshotJson.value
          : this.measurementsSnapshotJson,
      overridesJson: data.overridesJson.present
          ? data.overridesJson.value
          : this.overridesJson,
      previewConfigJson: data.previewConfigJson.present
          ? data.previewConfigJson.value
          : this.previewConfigJson,
      markingProgressJson: data.markingProgressJson.present
          ? data.markingProgressJson.value
          : this.markingProgressJson,
      thumbnailSvg: data.thumbnailSvg.present
          ? data.thumbnailSvg.value
          : this.thumbnailSvg,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PatternDraft(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('customerId: $customerId, ')
          ..write('measurementProfileId: $measurementProfileId, ')
          ..write('garmentCategory: $garmentCategory, ')
          ..write('templateId: $templateId, ')
          ..write('formulaVersion: $formulaVersion, ')
          ..write('selectedComponentsJson: $selectedComponentsJson, ')
          ..write('measurementsSnapshotJson: $measurementsSnapshotJson, ')
          ..write('overridesJson: $overridesJson, ')
          ..write('previewConfigJson: $previewConfigJson, ')
          ..write('markingProgressJson: $markingProgressJson, ')
          ..write('thumbnailSvg: $thumbnailSvg, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    customerId,
    measurementProfileId,
    garmentCategory,
    templateId,
    formulaVersion,
    selectedComponentsJson,
    measurementsSnapshotJson,
    overridesJson,
    previewConfigJson,
    markingProgressJson,
    thumbnailSvg,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PatternDraft &&
          other.id == this.id &&
          other.title == this.title &&
          other.customerId == this.customerId &&
          other.measurementProfileId == this.measurementProfileId &&
          other.garmentCategory == this.garmentCategory &&
          other.templateId == this.templateId &&
          other.formulaVersion == this.formulaVersion &&
          other.selectedComponentsJson == this.selectedComponentsJson &&
          other.measurementsSnapshotJson == this.measurementsSnapshotJson &&
          other.overridesJson == this.overridesJson &&
          other.previewConfigJson == this.previewConfigJson &&
          other.markingProgressJson == this.markingProgressJson &&
          other.thumbnailSvg == this.thumbnailSvg &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PatternDraftsCompanion extends UpdateCompanion<PatternDraft> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> customerId;
  final Value<String?> measurementProfileId;
  final Value<String> garmentCategory;
  final Value<String> templateId;
  final Value<String> formulaVersion;
  final Value<String> selectedComponentsJson;
  final Value<String> measurementsSnapshotJson;
  final Value<String> overridesJson;
  final Value<String> previewConfigJson;
  final Value<String> markingProgressJson;
  final Value<String?> thumbnailSvg;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PatternDraftsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.customerId = const Value.absent(),
    this.measurementProfileId = const Value.absent(),
    this.garmentCategory = const Value.absent(),
    this.templateId = const Value.absent(),
    this.formulaVersion = const Value.absent(),
    this.selectedComponentsJson = const Value.absent(),
    this.measurementsSnapshotJson = const Value.absent(),
    this.overridesJson = const Value.absent(),
    this.previewConfigJson = const Value.absent(),
    this.markingProgressJson = const Value.absent(),
    this.thumbnailSvg = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PatternDraftsCompanion.insert({
    required String id,
    required String title,
    this.customerId = const Value.absent(),
    this.measurementProfileId = const Value.absent(),
    this.garmentCategory = const Value.absent(),
    required String templateId,
    required String formulaVersion,
    required String selectedComponentsJson,
    required String measurementsSnapshotJson,
    required String overridesJson,
    required String previewConfigJson,
    required String markingProgressJson,
    this.thumbnailSvg = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       templateId = Value(templateId),
       formulaVersion = Value(formulaVersion),
       selectedComponentsJson = Value(selectedComponentsJson),
       measurementsSnapshotJson = Value(measurementsSnapshotJson),
       overridesJson = Value(overridesJson),
       previewConfigJson = Value(previewConfigJson),
       markingProgressJson = Value(markingProgressJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PatternDraft> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? customerId,
    Expression<String>? measurementProfileId,
    Expression<String>? garmentCategory,
    Expression<String>? templateId,
    Expression<String>? formulaVersion,
    Expression<String>? selectedComponentsJson,
    Expression<String>? measurementsSnapshotJson,
    Expression<String>? overridesJson,
    Expression<String>? previewConfigJson,
    Expression<String>? markingProgressJson,
    Expression<String>? thumbnailSvg,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (customerId != null) 'customer_id': customerId,
      if (measurementProfileId != null)
        'measurement_profile_id': measurementProfileId,
      if (garmentCategory != null) 'garment_category': garmentCategory,
      if (templateId != null) 'template_id': templateId,
      if (formulaVersion != null) 'formula_version': formulaVersion,
      if (selectedComponentsJson != null)
        'selected_components_json': selectedComponentsJson,
      if (measurementsSnapshotJson != null)
        'measurements_snapshot_json': measurementsSnapshotJson,
      if (overridesJson != null) 'overrides_json': overridesJson,
      if (previewConfigJson != null) 'preview_config_json': previewConfigJson,
      if (markingProgressJson != null)
        'marking_progress_json': markingProgressJson,
      if (thumbnailSvg != null) 'thumbnail_svg': thumbnailSvg,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PatternDraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? customerId,
    Value<String?>? measurementProfileId,
    Value<String>? garmentCategory,
    Value<String>? templateId,
    Value<String>? formulaVersion,
    Value<String>? selectedComponentsJson,
    Value<String>? measurementsSnapshotJson,
    Value<String>? overridesJson,
    Value<String>? previewConfigJson,
    Value<String>? markingProgressJson,
    Value<String?>? thumbnailSvg,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PatternDraftsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      customerId: customerId ?? this.customerId,
      measurementProfileId: measurementProfileId ?? this.measurementProfileId,
      garmentCategory: garmentCategory ?? this.garmentCategory,
      templateId: templateId ?? this.templateId,
      formulaVersion: formulaVersion ?? this.formulaVersion,
      selectedComponentsJson:
          selectedComponentsJson ?? this.selectedComponentsJson,
      measurementsSnapshotJson:
          measurementsSnapshotJson ?? this.measurementsSnapshotJson,
      overridesJson: overridesJson ?? this.overridesJson,
      previewConfigJson: previewConfigJson ?? this.previewConfigJson,
      markingProgressJson: markingProgressJson ?? this.markingProgressJson,
      thumbnailSvg: thumbnailSvg ?? this.thumbnailSvg,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (measurementProfileId.present) {
      map['measurement_profile_id'] = Variable<String>(
        measurementProfileId.value,
      );
    }
    if (garmentCategory.present) {
      map['garment_category'] = Variable<String>(garmentCategory.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (formulaVersion.present) {
      map['formula_version'] = Variable<String>(formulaVersion.value);
    }
    if (selectedComponentsJson.present) {
      map['selected_components_json'] = Variable<String>(
        selectedComponentsJson.value,
      );
    }
    if (measurementsSnapshotJson.present) {
      map['measurements_snapshot_json'] = Variable<String>(
        measurementsSnapshotJson.value,
      );
    }
    if (overridesJson.present) {
      map['overrides_json'] = Variable<String>(overridesJson.value);
    }
    if (previewConfigJson.present) {
      map['preview_config_json'] = Variable<String>(previewConfigJson.value);
    }
    if (markingProgressJson.present) {
      map['marking_progress_json'] = Variable<String>(
        markingProgressJson.value,
      );
    }
    if (thumbnailSvg.present) {
      map['thumbnail_svg'] = Variable<String>(thumbnailSvg.value);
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
    return (StringBuffer('PatternDraftsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('customerId: $customerId, ')
          ..write('measurementProfileId: $measurementProfileId, ')
          ..write('garmentCategory: $garmentCategory, ')
          ..write('templateId: $templateId, ')
          ..write('formulaVersion: $formulaVersion, ')
          ..write('selectedComponentsJson: $selectedComponentsJson, ')
          ..write('measurementsSnapshotJson: $measurementsSnapshotJson, ')
          ..write('overridesJson: $overridesJson, ')
          ..write('previewConfigJson: $previewConfigJson, ')
          ..write('markingProgressJson: $markingProgressJson, ')
          ..write('thumbnailSvg: $thumbnailSvg, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectorCalibrationsTable extends ProjectorCalibrations
    with TableInfo<$ProjectorCalibrationsTable, ProjectorCalibration> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectorCalibrationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _refWidthMmMeta = const VerificationMeta(
    'refWidthMm',
  );
  @override
  late final GeneratedColumn<double> refWidthMm = GeneratedColumn<double>(
    'ref_width_mm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refHeightMmMeta = const VerificationMeta(
    'refHeightMm',
  );
  @override
  late final GeneratedColumn<double> refHeightMm = GeneratedColumn<double>(
    'ref_height_mm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cornersJsonMeta = const VerificationMeta(
    'cornersJson',
  );
  @override
  late final GeneratedColumn<String> cornersJson = GeneratedColumn<String>(
    'corners_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paletteMeta = const VerificationMeta(
    'palette',
  );
  @override
  late final GeneratedColumn<String> palette = GeneratedColumn<String>(
    'palette',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dark'),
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
    id,
    name,
    refWidthMm,
    refHeightMm,
    cornersJson,
    palette,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projector_calibrations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectorCalibration> instance, {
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
    if (data.containsKey('ref_width_mm')) {
      context.handle(
        _refWidthMmMeta,
        refWidthMm.isAcceptableOrUnknown(
          data['ref_width_mm']!,
          _refWidthMmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refWidthMmMeta);
    }
    if (data.containsKey('ref_height_mm')) {
      context.handle(
        _refHeightMmMeta,
        refHeightMm.isAcceptableOrUnknown(
          data['ref_height_mm']!,
          _refHeightMmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refHeightMmMeta);
    }
    if (data.containsKey('corners_json')) {
      context.handle(
        _cornersJsonMeta,
        cornersJson.isAcceptableOrUnknown(
          data['corners_json']!,
          _cornersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cornersJsonMeta);
    }
    if (data.containsKey('palette')) {
      context.handle(
        _paletteMeta,
        palette.isAcceptableOrUnknown(data['palette']!, _paletteMeta),
      );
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
  ProjectorCalibration map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectorCalibration(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      refWidthMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ref_width_mm'],
      )!,
      refHeightMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ref_height_mm'],
      )!,
      cornersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corners_json'],
      )!,
      palette: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}palette'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProjectorCalibrationsTable createAlias(String alias) {
    return $ProjectorCalibrationsTable(attachedDatabase, alias);
  }
}

class ProjectorCalibration extends DataClass
    implements Insertable<ProjectorCalibration> {
  final String id;
  final String name;
  final double refWidthMm;
  final double refHeightMm;
  final String cornersJson;
  final String palette;
  final DateTime updatedAt;
  const ProjectorCalibration({
    required this.id,
    required this.name,
    required this.refWidthMm,
    required this.refHeightMm,
    required this.cornersJson,
    required this.palette,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['ref_width_mm'] = Variable<double>(refWidthMm);
    map['ref_height_mm'] = Variable<double>(refHeightMm);
    map['corners_json'] = Variable<String>(cornersJson);
    map['palette'] = Variable<String>(palette);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProjectorCalibrationsCompanion toCompanion(bool nullToAbsent) {
    return ProjectorCalibrationsCompanion(
      id: Value(id),
      name: Value(name),
      refWidthMm: Value(refWidthMm),
      refHeightMm: Value(refHeightMm),
      cornersJson: Value(cornersJson),
      palette: Value(palette),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProjectorCalibration.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectorCalibration(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      refWidthMm: serializer.fromJson<double>(json['refWidthMm']),
      refHeightMm: serializer.fromJson<double>(json['refHeightMm']),
      cornersJson: serializer.fromJson<String>(json['cornersJson']),
      palette: serializer.fromJson<String>(json['palette']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'refWidthMm': serializer.toJson<double>(refWidthMm),
      'refHeightMm': serializer.toJson<double>(refHeightMm),
      'cornersJson': serializer.toJson<String>(cornersJson),
      'palette': serializer.toJson<String>(palette),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProjectorCalibration copyWith({
    String? id,
    String? name,
    double? refWidthMm,
    double? refHeightMm,
    String? cornersJson,
    String? palette,
    DateTime? updatedAt,
  }) => ProjectorCalibration(
    id: id ?? this.id,
    name: name ?? this.name,
    refWidthMm: refWidthMm ?? this.refWidthMm,
    refHeightMm: refHeightMm ?? this.refHeightMm,
    cornersJson: cornersJson ?? this.cornersJson,
    palette: palette ?? this.palette,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProjectorCalibration copyWithCompanion(ProjectorCalibrationsCompanion data) {
    return ProjectorCalibration(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      refWidthMm: data.refWidthMm.present
          ? data.refWidthMm.value
          : this.refWidthMm,
      refHeightMm: data.refHeightMm.present
          ? data.refHeightMm.value
          : this.refHeightMm,
      cornersJson: data.cornersJson.present
          ? data.cornersJson.value
          : this.cornersJson,
      palette: data.palette.present ? data.palette.value : this.palette,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectorCalibration(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('refWidthMm: $refWidthMm, ')
          ..write('refHeightMm: $refHeightMm, ')
          ..write('cornersJson: $cornersJson, ')
          ..write('palette: $palette, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    refWidthMm,
    refHeightMm,
    cornersJson,
    palette,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectorCalibration &&
          other.id == this.id &&
          other.name == this.name &&
          other.refWidthMm == this.refWidthMm &&
          other.refHeightMm == this.refHeightMm &&
          other.cornersJson == this.cornersJson &&
          other.palette == this.palette &&
          other.updatedAt == this.updatedAt);
}

class ProjectorCalibrationsCompanion
    extends UpdateCompanion<ProjectorCalibration> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> refWidthMm;
  final Value<double> refHeightMm;
  final Value<String> cornersJson;
  final Value<String> palette;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProjectorCalibrationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.refWidthMm = const Value.absent(),
    this.refHeightMm = const Value.absent(),
    this.cornersJson = const Value.absent(),
    this.palette = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectorCalibrationsCompanion.insert({
    required String id,
    required String name,
    required double refWidthMm,
    required double refHeightMm,
    required String cornersJson,
    this.palette = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       refWidthMm = Value(refWidthMm),
       refHeightMm = Value(refHeightMm),
       cornersJson = Value(cornersJson),
       updatedAt = Value(updatedAt);
  static Insertable<ProjectorCalibration> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? refWidthMm,
    Expression<double>? refHeightMm,
    Expression<String>? cornersJson,
    Expression<String>? palette,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (refWidthMm != null) 'ref_width_mm': refWidthMm,
      if (refHeightMm != null) 'ref_height_mm': refHeightMm,
      if (cornersJson != null) 'corners_json': cornersJson,
      if (palette != null) 'palette': palette,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectorCalibrationsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? refWidthMm,
    Value<double>? refHeightMm,
    Value<String>? cornersJson,
    Value<String>? palette,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProjectorCalibrationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      refWidthMm: refWidthMm ?? this.refWidthMm,
      refHeightMm: refHeightMm ?? this.refHeightMm,
      cornersJson: cornersJson ?? this.cornersJson,
      palette: palette ?? this.palette,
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
    if (refWidthMm.present) {
      map['ref_width_mm'] = Variable<double>(refWidthMm.value);
    }
    if (refHeightMm.present) {
      map['ref_height_mm'] = Variable<double>(refHeightMm.value);
    }
    if (cornersJson.present) {
      map['corners_json'] = Variable<String>(cornersJson.value);
    }
    if (palette.present) {
      map['palette'] = Variable<String>(palette.value);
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
    return (StringBuffer('ProjectorCalibrationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('refWidthMm: $refWidthMm, ')
          ..write('refHeightMm: $refHeightMm, ')
          ..write('cornersJson: $cornersJson, ')
          ..write('palette: $palette, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExportHistoryTable extends ExportHistory
    with TableInfo<$ExportHistoryTable, ExportHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExportHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  @override
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pattern_drafts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    draftId,
    format,
    settingsJson,
    filePath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'export_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExportHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsJsonMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExportHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExportHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExportHistoryTable createAlias(String alias) {
    return $ExportHistoryTable(attachedDatabase, alias);
  }
}

class ExportHistoryData extends DataClass
    implements Insertable<ExportHistoryData> {
  final String id;
  final String draftId;
  final String format;
  final String settingsJson;
  final String? filePath;
  final DateTime createdAt;
  const ExportHistoryData({
    required this.id,
    required this.draftId,
    required this.format,
    required this.settingsJson,
    this.filePath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['draft_id'] = Variable<String>(draftId);
    map['format'] = Variable<String>(format);
    map['settings_json'] = Variable<String>(settingsJson);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExportHistoryCompanion toCompanion(bool nullToAbsent) {
    return ExportHistoryCompanion(
      id: Value(id),
      draftId: Value(draftId),
      format: Value(format),
      settingsJson: Value(settingsJson),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      createdAt: Value(createdAt),
    );
  }

  factory ExportHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExportHistoryData(
      id: serializer.fromJson<String>(json['id']),
      draftId: serializer.fromJson<String>(json['draftId']),
      format: serializer.fromJson<String>(json['format']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'draftId': serializer.toJson<String>(draftId),
      'format': serializer.toJson<String>(format),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'filePath': serializer.toJson<String?>(filePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExportHistoryData copyWith({
    String? id,
    String? draftId,
    String? format,
    String? settingsJson,
    Value<String?> filePath = const Value.absent(),
    DateTime? createdAt,
  }) => ExportHistoryData(
    id: id ?? this.id,
    draftId: draftId ?? this.draftId,
    format: format ?? this.format,
    settingsJson: settingsJson ?? this.settingsJson,
    filePath: filePath.present ? filePath.value : this.filePath,
    createdAt: createdAt ?? this.createdAt,
  );
  ExportHistoryData copyWithCompanion(ExportHistoryCompanion data) {
    return ExportHistoryData(
      id: data.id.present ? data.id.value : this.id,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      format: data.format.present ? data.format.value : this.format,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExportHistoryData(')
          ..write('id: $id, ')
          ..write('draftId: $draftId, ')
          ..write('format: $format, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('filePath: $filePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, draftId, format, settingsJson, filePath, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExportHistoryData &&
          other.id == this.id &&
          other.draftId == this.draftId &&
          other.format == this.format &&
          other.settingsJson == this.settingsJson &&
          other.filePath == this.filePath &&
          other.createdAt == this.createdAt);
}

class ExportHistoryCompanion extends UpdateCompanion<ExportHistoryData> {
  final Value<String> id;
  final Value<String> draftId;
  final Value<String> format;
  final Value<String> settingsJson;
  final Value<String?> filePath;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ExportHistoryCompanion({
    this.id = const Value.absent(),
    this.draftId = const Value.absent(),
    this.format = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.filePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExportHistoryCompanion.insert({
    required String id,
    required String draftId,
    required String format,
    required String settingsJson,
    this.filePath = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       draftId = Value(draftId),
       format = Value(format),
       settingsJson = Value(settingsJson),
       createdAt = Value(createdAt);
  static Insertable<ExportHistoryData> custom({
    Expression<String>? id,
    Expression<String>? draftId,
    Expression<String>? format,
    Expression<String>? settingsJson,
    Expression<String>? filePath,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (draftId != null) 'draft_id': draftId,
      if (format != null) 'format': format,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (filePath != null) 'file_path': filePath,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExportHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? draftId,
    Value<String>? format,
    Value<String>? settingsJson,
    Value<String?>? filePath,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ExportHistoryCompanion(
      id: id ?? this.id,
      draftId: draftId ?? this.draftId,
      format: format ?? this.format,
      settingsJson: settingsJson ?? this.settingsJson,
      filePath: filePath ?? this.filePath,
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
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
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
    return (StringBuffer('ExportHistoryCompanion(')
          ..write('id: $id, ')
          ..write('draftId: $draftId, ')
          ..write('format: $format, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('filePath: $filePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $MeasurementProfilesTable measurementProfiles =
      $MeasurementProfilesTable(this);
  late final $PatternDraftsTable patternDrafts = $PatternDraftsTable(this);
  late final $ProjectorCalibrationsTable projectorCalibrations =
      $ProjectorCalibrationsTable(this);
  late final $ExportHistoryTable exportHistory = $ExportHistoryTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    customers,
    measurementProfiles,
    patternDrafts,
    projectorCalibrations,
    exportHistory,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'customers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('measurement_profiles', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'customers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pattern_drafts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'measurement_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pattern_drafts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pattern_drafts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('export_history', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      required String id,
      required String customerCode,
      required String name,
      Value<String?> phone,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<String> id,
      Value<String> customerCode,
      Value<String> name,
      Value<String?> phone,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CustomersTableReferences
    extends BaseReferences<_$AppDatabase, $CustomersTable, Customer> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $MeasurementProfilesTable,
    List<MeasurementProfile>
  >
  _measurementProfilesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.measurementProfiles,
        aliasName: $_aliasNameGenerator(
          db.customers.id,
          db.measurementProfiles.customerId,
        ),
      );

  $$MeasurementProfilesTableProcessedTableManager get measurementProfilesRefs {
    final manager = $$MeasurementProfilesTableTableManager(
      $_db,
      $_db.measurementProfiles,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _measurementProfilesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PatternDraftsTable, List<PatternDraft>>
  _patternDraftsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.patternDrafts,
    aliasName: $_aliasNameGenerator(
      db.customers.id,
      db.patternDrafts.customerId,
    ),
  );

  $$PatternDraftsTableProcessedTableManager get patternDraftsRefs {
    final manager = $$PatternDraftsTableTableManager(
      $_db,
      $_db.patternDrafts,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_patternDraftsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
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

  ColumnFilters<String> get customerCode => $composableBuilder(
    column: $table.customerCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

  Expression<bool> measurementProfilesRefs(
    Expression<bool> Function($$MeasurementProfilesTableFilterComposer f) f,
  ) {
    final $$MeasurementProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurementProfiles,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementProfilesTableFilterComposer(
            $db: $db,
            $table: $db.measurementProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> patternDraftsRefs(
    Expression<bool> Function($$PatternDraftsTableFilterComposer f) f,
  ) {
    final $$PatternDraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableFilterComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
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

  ColumnOrderings<String> get customerCode => $composableBuilder(
    column: $table.customerCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerCode => $composableBuilder(
    column: $table.customerCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> measurementProfilesRefs<T extends Object>(
    Expression<T> Function($$MeasurementProfilesTableAnnotationComposer a) f,
  ) {
    final $$MeasurementProfilesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.measurementProfiles,
          getReferencedColumn: (t) => t.customerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MeasurementProfilesTableAnnotationComposer(
                $db: $db,
                $table: $db.measurementProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> patternDraftsRefs<T extends Object>(
    Expression<T> Function($$PatternDraftsTableAnnotationComposer a) f,
  ) {
    final $$PatternDraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, $$CustomersTableReferences),
          Customer,
          PrefetchHooks Function({
            bool measurementProfilesRefs,
            bool patternDraftsRefs,
          })
        > {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                customerCode: customerCode,
                name: name,
                phone: phone,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerCode,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                customerCode: customerCode,
                name: name,
                phone: phone,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({measurementProfilesRefs = false, patternDraftsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (measurementProfilesRefs) db.measurementProfiles,
                    if (patternDraftsRefs) db.patternDrafts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (measurementProfilesRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          MeasurementProfile
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._measurementProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).measurementProfilesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (patternDraftsRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          PatternDraft
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._patternDraftsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).patternDraftsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, $$CustomersTableReferences),
      Customer,
      PrefetchHooks Function({
        bool measurementProfilesRefs,
        bool patternDraftsRefs,
      })
    >;
typedef $$MeasurementProfilesTableCreateCompanionBuilder =
    MeasurementProfilesCompanion Function({
      required String id,
      Value<String?> customerId,
      Value<String> garmentCategory,
      required String label,
      Value<String?> presetSize,
      Value<String> source,
      required String measurementsJson,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MeasurementProfilesTableUpdateCompanionBuilder =
    MeasurementProfilesCompanion Function({
      Value<String> id,
      Value<String?> customerId,
      Value<String> garmentCategory,
      Value<String> label,
      Value<String?> presetSize,
      Value<String> source,
      Value<String> measurementsJson,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$MeasurementProfilesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MeasurementProfilesTable,
          MeasurementProfile
        > {
  $$MeasurementProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(
          db.measurementProfiles.customerId,
          db.customers.id,
        ),
      );

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PatternDraftsTable, List<PatternDraft>>
  _patternDraftsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.patternDrafts,
    aliasName: $_aliasNameGenerator(
      db.measurementProfiles.id,
      db.patternDrafts.measurementProfileId,
    ),
  );

  $$PatternDraftsTableProcessedTableManager get patternDraftsRefs {
    final manager = $$PatternDraftsTableTableManager($_db, $_db.patternDrafts)
        .filter(
          (f) =>
              f.measurementProfileId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_patternDraftsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MeasurementProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementProfilesTable> {
  $$MeasurementProfilesTableFilterComposer({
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

  ColumnFilters<String> get garmentCategory => $composableBuilder(
    column: $table.garmentCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presetSize => $composableBuilder(
    column: $table.presetSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measurementsJson => $composableBuilder(
    column: $table.measurementsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> patternDraftsRefs(
    Expression<bool> Function($$PatternDraftsTableFilterComposer f) f,
  ) {
    final $$PatternDraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.measurementProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableFilterComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MeasurementProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementProfilesTable> {
  $$MeasurementProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get garmentCategory => $composableBuilder(
    column: $table.garmentCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presetSize => $composableBuilder(
    column: $table.presetSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measurementsJson => $composableBuilder(
    column: $table.measurementsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementProfilesTable> {
  $$MeasurementProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get garmentCategory => $composableBuilder(
    column: $table.garmentCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get presetSize => $composableBuilder(
    column: $table.presetSize,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get measurementsJson => $composableBuilder(
    column: $table.measurementsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> patternDraftsRefs<T extends Object>(
    Expression<T> Function($$PatternDraftsTableAnnotationComposer a) f,
  ) {
    final $$PatternDraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.measurementProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MeasurementProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementProfilesTable,
          MeasurementProfile,
          $$MeasurementProfilesTableFilterComposer,
          $$MeasurementProfilesTableOrderingComposer,
          $$MeasurementProfilesTableAnnotationComposer,
          $$MeasurementProfilesTableCreateCompanionBuilder,
          $$MeasurementProfilesTableUpdateCompanionBuilder,
          (MeasurementProfile, $$MeasurementProfilesTableReferences),
          MeasurementProfile,
          PrefetchHooks Function({bool customerId, bool patternDraftsRefs})
        > {
  $$MeasurementProfilesTableTableManager(
    _$AppDatabase db,
    $MeasurementProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementProfilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MeasurementProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> garmentCategory = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> presetSize = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> measurementsJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementProfilesCompanion(
                id: id,
                customerId: customerId,
                garmentCategory: garmentCategory,
                label: label,
                presetSize: presetSize,
                source: source,
                measurementsJson: measurementsJson,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> customerId = const Value.absent(),
                Value<String> garmentCategory = const Value.absent(),
                required String label,
                Value<String?> presetSize = const Value.absent(),
                Value<String> source = const Value.absent(),
                required String measurementsJson,
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MeasurementProfilesCompanion.insert(
                id: id,
                customerId: customerId,
                garmentCategory: garmentCategory,
                label: label,
                presetSize: presetSize,
                source: source,
                measurementsJson: measurementsJson,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MeasurementProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({customerId = false, patternDraftsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (patternDraftsRefs) db.patternDrafts,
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
                        if (customerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.customerId,
                                    referencedTable:
                                        $$MeasurementProfilesTableReferences
                                            ._customerIdTable(db),
                                    referencedColumn:
                                        $$MeasurementProfilesTableReferences
                                            ._customerIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (patternDraftsRefs)
                        await $_getPrefetchedData<
                          MeasurementProfile,
                          $MeasurementProfilesTable,
                          PatternDraft
                        >(
                          currentTable: table,
                          referencedTable: $$MeasurementProfilesTableReferences
                              ._patternDraftsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MeasurementProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).patternDraftsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.measurementProfileId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MeasurementProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementProfilesTable,
      MeasurementProfile,
      $$MeasurementProfilesTableFilterComposer,
      $$MeasurementProfilesTableOrderingComposer,
      $$MeasurementProfilesTableAnnotationComposer,
      $$MeasurementProfilesTableCreateCompanionBuilder,
      $$MeasurementProfilesTableUpdateCompanionBuilder,
      (MeasurementProfile, $$MeasurementProfilesTableReferences),
      MeasurementProfile,
      PrefetchHooks Function({bool customerId, bool patternDraftsRefs})
    >;
typedef $$PatternDraftsTableCreateCompanionBuilder =
    PatternDraftsCompanion Function({
      required String id,
      required String title,
      Value<String?> customerId,
      Value<String?> measurementProfileId,
      Value<String> garmentCategory,
      required String templateId,
      required String formulaVersion,
      required String selectedComponentsJson,
      required String measurementsSnapshotJson,
      required String overridesJson,
      required String previewConfigJson,
      required String markingProgressJson,
      Value<String?> thumbnailSvg,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PatternDraftsTableUpdateCompanionBuilder =
    PatternDraftsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> customerId,
      Value<String?> measurementProfileId,
      Value<String> garmentCategory,
      Value<String> templateId,
      Value<String> formulaVersion,
      Value<String> selectedComponentsJson,
      Value<String> measurementsSnapshotJson,
      Value<String> overridesJson,
      Value<String> previewConfigJson,
      Value<String> markingProgressJson,
      Value<String?> thumbnailSvg,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PatternDraftsTableReferences
    extends BaseReferences<_$AppDatabase, $PatternDraftsTable, PatternDraft> {
  $$PatternDraftsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(db.patternDrafts.customerId, db.customers.id),
      );

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MeasurementProfilesTable _measurementProfileIdTable(
    _$AppDatabase db,
  ) => db.measurementProfiles.createAlias(
    $_aliasNameGenerator(
      db.patternDrafts.measurementProfileId,
      db.measurementProfiles.id,
    ),
  );

  $$MeasurementProfilesTableProcessedTableManager? get measurementProfileId {
    final $_column = $_itemColumn<String>('measurement_profile_id');
    if ($_column == null) return null;
    final manager = $$MeasurementProfilesTableTableManager(
      $_db,
      $_db.measurementProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _measurementProfileIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExportHistoryTable, List<ExportHistoryData>>
  _exportHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exportHistory,
    aliasName: $_aliasNameGenerator(
      db.patternDrafts.id,
      db.exportHistory.draftId,
    ),
  );

  $$ExportHistoryTableProcessedTableManager get exportHistoryRefs {
    final manager = $$ExportHistoryTableTableManager(
      $_db,
      $_db.exportHistory,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_exportHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PatternDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $PatternDraftsTable> {
  $$PatternDraftsTableFilterComposer({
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

  ColumnFilters<String> get garmentCategory => $composableBuilder(
    column: $table.garmentCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formulaVersion => $composableBuilder(
    column: $table.formulaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedComponentsJson => $composableBuilder(
    column: $table.selectedComponentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measurementsSnapshotJson => $composableBuilder(
    column: $table.measurementsSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overridesJson => $composableBuilder(
    column: $table.overridesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previewConfigJson => $composableBuilder(
    column: $table.previewConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get markingProgressJson => $composableBuilder(
    column: $table.markingProgressJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailSvg => $composableBuilder(
    column: $table.thumbnailSvg,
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

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MeasurementProfilesTableFilterComposer get measurementProfileId {
    final $$MeasurementProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measurementProfileId,
      referencedTable: $db.measurementProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementProfilesTableFilterComposer(
            $db: $db,
            $table: $db.measurementProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> exportHistoryRefs(
    Expression<bool> Function($$ExportHistoryTableFilterComposer f) f,
  ) {
    final $$ExportHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exportHistory,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExportHistoryTableFilterComposer(
            $db: $db,
            $table: $db.exportHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PatternDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $PatternDraftsTable> {
  $$PatternDraftsTableOrderingComposer({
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

  ColumnOrderings<String> get garmentCategory => $composableBuilder(
    column: $table.garmentCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formulaVersion => $composableBuilder(
    column: $table.formulaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedComponentsJson => $composableBuilder(
    column: $table.selectedComponentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measurementsSnapshotJson => $composableBuilder(
    column: $table.measurementsSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overridesJson => $composableBuilder(
    column: $table.overridesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previewConfigJson => $composableBuilder(
    column: $table.previewConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get markingProgressJson => $composableBuilder(
    column: $table.markingProgressJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailSvg => $composableBuilder(
    column: $table.thumbnailSvg,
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

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MeasurementProfilesTableOrderingComposer get measurementProfileId {
    final $$MeasurementProfilesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.measurementProfileId,
          referencedTable: $db.measurementProfiles,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MeasurementProfilesTableOrderingComposer(
                $db: $db,
                $table: $db.measurementProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PatternDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatternDraftsTable> {
  $$PatternDraftsTableAnnotationComposer({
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

  GeneratedColumn<String> get garmentCategory => $composableBuilder(
    column: $table.garmentCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formulaVersion => $composableBuilder(
    column: $table.formulaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedComponentsJson => $composableBuilder(
    column: $table.selectedComponentsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get measurementsSnapshotJson => $composableBuilder(
    column: $table.measurementsSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overridesJson => $composableBuilder(
    column: $table.overridesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previewConfigJson => $composableBuilder(
    column: $table.previewConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get markingProgressJson => $composableBuilder(
    column: $table.markingProgressJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailSvg => $composableBuilder(
    column: $table.thumbnailSvg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MeasurementProfilesTableAnnotationComposer get measurementProfileId {
    final $$MeasurementProfilesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.measurementProfileId,
          referencedTable: $db.measurementProfiles,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MeasurementProfilesTableAnnotationComposer(
                $db: $db,
                $table: $db.measurementProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> exportHistoryRefs<T extends Object>(
    Expression<T> Function($$ExportHistoryTableAnnotationComposer a) f,
  ) {
    final $$ExportHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exportHistory,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExportHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.exportHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PatternDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PatternDraftsTable,
          PatternDraft,
          $$PatternDraftsTableFilterComposer,
          $$PatternDraftsTableOrderingComposer,
          $$PatternDraftsTableAnnotationComposer,
          $$PatternDraftsTableCreateCompanionBuilder,
          $$PatternDraftsTableUpdateCompanionBuilder,
          (PatternDraft, $$PatternDraftsTableReferences),
          PatternDraft,
          PrefetchHooks Function({
            bool customerId,
            bool measurementProfileId,
            bool exportHistoryRefs,
          })
        > {
  $$PatternDraftsTableTableManager(_$AppDatabase db, $PatternDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatternDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatternDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatternDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> measurementProfileId = const Value.absent(),
                Value<String> garmentCategory = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> formulaVersion = const Value.absent(),
                Value<String> selectedComponentsJson = const Value.absent(),
                Value<String> measurementsSnapshotJson = const Value.absent(),
                Value<String> overridesJson = const Value.absent(),
                Value<String> previewConfigJson = const Value.absent(),
                Value<String> markingProgressJson = const Value.absent(),
                Value<String?> thumbnailSvg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatternDraftsCompanion(
                id: id,
                title: title,
                customerId: customerId,
                measurementProfileId: measurementProfileId,
                garmentCategory: garmentCategory,
                templateId: templateId,
                formulaVersion: formulaVersion,
                selectedComponentsJson: selectedComponentsJson,
                measurementsSnapshotJson: measurementsSnapshotJson,
                overridesJson: overridesJson,
                previewConfigJson: previewConfigJson,
                markingProgressJson: markingProgressJson,
                thumbnailSvg: thumbnailSvg,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> customerId = const Value.absent(),
                Value<String?> measurementProfileId = const Value.absent(),
                Value<String> garmentCategory = const Value.absent(),
                required String templateId,
                required String formulaVersion,
                required String selectedComponentsJson,
                required String measurementsSnapshotJson,
                required String overridesJson,
                required String previewConfigJson,
                required String markingProgressJson,
                Value<String?> thumbnailSvg = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PatternDraftsCompanion.insert(
                id: id,
                title: title,
                customerId: customerId,
                measurementProfileId: measurementProfileId,
                garmentCategory: garmentCategory,
                templateId: templateId,
                formulaVersion: formulaVersion,
                selectedComponentsJson: selectedComponentsJson,
                measurementsSnapshotJson: measurementsSnapshotJson,
                overridesJson: overridesJson,
                previewConfigJson: previewConfigJson,
                markingProgressJson: markingProgressJson,
                thumbnailSvg: thumbnailSvg,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PatternDraftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                customerId = false,
                measurementProfileId = false,
                exportHistoryRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (exportHistoryRefs) db.exportHistory,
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
                        if (customerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.customerId,
                                    referencedTable:
                                        $$PatternDraftsTableReferences
                                            ._customerIdTable(db),
                                    referencedColumn:
                                        $$PatternDraftsTableReferences
                                            ._customerIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (measurementProfileId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.measurementProfileId,
                                    referencedTable:
                                        $$PatternDraftsTableReferences
                                            ._measurementProfileIdTable(db),
                                    referencedColumn:
                                        $$PatternDraftsTableReferences
                                            ._measurementProfileIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (exportHistoryRefs)
                        await $_getPrefetchedData<
                          PatternDraft,
                          $PatternDraftsTable,
                          ExportHistoryData
                        >(
                          currentTable: table,
                          referencedTable: $$PatternDraftsTableReferences
                              ._exportHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatternDraftsTableReferences(
                                db,
                                table,
                                p0,
                              ).exportHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.draftId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PatternDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PatternDraftsTable,
      PatternDraft,
      $$PatternDraftsTableFilterComposer,
      $$PatternDraftsTableOrderingComposer,
      $$PatternDraftsTableAnnotationComposer,
      $$PatternDraftsTableCreateCompanionBuilder,
      $$PatternDraftsTableUpdateCompanionBuilder,
      (PatternDraft, $$PatternDraftsTableReferences),
      PatternDraft,
      PrefetchHooks Function({
        bool customerId,
        bool measurementProfileId,
        bool exportHistoryRefs,
      })
    >;
typedef $$ProjectorCalibrationsTableCreateCompanionBuilder =
    ProjectorCalibrationsCompanion Function({
      required String id,
      required String name,
      required double refWidthMm,
      required double refHeightMm,
      required String cornersJson,
      Value<String> palette,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProjectorCalibrationsTableUpdateCompanionBuilder =
    ProjectorCalibrationsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> refWidthMm,
      Value<double> refHeightMm,
      Value<String> cornersJson,
      Value<String> palette,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProjectorCalibrationsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectorCalibrationsTable> {
  $$ProjectorCalibrationsTableFilterComposer({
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

  ColumnFilters<double> get refWidthMm => $composableBuilder(
    column: $table.refWidthMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get refHeightMm => $composableBuilder(
    column: $table.refHeightMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cornersJson => $composableBuilder(
    column: $table.cornersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get palette => $composableBuilder(
    column: $table.palette,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectorCalibrationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectorCalibrationsTable> {
  $$ProjectorCalibrationsTableOrderingComposer({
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

  ColumnOrderings<double> get refWidthMm => $composableBuilder(
    column: $table.refWidthMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get refHeightMm => $composableBuilder(
    column: $table.refHeightMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cornersJson => $composableBuilder(
    column: $table.cornersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get palette => $composableBuilder(
    column: $table.palette,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectorCalibrationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectorCalibrationsTable> {
  $$ProjectorCalibrationsTableAnnotationComposer({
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

  GeneratedColumn<double> get refWidthMm => $composableBuilder(
    column: $table.refWidthMm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get refHeightMm => $composableBuilder(
    column: $table.refHeightMm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cornersJson => $composableBuilder(
    column: $table.cornersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get palette =>
      $composableBuilder(column: $table.palette, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProjectorCalibrationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectorCalibrationsTable,
          ProjectorCalibration,
          $$ProjectorCalibrationsTableFilterComposer,
          $$ProjectorCalibrationsTableOrderingComposer,
          $$ProjectorCalibrationsTableAnnotationComposer,
          $$ProjectorCalibrationsTableCreateCompanionBuilder,
          $$ProjectorCalibrationsTableUpdateCompanionBuilder,
          (
            ProjectorCalibration,
            BaseReferences<
              _$AppDatabase,
              $ProjectorCalibrationsTable,
              ProjectorCalibration
            >,
          ),
          ProjectorCalibration,
          PrefetchHooks Function()
        > {
  $$ProjectorCalibrationsTableTableManager(
    _$AppDatabase db,
    $ProjectorCalibrationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectorCalibrationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProjectorCalibrationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProjectorCalibrationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> refWidthMm = const Value.absent(),
                Value<double> refHeightMm = const Value.absent(),
                Value<String> cornersJson = const Value.absent(),
                Value<String> palette = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectorCalibrationsCompanion(
                id: id,
                name: name,
                refWidthMm: refWidthMm,
                refHeightMm: refHeightMm,
                cornersJson: cornersJson,
                palette: palette,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double refWidthMm,
                required double refHeightMm,
                required String cornersJson,
                Value<String> palette = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProjectorCalibrationsCompanion.insert(
                id: id,
                name: name,
                refWidthMm: refWidthMm,
                refHeightMm: refHeightMm,
                cornersJson: cornersJson,
                palette: palette,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectorCalibrationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectorCalibrationsTable,
      ProjectorCalibration,
      $$ProjectorCalibrationsTableFilterComposer,
      $$ProjectorCalibrationsTableOrderingComposer,
      $$ProjectorCalibrationsTableAnnotationComposer,
      $$ProjectorCalibrationsTableCreateCompanionBuilder,
      $$ProjectorCalibrationsTableUpdateCompanionBuilder,
      (
        ProjectorCalibration,
        BaseReferences<
          _$AppDatabase,
          $ProjectorCalibrationsTable,
          ProjectorCalibration
        >,
      ),
      ProjectorCalibration,
      PrefetchHooks Function()
    >;
typedef $$ExportHistoryTableCreateCompanionBuilder =
    ExportHistoryCompanion Function({
      required String id,
      required String draftId,
      required String format,
      required String settingsJson,
      Value<String?> filePath,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ExportHistoryTableUpdateCompanionBuilder =
    ExportHistoryCompanion Function({
      Value<String> id,
      Value<String> draftId,
      Value<String> format,
      Value<String> settingsJson,
      Value<String?> filePath,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ExportHistoryTableReferences
    extends
        BaseReferences<_$AppDatabase, $ExportHistoryTable, ExportHistoryData> {
  $$ExportHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PatternDraftsTable _draftIdTable(_$AppDatabase db) =>
      db.patternDrafts.createAlias(
        $_aliasNameGenerator(db.exportHistory.draftId, db.patternDrafts.id),
      );

  $$PatternDraftsTableProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $$PatternDraftsTableTableManager(
      $_db,
      $_db.patternDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExportHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ExportHistoryTable> {
  $$ExportHistoryTableFilterComposer({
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

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PatternDraftsTableFilterComposer get draftId {
    final $$PatternDraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableFilterComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExportHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ExportHistoryTable> {
  $$ExportHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatternDraftsTableOrderingComposer get draftId {
    final $$PatternDraftsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableOrderingComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExportHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExportHistoryTable> {
  $$ExportHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PatternDraftsTableAnnotationComposer get draftId {
    final $$PatternDraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.patternDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatternDraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.patternDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExportHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExportHistoryTable,
          ExportHistoryData,
          $$ExportHistoryTableFilterComposer,
          $$ExportHistoryTableOrderingComposer,
          $$ExportHistoryTableAnnotationComposer,
          $$ExportHistoryTableCreateCompanionBuilder,
          $$ExportHistoryTableUpdateCompanionBuilder,
          (ExportHistoryData, $$ExportHistoryTableReferences),
          ExportHistoryData,
          PrefetchHooks Function({bool draftId})
        > {
  $$ExportHistoryTableTableManager(_$AppDatabase db, $ExportHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExportHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExportHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExportHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExportHistoryCompanion(
                id: id,
                draftId: draftId,
                format: format,
                settingsJson: settingsJson,
                filePath: filePath,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String draftId,
                required String format,
                required String settingsJson,
                Value<String?> filePath = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExportHistoryCompanion.insert(
                id: id,
                draftId: draftId,
                format: format,
                settingsJson: settingsJson,
                filePath: filePath,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExportHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.draftId,
                                referencedTable: $$ExportHistoryTableReferences
                                    ._draftIdTable(db),
                                referencedColumn: $$ExportHistoryTableReferences
                                    ._draftIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ExportHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExportHistoryTable,
      ExportHistoryData,
      $$ExportHistoryTableFilterComposer,
      $$ExportHistoryTableOrderingComposer,
      $$ExportHistoryTableAnnotationComposer,
      $$ExportHistoryTableCreateCompanionBuilder,
      $$ExportHistoryTableUpdateCompanionBuilder,
      (ExportHistoryData, $$ExportHistoryTableReferences),
      ExportHistoryData,
      PrefetchHooks Function({bool draftId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$MeasurementProfilesTableTableManager get measurementProfiles =>
      $$MeasurementProfilesTableTableManager(_db, _db.measurementProfiles);
  $$PatternDraftsTableTableManager get patternDrafts =>
      $$PatternDraftsTableTableManager(_db, _db.patternDrafts);
  $$ProjectorCalibrationsTableTableManager get projectorCalibrations =>
      $$ProjectorCalibrationsTableTableManager(_db, _db.projectorCalibrations);
  $$ExportHistoryTableTableManager get exportHistory =>
      $$ExportHistoryTableTableManager(_db, _db.exportHistory);
}
