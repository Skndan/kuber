import 'dart:convert';

class CardContent {
  String mileage;
  String burned;
  String daily;

  CardContent({required this.mileage, required this.burned, required this.daily});

  factory CardContent.fromRawJson(String str) => CardContent.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CardContent.fromJson(Map<String, dynamic> json) => CardContent(
    mileage: json["mileage"],
    burned: json["burned"],
    daily: json["daily"],
  );

  Map<String, dynamic> toJson() => {
    "mileage": mileage,
    "burned": burned,
    "daily": daily,
  };
}
