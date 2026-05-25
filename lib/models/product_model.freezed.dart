// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProductCategory _$ProductCategoryFromJson(Map<String, dynamic> json) {
  return _ProductCategory.fromJson(json);
}

/// @nodoc
mixin _$ProductCategory {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  List<Product> get products => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ProductCategoryCopyWith<ProductCategory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProductCategoryCopyWith<$Res> {
  factory $ProductCategoryCopyWith(
    ProductCategory value,
    $Res Function(ProductCategory) then,
  ) = _$ProductCategoryCopyWithImpl<$Res, ProductCategory>;
  @useResult
  $Res call({String id, String name, List<Product> products});
}

/// @nodoc
class _$ProductCategoryCopyWithImpl<$Res, $Val extends ProductCategory>
    implements $ProductCategoryCopyWith<$Res> {
  _$ProductCategoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null, Object? name = null, Object? products = null}) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            name:
                null == name
                    ? _value.name
                    : name // ignore: cast_nullable_to_non_nullable
                        as String,
            products:
                null == products
                    ? _value.products
                    : products // ignore: cast_nullable_to_non_nullable
                        as List<Product>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ProductCategoryImplCopyWith<$Res>
    implements $ProductCategoryCopyWith<$Res> {
  factory _$$ProductCategoryImplCopyWith(
    _$ProductCategoryImpl value,
    $Res Function(_$ProductCategoryImpl) then,
  ) = __$$ProductCategoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String name, List<Product> products});
}

