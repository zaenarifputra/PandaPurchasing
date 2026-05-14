// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StockItem _$StockItemFromJson(Map<String, dynamic> json) {
  return _StockItem.fromJson(json);
}

/// @nodoc
mixin _$StockItem {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get currentQuantity => throw _privateConstructorUsedError;
  int get minThreshold =>
      throw _privateConstructorUsedError; // untuk status kritis
  int get maxThreshold =>
      throw _privateConstructorUsedError; // untuk status aman
  StockUnit get unit => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;
  DateTime? get lastRestockDate => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $StockItemCopyWith<StockItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StockItemCopyWith<$Res> {
  factory $StockItemCopyWith(StockItem value, $Res Function(StockItem) then) =
      _$StockItemCopyWithImpl<$Res, StockItem>;
  @useResult
  $Res call(
      {String id,
      String name,
      int currentQuantity,
      int minThreshold,
      int maxThreshold,
      StockUnit unit,
      String? category,
      String? imageUrl,
      DateTime? lastRestockDate,
      DateTime? createdAt,
      DateTime? updatedAt});
}

/// @nodoc
class _$StockItemCopyWithImpl<$Res, $Val extends StockItem>
    implements $StockItemCopyWith<$Res> {
  _$StockItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? currentQuantity = null,
    Object? minThreshold = null,
    Object? maxThreshold = null,
    Object? unit = null,
    Object? category = freezed,
    Object? imageUrl = freezed,
    Object? lastRestockDate = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      currentQuantity: null == currentQuantity
          ? _value.currentQuantity
          : currentQuantity // ignore: cast_nullable_to_non_nullable
              as int,
      minThreshold: null == minThreshold
          ? _value.minThreshold
          : minThreshold // ignore: cast_nullable_to_non_nullable
              as int,
      maxThreshold: null == maxThreshold
          ? _value.maxThreshold
          : maxThreshold // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as StockUnit,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      lastRestockDate: freezed == lastRestockDate
          ? _value.lastRestockDate
          : lastRestockDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$StockItemImplCopyWith<$Res>
    implements $StockItemCopyWith<$Res> {
  factory _$$StockItemImplCopyWith(
          _$StockItemImpl value, $Res Function(_$StockItemImpl) then) =
      __$$StockItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      int currentQuantity,
      int minThreshold,
      int maxThreshold,
      StockUnit unit,
      String? category,
      String? imageUrl,
      DateTime? lastRestockDate,
      DateTime? createdAt,
      DateTime? updatedAt});
}

/// @nodoc
class __$$StockItemImplCopyWithImpl<$Res>
    extends _$StockItemCopyWithImpl<$Res, _$StockItemImpl>
    implements _$$StockItemImplCopyWith<$Res> {
  __$$StockItemImplCopyWithImpl(
      _$StockItemImpl _value, $Res Function(_$StockItemImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? currentQuantity = null,
    Object? minThreshold = null,
    Object? maxThreshold = null,
    Object? unit = null,
    Object? category = freezed,
    Object? imageUrl = freezed,
    Object? lastRestockDate = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_$StockItemImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      currentQuantity: null == currentQuantity
          ? _value.currentQuantity
          : currentQuantity // ignore: cast_nullable_to_non_nullable
              as int,
      minThreshold: null == minThreshold
          ? _value.minThreshold
          : minThreshold // ignore: cast_nullable_to_non_nullable
              as int,
      maxThreshold: null == maxThreshold
          ? _value.maxThreshold
          : maxThreshold // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as StockUnit,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      lastRestockDate: freezed == lastRestockDate
          ? _value.lastRestockDate
          : lastRestockDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$StockItemImpl implements _StockItem {
  const _$StockItemImpl(
      {required this.id,
      required this.name,
      required this.currentQuantity,
      required this.minThreshold,
      required this.maxThreshold,
      required this.unit,
      this.category,
      this.imageUrl,
      this.lastRestockDate,
      this.createdAt,
      this.updatedAt});

  factory _$StockItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$StockItemImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final int currentQuantity;
  @override
  final int minThreshold;
// untuk status kritis
  @override
  final int maxThreshold;
// untuk status aman
  @override
  final StockUnit unit;
  @override
  final String? category;
  @override
  final String? imageUrl;
  @override
  final DateTime? lastRestockDate;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'StockItem(id: $id, name: $name, currentQuantity: $currentQuantity, minThreshold: $minThreshold, maxThreshold: $maxThreshold, unit: $unit, category: $category, imageUrl: $imageUrl, lastRestockDate: $lastRestockDate, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StockItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.currentQuantity, currentQuantity) ||
                other.currentQuantity == currentQuantity) &&
            (identical(other.minThreshold, minThreshold) ||
                other.minThreshold == minThreshold) &&
            (identical(other.maxThreshold, maxThreshold) ||
                other.maxThreshold == maxThreshold) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.lastRestockDate, lastRestockDate) ||
                other.lastRestockDate == lastRestockDate) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      currentQuantity,
      minThreshold,
      maxThreshold,
      unit,
      category,
      imageUrl,
      lastRestockDate,
      createdAt,
      updatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$StockItemImplCopyWith<_$StockItemImpl> get copyWith =>
      __$$StockItemImplCopyWithImpl<_$StockItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StockItemImplToJson(
      this,
    );
  }
}

