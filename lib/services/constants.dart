class Constants{
  static const String baseUrl = "https://api.trans-alliance.com/api/v1/";

  static const String placeApiUrl = "https://maps.googleapis.com/maps/api/place/details/json";
  static const String mapKey = "AIzaSyCThhNL1Tgjd6UAczj8Tz7Gal4HURpL1Fs";
  static const String getToken = "https://login.accessta.com/oauth/token";

 // static const String getLoveStationToken = "https://mulesoft-nonprod.auth0.com/oauth/token";
 // static const String getLoveStationGlobal = "https://non-prod.apis.loves.com/locations-qa/api/stores";

// /https://non-prod.apis.loves.com/locations-qa/api/stores
  static const String getLoveStationToken = "https://mulesoft-loves.auth0.com/oauth/token";
  static const String getLoveStationGlobal = "https://apis.loves.com/locations/api/stores";

  static const String getStateList = "https://api.accessta.com/retail-services/1/location";
  static const String getPrice = "https://ta.iapplabz.co.in/get_prices";
  static const String getNearestState = "https://maps.googleapis.com/maps/api/geocode/json";

  //here we fetch otp
  static const String fetchOtpUrl = "${baseUrl}fetchotp";
  static const String verifyOtpUrl = "${baseUrl}verifyotp";



  static const String securityToken = "a74a24ef8fa8a80d7a8a282823b29f528008f08cc17953637832e353c28db0be";
  static const String settingUs = "${baseUrl}settings";


  static const String shareIOSAppUrl = 'https://apps.apple.com/in/app/com.app.trans.alliance/id6742534010';
  static const String shareAndroidAppUrl = "https://play.google.com/store/apps/details?id=com.app.trans.alliance";
  static const String appStoreId="6742534010";
  static const String websiteUrl="https://www.trans-alliance.com/index.php";
  static const String supportEmail="sales@trans-alliance.com";
  static const String privacyPolicyLink="https://ta.iapplabz.co.in/terms-policies/privacypolicy.html";
  static const String termsAndConditionLink="https://ta.iapplabz.co.in/terms-policies/terms.html";

}