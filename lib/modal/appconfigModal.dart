class AppConfig {
  final String status;
  final int statusCode;
  final String message;
  final AppConfigData data;

  AppConfig({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      status: json['status'] ?? '',
      statusCode: json['statuscode'] ?? 0,
      message: json['message'] ?? '',
      data: AppConfigData.fromJson(json['data'] ?? {}),
    );
  }
}

class AppConfigData {
  final List<Role> roles;
  final List<GovernmentProof> governmentProof;
  final List<Bannersp> splash;
  final CmsPages? cmsPages;
  final List<SubscriptionPlan> subscriptionPlan;
  // final List<Faq> faq;
  // final List<FaqCategory> faqCategories;
  // final List<Blog> blog;
  // final List<Bannersp> bannersp;
  final PropertyType? propertyType;
  final List<Amenity> amenities;
  final List<BHK> bhk;
  final List<Furnishing> furnishing;
  final List<PropertyAge> propertyAge;
  final List<Availability> availability;
  final List<TenantType> tenantType;
  final List<Testimonials> testimonials;
  final List<TenantType> prefferedgender;
  final List<TenantType> roomCategory; //foodProvided
  final List<TenantType> foodProvided;

  AppConfigData(
      {required this.roles,
      required this.governmentProof,
      required this.splash,
      required this.cmsPages,
      required this.subscriptionPlan,
      // required this.faq,
      // required this.faqCategories,
      // required this.blog,
      // required this.bannersp,
      required this.propertyType,
      required this.amenities,
      required this.bhk,
      required this.furnishing,
      required this.propertyAge,
      required this.availability,
      required this.tenantType,
      required this.testimonials,
      required this.prefferedgender,
      required this.roomCategory,
      required this.foodProvided});

  factory AppConfigData.fromJson(Map<String, dynamic> json) {
    return AppConfigData(
      roles: (json['roles'] as List<dynamic>? ?? [])
          .map((e) => Role.fromJson(e as Map<String, dynamic>))
          .toList(),
      governmentProof: (json['governmentproof'] as List<dynamic>? ?? [])
          .map((e) => GovernmentProof.fromJson(e as Map<String, dynamic>))
          .toList(),
      splash: json["splash"] == null
          ? []
          : List<Bannersp>.from(
              json["splash"]!.map((x) => Bannersp.fromJson(x))),

      prefferedgender: (json['prefferedgender'] as List<dynamic>? ?? [])
          .map((e) => TenantType.fromJson(e as Map<String, dynamic>))
          .toList(),
      roomCategory: (json['roomCategory'] as List<dynamic>? ?? [])
          .map((e) => TenantType.fromJson(e as Map<String, dynamic>))
          .toList(),
      foodProvided: (json['foodProvided'] as List<dynamic>? ?? [])
          .map((e) => TenantType.fromJson(e as Map<String, dynamic>))
          .toList(),

      cmsPages:
          json["cmsPages"] == null ? null : CmsPages.fromJson(json["cmsPages"]),

      subscriptionPlan: (json['subscriptionPlan'] as List<dynamic>? ?? [])
          .map((e) => SubscriptionPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      // faq: (json['faqs'] as List<dynamic>? ?? [])
      //     .map((e) => Faq.fromJson(e as Map<String, dynamic>))
      //     .toList(),
      // faqCategories: (json['faqCategoriesWithFaqs'] as List<dynamic>? ?? [])
      //     .map((e) => FaqCategory.fromJson(e as Map<String, dynamic>))
      //     .toList(),
      // blog: (json['blog'] as List<dynamic>? ?? [])
      //     .map((e) => Blog.fromJson(e as Map<String, dynamic>))
      //     .toList(),
      // bannersp: (json['bannersp'] as List<dynamic>? ?? [])
      //     .map((e) => Bannersp.fromJson(e as Map<String, dynamic>))
      //     .toList(),
      propertyType: json["propertyType"] == null
          ? null
          : PropertyType.fromJson(json["propertyType"]),

      amenities: (json['amenities'] as List<dynamic>? ?? [])
          .map((e) => Amenity.fromJson(e as Map<String, dynamic>))
          .toList(),
      bhk: (json['bhk'] as List<dynamic>? ?? [])
          .map((e) => BHK.fromJson(e as Map<String, dynamic>))
          .toList(),
      furnishing: (json['furnishing'] as List<dynamic>? ?? [])
          .map((e) => Furnishing.fromJson(e as Map<String, dynamic>))
          .toList(),
      propertyAge: (json['propertyAge'] as List<dynamic>? ?? [])
          .map((e) => PropertyAge.fromJson(e as Map<String, dynamic>))
          .toList(),
      availability: (json['availability'] as List<dynamic>? ?? [])
          .map((e) => Availability.fromJson(e as Map<String, dynamic>))
          .toList(),
      tenantType: (json['tenantType'] as List<dynamic>? ?? [])
          .map((e) => TenantType.fromJson(e as Map<String, dynamic>))
          .toList(),
      testimonials: json["testimonials"] == null
          ? []
          : List<Testimonials>.from(
              json["testimonials"]!.map((x) => Testimonials.fromJson(x))),
    );
  }
}

class PropertyType {
  PropertyType({
    required this.home,
    required this.commercial,
  });