abstract class _StockItem implements StockItem {
  const factory _StockItem(
      {required final String id,
      required final String name,
      required final int currentQuantity,
      required final int minThreshold,
      required final int maxThreshold,
      required final StockUnit unit,
      final String? category,
      final String? imageUrl,
      final DateTime? lastRestockDate,
      final DateTime? createdAt,
      final DateTime? updatedAt}) = _$StockItemImpl;

  factory _StockItem.fromJson(Map<String, dynamic> json) =
      _$StockItemImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  int get currentQuantity;
  @override
  int get minThreshold;
  @override // untuk status kritis
  int get maxThreshold;
  @override // untuk status aman
  StockUnit get unit;
  @override
  String? get category;
  @override
  String? get imageUrl;
  @override
  DateTime? get lastRestockDate;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$StockItemImplCopyWith<_$StockItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RestockHistory _$RestockHistoryFromJson(Map<String, dynamic> json) {
  return _RestockHistory.fromJson(json);
}

/// @nodoc
mixin _$RestockHistory {
  String get id => throw _privateConstructorUsedError;
  String get stockItemId => throw _privateConstructorUsedError;
  String get stockItemName => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  StockUnit get unit => throw _privateConstructorUsedError;
  DateTime get restockDate => throw _privateConstructorUsedError;
  String get recordedBy => throw _privateConstructorUsedError; // user ID
  String get recordedByName => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  String? get supplier => throw _privateConstructorUsedError;
  int? get cost => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $RestockHistoryCopyWith<RestockHistory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RestockHistoryCopyWith<$Res> {
  factory $RestockHistoryCopyWith(
          RestockHistory value, $Res Function(RestockHistory) then) =
      _$RestockHistoryCopyWithImpl<$Res, RestockHistory>;
  @useResult
  $Res call(
      {String id,
      String stockItemId,
      String stockItemName,
      int quantity,
      StockUnit unit,
      DateTime restockDate,
      String recordedBy,
      String recordedByName,
      String? notes,
      String? supplier,
      int? cost});
}

/// @nodoc
class _$RestockHistoryCopyWithImpl<$Res, $Val extends RestockHistory>
    implements $RestockHistoryCopyWith<$Res> {
  _$RestockHistoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? stockItemId = null,
    Object? stockItemName = null,
    Object? quantity = null,
    Object? unit = null,
    Object? restockDate = null,
    Object? recordedBy = null,
    Object? recordedByName = null,
    Object? notes = freezed,
    Object? supplier = freezed,
    Object? cost = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemId: null == stockItemId
          ? _value.stockItemId
          : stockItemId // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemName: null == stockItemName
          ? _value.stockItemName
          : stockItemName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as StockUnit,
      restockDate: null == restockDate
          ? _value.restockDate
          : restockDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      recordedBy: null == recordedBy
          ? _value.recordedBy
          : recordedBy // ignore: cast_nullable_to_non_nullable
              as String,
      recordedByName: null == recordedByName
          ? _value.recordedByName
          : recordedByName // ignore: cast_nullable_to_non_nullable
              as String,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      supplier: freezed == supplier
          ? _value.supplier
          : supplier // ignore: cast_nullable_to_non_nullable
              as String?,
      cost: freezed == cost
          ? _value.cost
          : cost // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RestockHistoryImplCopyWith<$Res>
    implements $RestockHistoryCopyWith<$Res> {
  factory _$$RestockHistoryImplCopyWith(_$RestockHistoryImpl value,
          $Res Function(_$RestockHistoryImpl) then) =
      __$$RestockHistoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String stockItemId,
      String stockItemName,
      int quantity,
      StockUnit unit,
      DateTime restockDate,
      String recordedBy,
      String recordedByName,
      String? notes,
      String? supplier,
      int? cost});
}

/// @nodoc
class __$$RestockHistoryImplCopyWithImpl<$Res>
    extends _$RestockHistoryCopyWithImpl<$Res, _$RestockHistoryImpl>
    implements _$$RestockHistoryImplCopyWith<$Res> {
  __$$RestockHistoryImplCopyWithImpl(
      _$RestockHistoryImpl _value, $Res Function(_$RestockHistoryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? stockItemId = null,
    Object? stockItemName = null,
    Object? quantity = null,
    Object? unit = null,
    Object? restockDate = null,
    Object? recordedBy = null,
    Object? recordedByName = null,
    Object? notes = freezed,
    Object? supplier = freezed,
    Object? cost = freezed,
  }) {
    return _then(_$RestockHistoryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemId: null == stockItemId
          ? _value.stockItemId
          : stockItemId // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemName: null == stockItemName
          ? _value.stockItemName
          : stockItemName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as StockUnit,
      restockDate: null == restockDate
          ? _value.restockDate
          : restockDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      recordedBy: null == recordedBy
          ? _value.recordedBy
          : recordedBy // ignore: cast_nullable_to_non_nullable
              as String,
      recordedByName: null == recordedByName
          ? _value.recordedByName
          : recordedByName // ignore: cast_nullable_to_non_nullable
              as String,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      supplier: freezed == supplier
          ? _value.supplier
          : supplier // ignore: cast_nullable_to_non_nullable
              as String?,
      cost: freezed == cost
          ? _value.cost
          : cost // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RestockHistoryImpl implements _RestockHistory {
  const _$RestockHistoryImpl(
      {required this.id,
      required this.stockItemId,
      required this.stockItemName,
      required this.quantity,
      required this.unit,
      required this.restockDate,
      required this.recordedBy,
      required this.recordedByName,
      this.notes,
      this.supplier,
      this.cost});

  factory _$RestockHistoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$RestockHistoryImplFromJson(json);

  @override
  final String id;
  @override
  final String stockItemId;
  @override
  final String stockItemName;
  @override
  final int quantity;
  @override
  final StockUnit unit;
  @override
  final DateTime restockDate;
  @override
  final String recordedBy;
// user ID
  @override
  final String recordedByName;
  @override
  final String? notes;
  @override
  final String? supplier;
  @override
  final int? cost;

  @override
  String toString() {
    return 'RestockHistory(id: $id, stockItemId: $stockItemId, stockItemName: $stockItemName, quantity: $quantity, unit: $unit, restockDate: $restockDate, recordedBy: $recordedBy, recordedByName: $recordedByName, notes: $notes, supplier: $supplier, cost: $cost)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RestockHistoryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.stockItemId, stockItemId) ||
                other.stockItemId == stockItemId) &&
            (identical(other.stockItemName, stockItemName) ||
                other.stockItemName == stockItemName) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.restockDate, restockDate) ||
                other.restockDate == restockDate) &&
            (identical(other.recordedBy, recordedBy) ||
                other.recordedBy == recordedBy) &&
            (identical(other.recordedByName, recordedByName) ||
                other.recordedByName == recordedByName) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.supplier, supplier) ||
                other.supplier == supplier) &&
            (identical(other.cost, cost) || other.cost == cost));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      stockItemId,
      stockItemName,
      quantity,
      unit,
      restockDate,
      recordedBy,
      recordedByName,
      notes,
      supplier,
      cost);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RestockHistoryImplCopyWith<_$RestockHistoryImpl> get copyWith =>
      __$$RestockHistoryImplCopyWithImpl<_$RestockHistoryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RestockHistoryImplToJson(
      this,
    );
  }
}

