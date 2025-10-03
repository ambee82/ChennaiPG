import 'package:hive/hive.dart';

part 'favorite_model_hive.g.dart';

@HiveType(typeId: 1)
class FavoriteModelHive extends HiveObject {
  @HiveField(0)
  int propertyId;

  @HiveField(1)
  String propertyName;

  @HiveField(2)
  String area;

  @HiveField(3)
  String rent;

  @HiveField(4)
  String rating;

  @HiveField(5)
  String image;

  @HiveField(6)
  String shareLink;

  @HiveField(7)
  List<String>? roomCategory;

  FavoriteModelHive({
    required this.propertyId,
    required this.propertyName,
    required this.area,
    required this.rent,
    required this.rating,
    required this.image,
    required this.shareLink,
    this.roomCategory,
  });
}
