class UserModel {
  final String uid;
  final String name;
  final String email;

  final int kelas;
  final int semester;

  final String referralCode;
  final String referredBy;
  final bool isReferralRewarded;
  final int referralCount;
  final int totalPoint;

  final bool isPremium;

  final dynamic premiumExpired;
  final dynamic createdAt;
  final String role;
  final int? npsn;
  UserModel({
    required this.isReferralRewarded,
    required this.uid,
    required this.name,
    required this.email,

    required this.kelas,
    required this.semester,

    required this.referralCode,
    required this.referredBy,

    required this.referralCount,
    required this.totalPoint,

    required this.isPremium,

    required this.premiumExpired,
    required this.createdAt,
    required this.role,
    required this.npsn,
  });

  Map<String, dynamic> toMap() {
    return {
      "isReferralRewarded": isReferralRewarded,
      "uid": uid,
      "name": name,
      "email": email,

      "kelas": kelas,
      "semester": semester,

      "referralCode": referralCode,
      "referredBy": referredBy,

      "referralCount": referralCount,
      "totalPoint": totalPoint,

      "isPremium": isPremium,

      "premiumExpired": premiumExpired,
      "role": role,
      "createdAt": createdAt,
      "npsn": npsn,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      isReferralRewarded: map["isReferralRewarded"] ?? false,
      uid: map["uid"] ?? "",
      name: map["name"] ?? "",
      email: map["email"] ?? "",

      kelas: map["kelas"] ?? 10,
      semester: map["semester"] ?? 1,

      referralCode: map["referralCode"] ?? "",
      referredBy: map["referredBy"] ?? "",

      referralCount: map["referralCount"] ?? 0,
      totalPoint: map["totalPoint"] ?? 0,

      isPremium: map["isPremium"] ?? false,

      premiumExpired: map["premiumExpired"],

      createdAt: map["createdAt"],
      role: map["role"] ?? "user",
      npsn: map["npsn"] as int?,
    );
  }
}