/// @nodoc
class __$$ProductCategoryImplCopyWithImpl<$Res>
    extends _$ProductCategoryCopyWithImpl<$Res, _$ProductCategoryImpl>
    implements _$$ProductCategoryImplCopyWith<$Res> {
  __$$ProductCategoryImplCopyWithImpl(
    _$ProductCategoryImpl _value,
    $Res Function(_$ProductCategoryImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null, Object? name = null, Object? products = null}) {
    return _then(
      _$ProductCategoryImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        name:
            null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                    as String,
        products:
            null == products
                ? _value._products
                : products // ignore: cast_nullable_to_non_nullable
                    as List<Product>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ProductCategoryImpl implements _ProductCategory {
  const _$ProductCategoryImpl({
    required this.id,
    required this.name,
    final List<Product> products = const [],
  }) : _products = products;

  factory _$ProductCategoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProductCategoryImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  final List<Product> _products;
  @override
  @JsonKey()
  List<Product> get products {
    if (_products is EqualUnmodifiableListView) return _products;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_products);
  }

  @override
  String toString() {
    return 'ProductCategory(id: $id, name: $name, products: $products)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProductCategoryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality().equals(other._products, _products));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    const DeepCollectionEquality().hash(_products),
  );

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProductCategoryImplCopyWith<_$ProductCategoryImpl> get copyWith =>
      __$$ProductCategoryImplCopyWithImpl<_$ProductCategoryImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProductCategoryImplToJson(this);
  }
}

abstract class _ProductCategory implements ProductCategory {
  const factory _ProductCategory({
    required final String id,
    required final String name,
    final List<Product> products,
  }) = _$ProductCategoryImpl;

  factory _ProductCategory.fromJson(Map<String, dynamic> json) =
      _$ProductCategoryImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  List<Product> get products;
  @override
  @JsonKey(ignore: true)
  _$$ProductCategoryImplCopyWith<_$ProductCategoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Product _$ProductFromJson(Map<String, dynamic> json) {
  return _Product.fromJson(json);
}

/// @nodoc
mixin _$Product {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get categoryId => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  String get description =>
      throw _privateConstructorUsedError; // e.g., "Isi 4 pcs"
  int get price => throw _privateConstructorUsedError; // dalam Rupiah (int)
  int get portionSize => throw _privateConstructorUsedError;
  String get stockUnit => throw _privateConstructorUsedError;
  String get stockCategory => throw _privateConstructorUsedError;
  bool get isAvailable => throw _privateConstructorUsedError;
  bool get isMix =>
      throw _privateConstructorUsedError; // true jika bisa pilih bahan
  List<String> get availableBahan =>
      throw _privateConstructorUsedError; // untuk mix products
  String? get imageUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ProductCopyWith<Product> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProductCopyWith<$Res> {
  factory $ProductCopyWith(Product value, $Res Function(Product) then) =
      _$ProductCopyWithImpl<$Res, Product>;
  @useResult
  $Res call({
    String id,
    String name,
    String categoryId,
    String categoryName,
    String description,
    int price,
    int portionSize,
    String stockUnit,
    String stockCategory,
    bool isAvailable,
    bool isMix,
    List<String> availableBahan,
    String? imageUrl,
  });
}

/// @nodoc
class _$ProductCopyWithImpl<$Res, $Val extends Product>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? description = null,
    Object? price = null,
    Object? portionSize = null,
    Object? stockUnit = null,
    Object? stockCategory = null,
    Object? isAvailable = null,
    Object? isMix = null,
    Object? availableBahan = null,
    Object? imageUrl = freezed,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            name:
                null == name
                    ? _value.name
                    : name // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryId:
                null == categoryId
                    ? _value.categoryId
                    : categoryId // ignore: cast_nullable_to_non_nullable
                        as String,
            categoryName:
                null == categoryName
                    ? _value.categoryName
                    : categoryName // ignore: cast_nullable_to_non_nullable
                        as String,
            description:
                null == description
                    ? _value.description
                    : description // ignore: cast_nullable_to_non_nullable
                        as String,
            price:
                null == price
                    ? _value.price
                    : price // ignore: cast_nullable_to_non_nullable
                        as int,
            portionSize:
                null == portionSize
                    ? _value.portionSize
                    : portionSize // ignore: cast_nullable_to_non_nullable
                        as int,
            stockUnit:
                null == stockUnit
                    ? _value.stockUnit
                    : stockUnit // ignore: cast_nullable_to_non_nullable
                        as String,
            stockCategory:
                null == stockCategory
                    ? _value.stockCategory
                    : stockCategory // ignore: cast_nullable_to_non_nullable
                        as String,
            isAvailable:
                null == isAvailable
                    ? _value.isAvailable
                    : isAvailable // ignore: cast_nullable_to_non_nullable
                        as bool,
            isMix:
                null == isMix
                    ? _value.isMix
                    : isMix // ignore: cast_nullable_to_non_nullable
                        as bool,
            availableBahan:
                null == availableBahan
                    ? _value.availableBahan
                    : availableBahan // ignore: cast_nullable_to_non_nullable
                        as List<String>,
            imageUrl:
                freezed == imageUrl
                    ? _value.imageUrl
                    : imageUrl // ignore: cast_nullable_to_non_nullable
                        as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ProductImplCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$$ProductImplCopyWith(
    _$ProductImpl value,
    $Res Function(_$ProductImpl) then,
  ) = __$$ProductImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String categoryId,
    String categoryName,
    String description,
    int price,
    int portionSize,
    String stockUnit,
    String stockCategory,
    bool isAvailable,
    bool isMix,
    List<String> availableBahan,
    String? imageUrl,
  });
}

