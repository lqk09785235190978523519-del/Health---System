// lib/utils/profile_utils.dart

/// LẤY TÊN HỒ SƠ
String profileName(dynamic profile) {
  if (profile == null) return '';

  try {
    if (profile is Map) {
      return profile["FullName"]?.toString() ??
          profile["fullName"]?.toString() ??
          profile["fullname"]?.toString() ??
          profile["Name"]?.toString() ??
          profile["name"]?.toString() ??
          "";
    }

    final dyn = profile as dynamic;
    return dyn.FullName?.toString() ??
        dyn.fullName?.toString() ??
        dyn.name?.toString() ??
        "";
  } catch (_) {
    return "";
  }
}

/// LẤY SỐ ĐIỆN THOẠI
String profilePhone(dynamic profile) {
  if (profile == null) return "";

  try {
    if (profile is Map) {
      return profile["Phone"]?.toString() ??
          profile["phone"]?.toString() ??
          "";
    }

    final dyn = profile as dynamic;
    return dyn.Phone?.toString() ??
        dyn.phone?.toString() ??
        "";
  } catch (_) {
    return "";
  }
}

/// LẤY EMAIL
String profileEmail(dynamic profile) {
  if (profile == null) return "";

  try {
    if (profile is Map) {
      return profile["Email"]?.toString() ??
          profile["email"]?.toString() ??
          "";
    }

    final dyn = profile as dynamic;
    return dyn.Email?.toString() ??
        dyn.email?.toString() ??
        "";
  } catch (_) {
    return "";
  }
}

/// LẤY ĐỊA CHỈ
String profileAddress(dynamic profile) {
  if (profile == null) return "";

  try {
    if (profile is Map) {
      return profile["Address"]?.toString() ??
          profile["address"]?.toString() ??
          "";
    }

    final dyn = profile as dynamic;
    return dyn.Address?.toString() ??
        dyn.address?.toString() ??
        "";
  } catch (_) {
    return "";
  }
}

/// LẤY GIỚI TÍNH
String profileGender(dynamic profile) {
  if (profile == null) return "";

  try {
    if (profile is Map) {
      return profile["Gender"]?.toString() ??
          profile["gender"]?.toString() ??
          "";
    }

    final dyn = profile as dynamic;
    return dyn.Gender?.toString() ??
        dyn.gender?.toString() ??
        "";
  } catch (_) {
    return "";
  }
}

/// LẤY TUỔI
int profileAge(dynamic profile) {
  if (profile == null) return 0;

  try {
    if (profile is Map) {
      return int.tryParse(profile["Age"]?.toString() ?? "") ?? 0;
    }

    final dyn = profile as dynamic;
    return dyn.Age ?? 0;
  } catch (_) {
    return 0;
  }
}