abstract class _RestockHistory implements RestockHistory {
  const factory _RestockHistory(
      {required final String id,
      required final String stockItemId,
      required final String stockItemName,
      required final int quantity,
      required final StockUnit unit,
      required final DateTime restockDate,
      required final String recordedBy,
      required final String recordedByName,
      final String? notes,
      final String? supplier,
      final int? cost}) = _$RestockHistoryImpl;

  factory _RestockHistory.fromJson(Map<String, dynamic> json) =
      _$RestockHistoryImpl.fromJson;

  @override
  String get id;
  @override
  String get stockItemId;
  @override
  String get stockItemName;
  @override
  int get quantity;
  @override
  StockUnit get unit;
  @override
  DateTime get restockDate;
  @override
  String get recordedBy;
  @override // user ID
  String get recordedByName;
  @override
  String? get notes;
  @override
  String? get supplier;
  @override
  int? get cost;
  @override
  @JsonKey(ignore: true)
  _$$RestockHistoryImplCopyWith<_$RestockHistoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DamagedStock _$DamagedStockFromJson(Map<String, dynamic> json) {
  return _DamagedStock.fromJson(json);
}

/// @nodoc
mixin _$DamagedStock {
  String get id => throw _privateConstructorUsedError;
  String get stockItemId => throw _privateConstructorUsedError;
  String get stockItemName => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  StockUnit get unit => throw _privateConstructorUsedError;
  DamageCategory get category => throw _privateConstructorUsedError;
  DateTime get reportDate => throw _privateConstructorUsedError;
  String get reportedBy => throw _privateConstructorUsedError; // user ID
  String get reportedByName => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DamagedStockCopyWith<DamagedStock> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DamagedStockCopyWith<$Res> {
  factory $DamagedStockCopyWith(
          DamagedStock value, $Res Function(DamagedStock) then) =
      _$DamagedStockCopyWithImpl<$Res, DamagedStock>;
  @useResult
  $Res call(
      {String id,
      String stockItemId,
      String stockItemName,
      int quantity,
      StockUnit unit,
      DamageCategory category,
      DateTime reportDate,
      String reportedBy,
      String reportedByName,
      String? notes,
      String? imageUrl});
}

/// @nodoc
class _$DamagedStockCopyWithImpl<$Res, $Val extends DamagedStock>
    implements $DamagedStockCopyWith<$Res> {
  _$DamagedStockCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? stockItemId = null,
    Object? stockItemName = null,
    Object? quantity = null,
    Object? unit = null,
    Object? category = null,
    Object? reportDate = null,
    Object? reportedBy = null,
    Object? reportedByName = null,
    Object? notes = freezed,
    Object? imageUrl = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemId: null == stockItemId
          ? _value.stockItemId
          : stockItemId // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemName: null == stockItemName
          ? _value.stockItemName
          : stockItemName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as StockUnit,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as DamageCategory,
      reportDate: null == reportDate
          ? _value.reportDate
          : reportDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      reportedBy: null == reportedBy
          ? _value.reportedBy
          : reportedBy // ignore: cast_nullable_to_non_nullable
              as String,
      reportedByName: null == reportedByName
          ? _value.reportedByName
          : reportedByName // ignore: cast_nullable_to_non_nullable
              as String,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DamagedStockImplCopyWith<$Res>
    implements $DamagedStockCopyWith<$Res> {
  factory _$$DamagedStockImplCopyWith(
          _$DamagedStockImpl value, $Res Function(_$DamagedStockImpl) then) =
      __$$DamagedStockImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String stockItemId,
      String stockItemName,
      int quantity,
      StockUnit unit,
      DamageCategory category,
      DateTime reportDate,
      String reportedBy,
      String reportedByName,
      String? notes,
      String? imageUrl});
}

/// @nodoc
class __$$DamagedStockImplCopyWithImpl<$Res>
    extends _$DamagedStockCopyWithImpl<$Res, _$DamagedStockImpl>
    implements _$$DamagedStockImplCopyWith<$Res> {
  __$$DamagedStockImplCopyWithImpl(
      _$DamagedStockImpl _value, $Res Function(_$DamagedStockImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? stockItemId = null,
    Object? stockItemName = null,
    Object? quantity = null,
    Object? unit = null,
    Object? category = null,
    Object? reportDate = null,
    Object? reportedBy = null,
    Object? reportedByName = null,
    Object? notes = freezed,
    Object? imageUrl = freezed,
  }) {
    return _then(_$DamagedStockImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemId: null == stockItemId
          ? _value.stockItemId
          : stockItemId // ignore: cast_nullable_to_non_nullable
              as String,
      stockItemName: null == stockItemName
          ? _value.stockItemName
          : stockItemName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as StockUnit,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as DamageCategory,
      reportDate: null == reportDate
          ? _value.reportDate
          : reportDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      reportedBy: null == reportedBy
          ? _value.reportedBy
          : reportedBy // ignore: cast_nullable_to_non_nullable
              as String,
      reportedByName: null == reportedByName
          ? _value.reportedByName
          : reportedByName // ignore: cast_nullable_to_non_nullable
              as String,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DamagedStockImpl implements _DamagedStock {
  const _$DamagedStockImpl(
      {required this.id,
      required this.stockItemId,
      required this.stockItemName,
      required this.quantity,
      required this.unit,
      required this.category,
      required this.reportDate,
      required this.reportedBy,
      required this.reportedByName,
      this.notes,
      this.imageUrl});

  factory _$DamagedStockImpl.fromJson(Map<String, dynamic> json) =>
      _$$DamagedStockImplFromJson(json);

  @override
  final String id;
  @override
  final String stockItemId;
  @override
  final String stockItemName;
  @override
  final int quantity;
  @override
  final StockUnit unit;
  @override
  final DamageCategory category;
  @override
  final DateTime reportDate;
  @override
  final String reportedBy;
// user ID
  @override
  final String reportedByName;
  @override
  final String? notes;
  @override
  final String? imageUrl;

  @override
  String toString() {
    return 'DamagedStock(id: $id, stockItemId: $stockItemId, stockItemName: $stockItemName, quantity: $quantity, unit: $unit, category: $category, reportDate: $reportDate, reportedBy: $reportedBy, reportedByName: $reportedByName, notes: $notes, imageUrl: $imageUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DamagedStockImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.stockItemId, stockItemId) ||
                other.stockItemId == stockItemId) &&
            (identical(other.stockItemName, stockItemName) ||
                other.stockItemName == stockItemName) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.reportDate, reportDate) ||
                other.reportDate == reportDate) &&
            (identical(other.reportedBy, reportedBy) ||
                other.reportedBy == reportedBy) &&
            (identical(other.reportedByName, reportedByName) ||
                other.reportedByName == reportedByName) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      stockItemId,
      stockItemName,
      quantity,
      unit,
      category,
      reportDate,
      reportedBy,
      reportedByName,
      notes,
      imageUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DamagedStockImplCopyWith<_$DamagedStockImpl> get copyWith =>
      __$$DamagedStockImplCopyWithImpl<_$DamagedStockImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DamagedStockImplToJson(
      this,
    );
  }
}

abstract class _DamagedStock implements DamagedStock {
  const factory _DamagedStock(
      {required final String id,
      required final String stockItemId,
      required final String stockItemName,
      required final int quantity,
      required final StockUnit unit,
      required final DamageCategory category,
      required final DateTime reportDate,
      required final String reportedBy,
      required final String reportedByName,
      final String? notes,
      final String? imageUrl}) = _$DamagedStockImpl;

  factory _DamagedStock.fromJson(Map<String, dynamic> json) =
      _$DamagedStockImpl.fromJson;

  @override
  String get id;
  @override
  String get stockItemId;
  @override
  String get stockItemName;
  @override
  int get quantity;
  @override
  StockUnit get unit;
  @override
  DamageCategory get category;
  @override
  DateTime get reportDate;
  @override
  String get reportedBy;
  @override // user ID
  String get reportedByName;
  @override
  String? get notes;
  @override
  String? get imageUrl;
  @override
  @JsonKey(ignore: true)
  _$$DamagedStockImplCopyWith<_$DamagedStockImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