/// @nodoc
class __$$ProductImplCopyWithImpl<$Res>
    extends _$ProductCopyWithImpl<$Res, _$ProductImpl>
    implements _$$ProductImplCopyWith<$Res> {
  __$$ProductImplCopyWithImpl(
    _$ProductImpl _value,
    $Res Function(_$ProductImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? description = null,
    Object? price = null,
    Object? portionSize = null,
    Object? stockUnit = null,
    Object? stockCategory = null,
    Object? isAvailable = null,
    Object? isMix = null,
    Object? availableBahan = null,
    Object? imageUrl = freezed,
  }) {
    return _then(
      _$ProductImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        name:
            null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryId:
            null == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                    as String,
        categoryName:
            null == categoryName
                ? _value.categoryName
                : categoryName // ignore: cast_nullable_to_non_nullable
                    as String,
        description:
            null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                    as String,
        price:
            null == price
                ? _value.price
                : price // ignore: cast_nullable_to_non_nullable
                    as int,
        portionSize:
            null == portionSize
                ? _value.portionSize
                : portionSize // ignore: cast_nullable_to_non_nullable
                    as int,
        stockUnit:
            null == stockUnit
                ? _value.stockUnit
                : stockUnit // ignore: cast_nullable_to_non_nullable
                    as String,
        stockCategory:
            null == stockCategory
                ? _value.stockCategory
                : stockCategory // ignore: cast_nullable_to_non_nullable
                    as String,
        isAvailable:
            null == isAvailable
                ? _value.isAvailable
                : isAvailable // ignore: cast_nullable_to_non_nullable
                    as bool,
        isMix:
            null == isMix
                ? _value.isMix
                : isMix // ignore: cast_nullable_to_non_nullable
                    as bool,
        availableBahan:
            null == availableBahan
                ? _value._availableBahan
                : availableBahan // ignore: cast_nullable_to_non_nullable
                    as List<String>,
        imageUrl:
            freezed == imageUrl
                ? _value.imageUrl
                : imageUrl // ignore: cast_nullable_to_non_nullable
                    as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ProductImpl implements _Product {
  const _$ProductImpl({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.description,
    required this.price,
    this.portionSize = 1,
    this.stockUnit = 'porsi',
    this.stockCategory = 'Dimsum',
    this.isAvailable = true,
    this.isMix = false,
    final List<String> availableBahan = const [],
    this.imageUrl,
  }) : _availableBahan = availableBahan;

  factory _$ProductImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProductImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String categoryId;
  @override
  final String categoryName;
  @override
  final String description;
  // e.g., "Isi 4 pcs"
  @override
  final int price;
  // dalam Rupiah (int)
  @override
  @JsonKey()
  final int portionSize;
  @override
  @JsonKey()
  final String stockUnit;
  @override
  @JsonKey()
  final String stockCategory;
  @override
  @JsonKey()
  final bool isAvailable;
  @override
  @JsonKey()
  final bool isMix;
  // true jika bisa pilih bahan
  final List<String> _availableBahan;
  // true jika bisa pilih bahan
  @override
  @JsonKey()
  List<String> get availableBahan {
    if (_availableBahan is EqualUnmodifiableListView) return _availableBahan;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableBahan);
  }

  // untuk mix products
  @override
  final String? imageUrl;

  @override
  String toString() {
    return 'Product(id: $id, name: $name, categoryId: $categoryId, categoryName: $categoryName, description: $description, price: $price, portionSize: $portionSize, stockUnit: $stockUnit, stockCategory: $stockCategory, isAvailable: $isAvailable, isMix: $isMix, availableBahan: $availableBahan, imageUrl: $imageUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProductImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.portionSize, portionSize) ||
                other.portionSize == portionSize) &&
            (identical(other.stockUnit, stockUnit) ||
                other.stockUnit == stockUnit) &&
            (identical(other.stockCategory, stockCategory) ||
                other.stockCategory == stockCategory) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(other.isMix, isMix) || other.isMix == isMix) &&
            const DeepCollectionEquality().equals(
              other._availableBahan,
              _availableBahan,
            ) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    categoryId,
    categoryName,
    description,
    price,
    portionSize,
    stockUnit,
    stockCategory,
    isAvailable,
    isMix,
    const DeepCollectionEquality().hash(_availableBahan),
    imageUrl,
  );

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProductImplCopyWith<_$ProductImpl> get copyWith =>
      __$$ProductImplCopyWithImpl<_$ProductImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProductImplToJson(this);
  }
}

abstract class _Product implements Product {
  const factory _Product({
    required final String id,
    required final String name,
    required final String categoryId,
    required final String categoryName,
    required final String description,
    required final int price,
    final int portionSize,
    final String stockUnit,
    final String stockCategory,
    final bool isAvailable,
    final bool isMix,
    final List<String> availableBahan,
    final String? imageUrl,
  }) = _$ProductImpl;

  factory _Product.fromJson(Map<String, dynamic> json) = _$ProductImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get categoryId;
  @override
  String get categoryName;
  @override
  String get description;
  @override // e.g., "Isi 4 pcs"
  int get price;
  @override // dalam Rupiah (int)
  int get portionSize;
  @override
  String get stockUnit;
  @override
  String get stockCategory;
  @override
  bool get isAvailable;
  @override
  bool get isMix;
  @override // true jika bisa pilih bahan
  List<String> get availableBahan;
  @override // untuk mix products
  String? get imageUrl;
  @override
  @JsonKey(ignore: true)
  _$$ProductImplCopyWith<_$ProductImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