  final List<Commercial> home;
  final List<Commercial> commercial;

  factory PropertyType.fromJson(Map<String, dynamic> json) {
    return PropertyType(
      home: json["home"] == null
          ? []
          : List<Commercial>.from(
              json["home"]!.map((x) => Commercial.fromJson(x))),
      commercial: json["commercial"] == null
          ? []
          : List<Commercial>.from(
              json["commercial"]!.map((x) => Commercial.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "home": home.map((x) => x.toJson()).toList(),
        "commercial": commercial.map((x) => x.toJson()).toList(),
      };
}

class Commercial {
  Commercial({
    required this.id,
    required this.category,
    required this.type,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String? category;
  final String? type;
  final int? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Commercial.fromJson(Map<String, dynamic> json) {
    return Commercial(
      id: json["id"],
      category: json["category"],
      type: json["type"],
      isActive: json["is_active"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "category": category,
        "type": type,
        "is_active": isActive,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}

class Role {
  final int id;
  final String name;

  Role({
    required this.id,
    required this.name,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class GovernmentProof {
  final int id;
  final String name;

  GovernmentProof({
    required this.id,
    required this.name,
  });

  factory GovernmentProof.fromJson(Map<String, dynamic> json) {
    return GovernmentProof(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class Testimonials {
  Testimonials({
    required this.firstName,
    required this.lastName,
    required this.profileImages,
    required this.content,
    required this.icon,
  });

  final String? firstName;
  final String? lastName;
  final String? profileImages;
  final String? content;
  final String? icon;

  factory Testimonials.fromJson(Map<String, dynamic> json) {
    return Testimonials(
      firstName: json["first_name"],
      lastName: json["last_name"],
      profileImages: json["profile_images"],
      content: json["content"],
      icon: json["icon"],
    );
  }

  Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
        "profile_images": profileImages,
        "content": content,
        "icon": icon,
      };
}

class Splash {
  final int id;
  final String image;
  final String text;
  final String subtext;
  final String video;

  Splash({
    required this.id,
    required this.image,
    required this.text,
    required this.subtext,
    required this.video,
  });

  factory Splash.fromJson(Map<String, dynamic> json) {
    return Splash(
      id: json['id'] ?? 0,
      image: json['image'] ?? '',
      text: json['text'] ?? '',
      subtext: json['subtext'] ?? '',
      video: json['video'] ?? "video error",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'text': text,
      'subtext': subtext,
      'video': video,
    };
  }
}

// Define other model classes similarly for CmsPages, SubscriptionPlan, FaqCategoriesWithFaqs, Blog, Bannersp, PropertyType, Amenity, BHK, Furnishing, PropertyAge, Availability, and TenantType.
class CmsPages {
  CmsPages({
    required this.aboutUs,
    required this.privacyPolicy,
    required this.termsAndConditions,
    required this.faq,
    required this.splash,
    required this.splashtwo,
    required this.splashthree,
    required this.propertyInfo,
    required this.verificationInfo,
    required this.addAcceptanceCodeModalPopup,
    required this.addaccountregisteredpopup,
    required this.addaddressscreennote,
    required this.addenrollmentinfo,
    required this.addenrollmentownerinitiatepopup,
    required this.addenrollmentremainderpopup,
    required this.addEnrollmentSentPopup,
    required this.addenrollnowmodalpopup,
    required this.addloginoptioninfo,
    required this.addpropertyeditpopup,
    required this.addpropertypopup,
    required this.addratingmodalpopup,
    required this.addratingsinfo,
    required this.addratingsuccesspopup,
    required this.addregisteredaccountnote,
    required this.addsubscriptioninfo,
    required this.addVerificationAcceptedModalPopup,
    required this.helpAndSupport,
    required this.contactUs,
    required this.howitworks
  });

  final String? aboutUs;
  final String? privacyPolicy;
  final String? termsAndConditions;
  final String? faq;
  final String? splash;
  final String? splashtwo;
  final String? splashthree;
  final String? propertyInfo;
  final String? verificationInfo;
  final String? addAcceptanceCodeModalPopup;
  final String? addaccountregisteredpopup;
  final String? addaddressscreennote;
  final String? addenrollmentinfo;
  final String? addenrollmentownerinitiatepopup;
  final String? addenrollmentremainderpopup;
  final String? addEnrollmentSentPopup;
  final String? addenrollnowmodalpopup;
  final String? addloginoptioninfo;
  final String? addpropertyeditpopup;
  final String? addpropertypopup;
  final String? addratingmodalpopup;
  final String? addratingsinfo;
  final String? addratingsuccesspopup;
  final String? addregisteredaccountnote;
  final String? addsubscriptioninfo;
  final String? addVerificationAcceptedModalPopup;
  final String? helpAndSupport;
  final String? contactUs;
  final String? howitworks;

  factory CmsPages.fromJson(Map<String, dynamic> json) {
    return CmsPages(
      aboutUs: json["about-us"],
      privacyPolicy: json["privacy-policy"],
      termsAndConditions: json["terms-and-conditions"],
      faq: json["faq"],
      splash: json["splash"],
      splashtwo: json["splashtwo"],
      splashthree: json["Splashthree"],
      propertyInfo: json["Property info"],
      verificationInfo: json["Verification info"],
      addAcceptanceCodeModalPopup: json["AddAcceptanceCodeModalPopup"],
      addaccountregisteredpopup: json["Addaccountregisteredpopup"],
      addaddressscreennote: json["Addaddressscreennote"],
      addenrollmentinfo: json["Addenrollmentinfo"],
      addenrollmentownerinitiatepopup: json["Addenrollmentownerinitiatepopup"],
      addenrollmentremainderpopup: json["Addenrollmentremainderpopup"],
      addEnrollmentSentPopup: json["AddEnrollmentSentPopup"],
      addenrollnowmodalpopup: json["Addenrollnowmodalpopup"],
      addloginoptioninfo: json["Addloginoptioninfo"],
      addpropertyeditpopup: json["Addpropertyeditpopup"],
      addpropertypopup: json["Addpropertypopup"],
      addratingmodalpopup: json["Addratingmodalpopup"],
      addratingsinfo: json["Addratingsinfo"],
      addratingsuccesspopup: json["Addratingsuccesspopup"],
      addregisteredaccountnote: json["Addregisteredaccountnote"],
      addsubscriptioninfo: json["Addsubscriptioninfo"],
      addVerificationAcceptedModalPopup:
          json["AddVerificationAcceptedModalPopup"],
      helpAndSupport: json["help-and-support"],
      contactUs: json["contact-us"] ?? "",
      howitworks:  json['how-it-works'] ?? ""
    );
  }
}

class SubscriptionPlan {
  final int id;
  final String name;
  final String description;
  final String price;
  final int duration;
  final List<String>? features;
  // final String createdAt;
  // final String updatedAt;
  final String durationType;
  final int propertyLimit;
  final int isActive;
  final String? image;
  final bool? disabled;
  List<FeaturesImage> featuresImage;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.features,
    // required this.createdAt,
    // required this.updatedAt,
    required this.propertyLimit,
    required this.isActive,
    required this.durationType,
   required this.image,
    required this.disabled,
    required this.featuresImage
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '',
      duration: json['duration'] ?? 0,
      features: json['features'] != null
          ? List<String>.from(json['features'])
          : ["l"],
      // createdAt: json['created_at'] ?? '',
      // updatedAt: json['updated_at'] ?? '',
      propertyLimit: json['property_limit'] ?? 0,
      isActive: json['is_active'] ?? 0,
      durationType: json['duration_type'] ?? '',
       image: json['image'] ?? '',
       disabled: false,
      featuresImage: json['features_image'] != null
          ? List<FeaturesImage>.from(
              json['features_image'].map((x) => FeaturesImage.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'features': features,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
      'property_limit': propertyLimit,
      "duration_type": durationType,
      'is_active': isActive,
       'image' :image,
      'disabled': disabled,
      'features_image': featuresImage
    };
  }
}

class FeaturesImage {
  String? image;
  String? text;

  FeaturesImage({this.image, this.text});

  FeaturesImage.fromJson(Map<String, dynamic> json) {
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

class FaqCategory {
  final int id;
  final String name;
  final List<Faq> faqs;

  FaqCategory({
    required this.id,
    required this.name,
    required this.faqs,
  });

  factory FaqCategory.fromJson(Map<String, dynamic> json) {
    var faqsJson = json['faqs'] as List;
    List<Faq> faqsList = faqsJson.map((faq) => Faq.fromJson(faq)).toList();
    return FaqCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      faqs: faqsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'faqs': faqs.map((faq) => faq.toJson()).toList(),
    };
  }
}

class Faq {
  final int id;
  final String question;
  final String answer;

  Faq({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory Faq.fromJson(Map<String, dynamic> json) {
    return Faq(
      id: json['id'] ?? 0,
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
    };
  }
}

class Blog {
  final int id;
  final String title;
  final String description;
  final String image;
  final String link;
  // final String createdAt;
  // final String updatedAt;

  Blog({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.link,
    // required this.createdAt,
    // required this.updatedAt,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      link: json['link'] ?? '',
      // createdAt: json['created_at'] ?? '',
      // updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'link': link,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class Bannersp {
  Bannersp({
    required this.id,
    required this.image,
    required this.text,
    required this.subtext,
    required this.video,
    // required this.createdAt,
    // required this.updatedAt,
    // required this.isActive,
  });

  final int? id;
  final String? image;
  final String? text;
  final String? subtext;
  final String? video;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  // final int? isActive;

  factory Bannersp.fromJson(Map<String, dynamic> json) {
    return Bannersp(
      id: json["id"],
      image: json["image"],
      text: json["text"],
      subtext: json["subtext"],
      video: json["video"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      // isActive: json["is_active"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "image": image,
        "text": text,
        "subtext": subtext,
        "video": video,
        // "created_at": createdAt?.toIso8601String(),
        // "updated_at": updatedAt?.toIso8601String(),
        // "is_active": isActive,
      };
}

class Amenity {
  final int id;
  final String name;
  final String icon;
  final String category;
  // final String? createdAt;
  // final String? updatedAt;

  Amenity(
      {required this.id,
      required this.name,
      required this.icon,
      required this.category
      // this.createdAt,
      // this.updatedAt,
      });

  factory Amenity.fromJson(Map<String, dynamic> json) {
    return Amenity(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      icon: json['icon'] ?? '', category: json['category'] ?? '',
      // createdAt: json['created_at'],
      // updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      "category": category
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class BHK {
  final int id;
  final String name;
  // final String? createdAt;
  // final String? updatedAt;

  BHK({
    required this.id,
    required this.name,
    // this.createdAt,
    // this.updatedAt,
  });

  factory BHK.fromJson(Map<String, dynamic> json) {
    return BHK(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      // createdAt: json['created_at'],
      // updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class Furnishing {
  final int id;
  final String name;
  // final String? createdAt;
  // final String? updatedAt;

  Furnishing({
    required this.id,
    required this.name,
    // this.createdAt,
    // this.updatedAt,
  });

  factory Furnishing.fromJson(Map<String, dynamic> json) {
    return Furnishing(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      // createdAt: json['created_at'],
      // updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class PropertyAge {
  final int id;
  final String name;
  // final String? createdAt;
  // final String? updatedAt;

  PropertyAge({
    required this.id,
    required this.name,
    // this.createdAt,
    // this.updatedAt,
  });

  factory PropertyAge.fromJson(Map<String, dynamic> json) {
    return PropertyAge(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      // createdAt: json['created_at'],
      // updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class Availability {
  final int id;
  final String name;
  // final String? createdAt;
  // final String? updatedAt;

  Availability({
    required this.id,
    required this.name,
    // this.createdAt,
    // this.updatedAt,
  });

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      // createdAt: json['created_at'],
      // updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class TenantType {
  final int id;
  final String name;
  // final String? createdAt;
  // final String? updatedAt;

  TenantType({
    required this.id,
    required this.name,
    // this.createdAt,
    // this.updatedAt,
  });

  factory TenantType.fromJson(Map<String, dynamic> json) {
    return TenantType(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      // createdAt: json['created_at'],
      // updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      // 'created_at': createdAt,
      // 'updated_at': updatedAt,
    };
  }
}

class TenantType1 {
  final String type;

  TenantType1({required this.type});

  factory TenantType1.fromJson(Map<String, dynamic> json) {
    return TenantType1(
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
    };
  }
}


