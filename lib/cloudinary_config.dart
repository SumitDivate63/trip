import 'package:cloudinary_sdk/cloudinary_sdk.dart';

class CloudinaryConfig {
  static const String cloudName = "doc791m0k";
  static const String apiKey = "381838366129938";
  static const String apiSecret = "XBG-jmLGN3ylR22Qab99X74hXfc";

  static final cloudinary = Cloudinary.full(
    apiKey: apiKey,
    apiSecret: apiSecret,
    cloudName: cloudName,
  );
}
