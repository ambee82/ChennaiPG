class MyplansList {
    MyplansList({
        required this.plans,
    });

    final List<Plan> plans;

    factory MyplansList.fromJson(Map<String, dynamic> json){ 
        return MyplansList(
            plans: json["plans"] == null ? [] : List<Plan>.from(json["plans"]!.map((x) => Plan.fromJson(x))),
        );
    }

    Map<String, dynamic> toJson() => {
        "plans": plans.map((x) => x.toJson()).toList(),
    };

}

class Plan {
    Plan({
        required this.id,
        required this.name,
        required this.description,
        required this.price,
        required this.image,
        required this.colorCode,
        required this.duration,
        required this.durationType,
        required this.isActive,
        required this.features,
        required this.disabled,
       required this.featuresImage,
    });

    final int? id;
    final String? name;
    final String? description;
    final String? price;
    final String? image;
    final String? colorCode;
    final int? duration;
    final String? durationType;
    final int? isActive;
    final List<String> features;
    final bool? disabled;
   List<FeaturesImage1> featuresImage;
    factory Plan.fromJson(Map<String, dynamic> json){ 
        return Plan(
            id: json["id"],
            name: json["name"],
            description: json["description"],
            price: json["price"],
            image: json["image"],
            colorCode: json["color_code"],
            duration: json["duration"],
            durationType: json["duration_type"],
            isActive: json["is_active"],
            features: json["features"] == null ? [] : List<String>.from(json["features"]!.map((x) => x)),
            disabled: json["disabled"],
             featuresImage: json['feature_image'] != null
          ? List<FeaturesImage1>.from(
              json['feature_image'].map((x) => FeaturesImage1.fromJson(x)))
          : [],
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "price": price,
        "image": image,
        "color_code": colorCode,
        "duration": duration,
        "duration_type": durationType,
        "is_active": isActive,
        "features": features.map((x) => x).toList(),
        "disabled": disabled,
        "feature_image": featuresImage
    };

}
class FeaturesImage1 {
  String? image;
  String? text;

  FeaturesImage1({this.image, this.text});

  FeaturesImage1.fromJson(Map<String, dynamic> json) {
    image = json['image'];
    text = json['text'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['image'] = this.image;
    data['text'] = this.text;
    return data;
  }
}
