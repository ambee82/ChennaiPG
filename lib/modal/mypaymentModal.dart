class MypaymentModal {
    MypaymentModal({
        required this.success,
        required this.message,
        required this.data,
    });

    final bool success;
    static const String successKey = "success";
    
    final String message;
    static const String messageKey = "message";
    
    final List<Datum> data;
    static const String dataKey = "data";
    

    factory MypaymentModal.fromJson(Map<String, dynamic> json){ 
        return MypaymentModal(
            success: json["success"] ?? false,
            message: json["message"] ?? "",
            data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        );
    }

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.map((x) => x.toJson()).toList(),
    };

}

class Datum {
    Datum({
        required this.id,
        required this.name,
        required this.price,
        required this.method,
        required this.invoice,
        required this.status,
        required this.mobileNo,
        required this.email,
        required this.durationType,
        required this.expiryDate,
        required this.purchaseDate,
        required this.firstName,
        required this.lastName,
        required this.expiryStatus,
        required this.invoiceUrl, 
        required this.colorCode,
        required this.postName,
        required this.verificationName,
        required this.propertyName,
        required this.propertyImage
    });

    final int id;
    static const String idKey = "id";
    
    final String name;
    static const String nameKey = "name";
    
    final String price;
    static const String priceKey = "price";
    
    final String method;
    static const String methodKey = "method";
    
    final String invoice;
    static const String invoiceKey = "invoice";

    final String invoiceUrl;
    static const String invoiceUrlKey = "invoice_url";
    
    final String status;
    static const String statusKey = "status";
    
    final String mobileNo;
    static const String mobileNoKey = "mobile_no";
    
    final String email;
    static const String emailKey = "email";
    
    final String durationType;
    static const String durationTypeKey = "duration_type";
    
    final String? expiryDate;
    static const String expiryDateKey = "expiry_date";
    
    final String? purchaseDate;
    static const String purchaseDateKey = "purchase_date";
    
    final String firstName;
    static const String firstNameKey = "first_name";
    
    final String lastName;
    static const String lastNameKey = "last_name";

    final String expiryStatus;
    static const String expiryStatusKey = "expiry_status";

    final String? colorCode;
     static const String colorCodeKey = "color_code";

     final String postName;
    static const String postNameKey = "post_name";

    final String verificationName;
    static const String verificationNameKey = "verification_name";

     final String propertyName;
    static const String propertyNameKey = "property_name";

    final String propertyImage;
    static const String propertyImageKey = "property_image";

    factory Datum.fromJson(Map<String, dynamic> json){ 
        return Datum(
            id: json["id"] ?? 0,
            name: json["name"] ?? "",
            price: json["price"] ?? "",
            method: json["method"] ?? "",
            invoice: json["invoice"] ?? "",
            status: json["status"] ?? "",
            mobileNo: json["mobile_no"].toString() ?? "",
            email: json["email"] ?? "",
            durationType: json["duration_type"] ?? "",
            expiryDate: json["expiry_date"] ?? "",
            purchaseDate: json["purchase_date"] ?? "",
            firstName: json["first_name"] ?? "",
            lastName: json["last_name"] ?? "",
            expiryStatus: json["expiry_status"] ?? "", invoiceUrl: json["invoice_url"] ?? "",colorCode: json["color_code"] ?? "",
            postName: json["post_name"] ?? "",
            verificationName: json["verification_name"] ?? "",
           propertyName: json["property_name"] ?? "",
            propertyImage: json["property_image"] ?? ""
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "price": price,
        "method": method,
        "invoice": invoice,
        "status": status,
        "mobile_no": mobileNo,
        "email": email,
        "duration_type": durationType,
        "expiry_date": expiryDate,
        "purchase_date": purchaseDate,
        "first_name": firstName,
        "last_name": lastName,
        "invoice_url": invoiceUrl,
        "expiry_status": expiryStatus,
        "color_code": colorCode,
        "post_name": postName,
        "verification_name": verificationName,
        "property_name": propertyName,
        "property_image": propertyImage
    };

}
