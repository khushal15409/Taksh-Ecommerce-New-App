// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'Taksh All In One';

  @override
  String get madeInIndia => 'સ્થાનિક સ્ટોર્સનો સાથ';

  @override
  String get initializing => 'શરૂ થઈ રહ્યું છે...';

  @override
  String get checkingAuthentication => 'ઓથેન્ટિકેશન ચકાસી રહ્યા છીએ...';

  @override
  String get loadingData => 'ડેટા લોડ થઈ રહ્યો છે...';

  @override
  String get login => 'લૉગિન';

  @override
  String get loginTagline => 'ભોજન તમારા ઘર સુધી';

  @override
  String get enterPhoneDescription => 'OTP મેળવવા માટે તમારો ફોન નંબર દાખલ કરો';

  @override
  String get phoneNumber => 'ફોન નંબર';

  @override
  String get enterPhoneNumberHint => '10 અંકનો ફોન નંબર દાખલ કરો';

  @override
  String get sendOtp => 'OTP મોકલો';

  @override
  String get termsAndPrivacy =>
      'આગળ વધીને, તમે અમારી સેવાની શરતો અને ગોપનીયતા નીતિ સાથે સંમત થાઓ છો';

  @override
  String get verifyOtp => 'OTP ચકાસો';

  @override
  String enterOtpDescription(String phone) {
    return '$phone પર મોકલેલો 4 અંકનો કોડ દાખલ કરો';
  }

  @override
  String get otpHint => '0000';

  @override
  String get verifyOtpButton => 'OTP ચકાસો';

  @override
  String get didNotReceiveCode => 'કોડ મળ્યો નથી? ';

  @override
  String resendIn(int seconds) {
    return '${seconds}s માં ફરી મોકલો';
  }

  @override
  String get resendOtp => 'OTP ફરી મોકલો';

  @override
  String get otpResentSuccess => 'OTP સફળતાપૂર્વક ફરી મોકલાયો';

  @override
  String get loginSuccess => 'લૉગિન સફળ થયું';

  @override
  String get phoneRequired => 'ફોન નંબર જરૂરી છે';

  @override
  String get invalidPhone => 'માન્ય 10 અંકનો ફોન નંબર દાખલ કરો';

  @override
  String get otpRequired => 'OTP જરૂરી છે';

  @override
  String get invalidOtp => 'માન્ય 4 અંકનો OTP દાખલ કરો';

  @override
  String get profile => 'પ્રોફાઇલ';

  @override
  String get appearance => 'દેખાવ';

  @override
  String get light => 'લાઇટ';

  @override
  String get dark => 'ડાર્ક';

  @override
  String get system => 'સિસ્ટમ';

  @override
  String themeChanged(String theme) {
    return 'થીમ બદલીને $theme કરવામાં આવી';
  }

  @override
  String get preferences => 'પસંદગીઓ';

  @override
  String get language => 'ભાષા';

  @override
  String get english => 'અંગ્રેજી';

  @override
  String get hindi => 'હિન્દી';

  @override
  String get gujarati => 'ગુજરાતી';

  @override
  String get marathi => 'મરાઠી';

  @override
  String languageChanged(String language) {
    return 'ભાષા બદલીને $language કરવામાં આવી';
  }

  @override
  String get general => 'સામાન્ય';

  @override
  String get myAddress => 'મારું સરનામું';

  @override
  String get coupons => 'કૂપન';

  @override
  String get paymentMethodsComingSoon => 'પેમેન્ટ પદ્ધતિઓ - ટૂંક સમયમાં';

  @override
  String get earnings => 'કમાણી';

  @override
  String get joinAsDeliveryMan => 'ડિલિવરી મેન તરીકે જોડાઓ';

  @override
  String get openVendor => 'વેન્ડર ખોલો';

  @override
  String get languageSettingsComingSoon => 'ભાષા સેટિંગ્સ - ટૂંક સમયમાં';

  @override
  String get createApplication => 'એપ્લિકેશન બનાવો';

  @override
  String get createWebsite => 'વેબસાઇટ બનાવો';

  @override
  String get helpAndSupport => 'મદદ અને સપોર્ટ';

  @override
  String get liveChat => 'લાઇવ ચેટ';

  @override
  String get aboutUs => 'અમારા વિશે';

  @override
  String get termsAndConditions => 'નિયમો અને શરતો';

  @override
  String get privacyPolicy => 'ગોપનીયતા નીતિ';

  @override
  String get refundPolicy => 'રિફંડ નીતિ';

  @override
  String get support => 'સપોર્ટ';

  @override
  String get remove => 'દૂર કરો';

  @override
  String get clear => 'સાફ કરો';

  @override
  String get logout => 'લૉગઆઉટ';

  @override
  String version(String version) {
    return 'વર્ઝન $version';
  }

  @override
  String get standardDelivery => 'સ્ટાન્ડર્ડ ડિલિવરી';

  @override
  String get standardDeliveryDescription =>
      'સ્ટાન્ડર્ડ ડિલિવરી - તમારી મનપસંદ વસ્તુઓ ખરીદો!';

  @override
  String get quickDelivery => 'ક્વિક ડિલિવરી';

  @override
  String get quickDeliveryDescription => 'ક્વિક ડિલિવરી - Express 30';

  @override
  String get homeService => 'હોમ સર્વિસ';

  @override
  String get homeServiceDescription => 'હોમ સર્વિસ ટૂંક સમયમાં આવી રહી છે';

  @override
  String get searchHint => 'પ્રોડક્ટ્સ શોધો...';

  @override
  String get somethingWentWrong => 'અરે! કંઈક ખોટું થયું';

  @override
  String get tryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get exitAppTitle => 'ઍપમાંથી બહાર નીકળવું છે?';

  @override
  String get exitAppContent => 'શું તમે ખરેખર બહાર નીકળવા માંગો છો?';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get exit => 'બહાર નીકળો';

  @override
  String get homeTab => 'હોમ';

  @override
  String get categoriesTab => 'કેટેગરી';

  @override
  String get cartTab => 'કાર્ટ';

  @override
  String get ordersTab => 'ઓર્ડર';

  @override
  String get profileTab => 'પ્રોફાઇલ';

  @override
  String get cart => 'કાર્ટ';

  @override
  String get clearCart => 'કાર્ટ ખાલી કરો';

  @override
  String get cartEmptyTitle => 'તમારી કાર્ટ ખાલી છે';

  @override
  String get cartEmptySubtitle => 'શરૂ કરવા માટે આઇટમ ઉમેરો';

  @override
  String get startShopping => 'ખરીદી શરૂ કરો';

  @override
  String sku(String sku) {
    return 'SKU: $sku';
  }

  @override
  String total(String amount) {
    return 'કુલ: ₹$amount';
  }

  @override
  String get removeItemTitle => 'આઇટમ દૂર કરો';

  @override
  String removeItemConfirm(String product) {
    return 'કાર્ટમાંથી $product દૂર કરીએ?';
  }

  @override
  String get clearCartConfirm => 'કાર્ટમાંથી બધી આઇટમ દૂર કરીએ?';

  @override
  String totalItemsLabel(int count) {
    return 'કુલ આઇટમ: $count';
  }

  @override
  String get proceedToCheckout => 'ચેકઆઉટ માટે આગળ વધો';

  @override
  String get myOrders => 'મારા ઓર્ડર';

  @override
  String get filterByStatus => 'સ્ટેટસ મુજબ ફિલ્ટર કરો';

  @override
  String get allOrders => 'બધા ઓર્ડર';

  @override
  String get readyForDispatch => 'ડિસ્પેચ માટે તૈયાર';

  @override
  String get dispatched => 'રવાના થયો';

  @override
  String get delivered => 'ડિલિવર થયો';

  @override
  String get dateNewestFirst => 'તારીખ: નવા પહેલા';

  @override
  String get dateOldestFirst => 'તારીખ: જૂના પહેલા';

  @override
  String get amountHighToLow => 'રકમ: વધુથી ઓછી';

  @override
  String get amountLowToHigh => 'રકમ: ઓછીથી વધુ';

  @override
  String get recentlyUpdated => 'તાજેતરમાં અપડેટ થયેલા';

  @override
  String get leastRecentlyUpdated => 'સૌથી પહેલા અપડેટ થયેલા';

  @override
  String get noOrdersFound => 'કોઈ ઓર્ડર મળ્યો નથી';

  @override
  String get tryAdjustingFilters => 'તમારા ફિલ્ટર બદલીને જુઓ';

  @override
  String get filterByDate => 'તારીખ મુજબ ફિલ્ટર કરો';

  @override
  String get clearDateFilter => 'તારીખ ફિલ્ટર દૂર કરો';

  @override
  String get noOrdersYet => 'હજી સુધી કોઈ ઓર્ડર નથી';

  @override
  String get yourOrdersAppearHere => 'તમારા ઓર્ડર અહીં દેખાશે';

  @override
  String orderNumber(String number) {
    return 'ઓર્ડર #$number';
  }

  @override
  String get today => 'આજે';

  @override
  String get yesterday => 'ગઈકાલે';

  @override
  String daysAgo(int days) {
    return '$days દિવસ પહેલા';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count આઇટમ',
      one: '1 આઇટમ',
    );
    return '$_temp0';
  }

  @override
  String estDelivery(String date) {
    return 'અંદાજિત ડિલિવરી: $date';
  }

  @override
  String get orderDetails => 'ઓર્ડરની વિગતો';

  @override
  String placedOn(String date) {
    return '$date ના રોજ આપેલ';
  }

  @override
  String get deliveryType => 'ડિલિવરીનો પ્રકાર';

  @override
  String get paymentMethod => 'પેમેન્ટ પદ્ધતિ';

  @override
  String get paymentStatus => 'પેમેન્ટ સ્ટેટસ';

  @override
  String get estimatedDelivery => 'અંદાજિત ડિલિવરી';

  @override
  String get invoice => 'ઇન્વૉઇસ';

  @override
  String get cancelOrder => 'ઓર્ડર રદ કરો';

  @override
  String orderItems(int count) {
    return 'ઓર્ડર આઇટમ ($count)';
  }

  @override
  String qtyPrice(int qty, String price) {
    return 'જથ્થો: $qty × ₹$price';
  }

  @override
  String get returnItem => 'આઇટમ પરત કરો';

  @override
  String get deliveryAddress => 'ડિલિવરી સરનામું';

  @override
  String get paymentInformation => 'પેમેન્ટની માહિતી';

  @override
  String paidVia(String method) {
    return '$method દ્વારા ચૂકવેલ';
  }

  @override
  String get orders => 'ઓર્ડર';

  @override
  String get wishlist => 'વિશલિસ્ટ';

  @override
  String get reviews => 'રિવ્યૂ';

  @override
  String get whatsappError =>
      'WhatsApp ખોલી શકાયું નથી. કૃપા કરીને ખાતરી કરો કે WhatsApp ઇન્સ્ટૉલ કરેલું છે.';

  @override
  String lastUpdated(String date) {
    return 'છેલ્લે અપડેટ: $date';
  }

  @override
  String get termsIntroTitle => '1. પરિચય અને સ્વીકૃતિ';

  @override
  String get termsIntroContent =>
      'TAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED (\"Taksh\", \"અમે\") દ્વારા સંચાલિત Taksh માં આપનું સ્વાગત છે. આ નિયમો અને શરતો અમારી મોબાઇલ એપ્લિકેશન અને સંબંધિત સેવાઓ (\"પ્લેટફોર્મ\") ના ઉપયોગને લાગુ પડે છે. પ્લેટફોર્મ ડાઉનલોડ કરીને, રજિસ્ટર કરીને અથવા તેનો ઉપયોગ કરીને, તમે આ શરતો સાથે સંમત થાઓ છો. જો તમે સંમત ન હો, તો કૃપા કરીને પ્લેટફોર્મનો ઉપયોગ કરશો નહીં.\n\nતમારી ઉંમર ઓછામાં ઓછી 18 વર્ષ હોવી જોઈએ અને ભારતીય કરાર અધિનિયમ, 1872 હેઠળ કરાર કરવા માટે તમે કાયદેસર રીતે સક્ષમ હોવા જોઈએ. સગીરો માત્ર માતા-પિતા અથવા વાલીની દેખરેખ હેઠળ જ પ્લેટફોર્મનો ઉપયોગ કરી શકે છે.';

  @override
  String get termsAccountTitle => '2. એકાઉન્ટ રજિસ્ટ્રેશન';

  @override
  String get termsAccountContent =>
      'તમે તમારા મોબાઇલ નંબરથી સાઇન ઇન કરો છો, જે વન-ટાઇમ પાસવર્ડ (OTP) દ્વારા ચકાસવામાં આવે છે. તમે સંમત થાઓ છો કે તમે:\n\n• સાચી અને સંપૂર્ણ માહિતી આપશો\n• તમારું ડિવાઇસ અને OTP ગોપનીય રાખશો અને તમારો OTP ક્યારેય કોઈની સાથે શેર નહીં કરો\n• અનધિકૃત ઉપયોગની શંકા હોય તો અમને તરત જાણ કરશો\n• તમારા એકાઉન્ટ હેઠળની તમામ પ્રવૃત્તિની જવાબદારી સ્વીકારશો\n\nખોટી માહિતી આપનાર અથવા આ શરતોનો ભંગ કરનાર એકાઉન્ટને અમે સસ્પેન્ડ અથવા બંધ કરી શકીએ છીએ.';

  @override
  String get termsUserRespTitle => '3. યુઝરની જવાબદારીઓ';

  @override
  String get termsUserRespContent =>
      'પ્લેટફોર્મના યુઝર તરીકે, તમે સંમત થાઓ છો કે તમે:\n\n• તેનો ઉપયોગ માત્ર કાયદેસર હેતુઓ માટે કરશો\n• ખોટી માહિતી નહીં આપો કે બીજા કોઈ હોવાનો ઢોંગ નહીં કરો\n• ઑફર, કૂપન અથવા રેફરલ લાભોનો દુરુપયોગ નહીં કરો\n• અપમાનજનક, ભ્રામક અથવા ગેરકાયદેસર રિવ્યૂ કે કન્ટેન્ટ પોસ્ટ નહીં કરો\n• પ્લેટફોર્મની નકલ, સ્ક્રેપિંગ કે તેમાં દખલ નહીં કરો અને અમારી સિસ્ટમમાં અનધિકૃત પ્રવેશનો પ્રયાસ નહીં કરો\n• અન્ય લોકોના બૌદ્ધિક સંપદા અધિકારોનું ઉલ્લંઘન નહીં કરો';

  @override
  String get termsProductsTitle => '4. પ્રોડક્ટ્સ અને કિંમતો';

  @override
  String get termsProductsContent =>
      'અમે પ્રોડક્ટનું વર્ણન, ફોટા, કિંમતો અને ઉપલબ્ધતા સાચી બતાવવાનો પ્રયાસ કરીએ છીએ. તેમ છતાં:\n\n• ફોટા માત્ર ઉદાહરણ માટે છે અને રંગ કે પેકેજિંગ થોડું અલગ હોઈ શકે છે\n• બધી કિંમતો ભારતીય રૂપિયા (INR) માં છે અને અન્યથા જણાવ્યું ન હોય ત્યાં સુધી લાગુ ટેક્સ સહિત છે\n• ડિલિવરી કે હેન્ડલિંગ ચાર્જ, જો હોય તો, ઓર્ડર આપતા પહેલા બતાવવામાં આવે છે\n• કિંમતો, ઑફર અને ઉપલબ્ધતા સૂચના વિના બદલાઈ શકે છે; ઓર્ડર આપતી વખતે બતાવેલી કિંમત લાગુ પડશે\n• જો ટેકનિકલ કે ટાઇપિંગ ભૂલને કારણે કોઈ પ્રોડક્ટની કિંમત ખોટી દર્શાવાઈ હોય, તો અમે ઓર્ડર રદ કરી શકીએ છીએ અને ચૂકવેલી રકમ પરત કરીશું';

  @override
  String get termsOrdersTitle => '5. ઓર્ડર';

  @override
  String get termsOrdersContent =>
      '• ઓર્ડર આપવો એ ખરીદવાની ઑફર છે. અમે તમારો ઓર્ડર કન્ફર્મ કરીએ ત્યારે જ કરાર બને છે\n• તમે પુષ્ટિ કરો છો કે તમે આપેલી વિગતો (ડિલિવરી સરનામું અને ફોન નંબર સહિત) સાચી છે\n• સ્ટોક ઉપલબ્ધ ન હોય, કિંમતમાં ભૂલ હોય, છેતરપિંડીની શંકા હોય અથવા સરનામે સેવા આપી શકાય તેમ ન હોય, તો અમે ઓર્ડર રદ કે અસ્વીકાર કરી શકીએ છીએ. જો તમે પહેલેથી ચુકવણી કરી હોય, તો અમે રિફંડ આપીશું\n• કેટલીક પ્રોડક્ટ્સ પર જથ્થાની મર્યાદા લાગુ પડી શકે છે';

  @override
  String get termsPaymentTitle => '6. પેમેન્ટ';

  @override
  String get termsPaymentContent =>
      '• તમે અમારા પેમેન્ટ ગેટવે દ્વારા ઓનલાઇન (UPI, કાર્ડ, નેટ બેંકિંગ અથવા વૉલેટ) ચુકવણી કરી શકો છો અથવા જ્યાં ઉપલબ્ધ હોય ત્યાં કેશ ઓન ડિલિવરી પસંદ કરી શકો છો\n• ઓનલાઇન પેમેન્ટ થર્ડ-પાર્ટી પેમેન્ટ ગેટવે દ્વારા પ્રોસેસ થાય છે. અમે તમારો કાર્ડ નંબર, CVV, UPI PIN અથવા બેંકિંગ પાસવર્ડ સ્ટોર કરતા નથી\n• તમે પુષ્ટિ કરો છો કે તમે પસંદ કરેલી પેમેન્ટ પદ્ધતિનો ઉપયોગ કરવા માટે અધિકૃત છો\n• જો પૈસા કપાઈ ગયા હોય પણ ઓર્ડર કન્ફર્મ ન થયો હોય, તો રકમ સામાન્ય રીતે 5 થી 7 કામકાજના દિવસોમાં આપમેળે પરત આવી જાય છે. જો ન આવે, તો કૃપા કરીને ટ્રાન્ઝેક્શનની વિગતો સાથે અમારો સંપર્ક કરો\n• કેશ ઓન ડિલિવરી માટે, કૃપા કરીને ડિલિવરી સમયે ચુકવણી તૈયાર રાખો. વારંવાર ઓર્ડર નકારનાર કે ડિલિવર ન થયેલા ઓર્ડરવાળા એકાઉન્ટ માટે અમે કેશ ઓન ડિલિવરી મર્યાદિત અથવા બંધ કરી શકીએ છીએ';

  @override
  String get termsShippingTitle => '7. ડિલિવરી';

  @override
  String get termsShippingContent =>
      '• ડિલિવરી વિકલ્પો (Express 30-મિનિટ, નેક્સ્ટ-ડે અને સ્ટાન્ડર્ડ) તમારા લોકેશન અને પ્રોડક્ટની ઉપલબ્ધતા પર આધાર રાખે છે\n• ડિલિવરીનો સમય અંદાજિત છે, ગેરંટી નથી. હવામાન, ટ્રાફિક, વધુ માંગ અથવા અમારા નિયંત્રણ બહારની ઘટનાઓને કારણે વિલંબ થઈ શકે છે\n• કૃપા કરીને સંપૂર્ણ અને સાચું સરનામું આપો અને તમારો ફોન ચાલુ રાખો. ખોટી કે અધૂરી વિગતોને કારણે ડિલિવરી નિષ્ફળ જાય તો અમે જવાબદાર નથી\n• કૃપા કરીને ડિલિવરી સમયે તમારી વસ્તુઓ તપાસો અને કોઈ સમસ્યા હોય તો શક્ય એટલી જલદી જાણ કરો\n• ડિલિવરી પછી નુકસાનનું જોખમ તમારું રહેશે';

  @override
  String get termsCancelTitle => '8. કેન્સલેશન';

  @override
  String get termsCancelContent =>
      '• ઓર્ડર ડિસ્પેચ થાય તે પહેલાં તમે ઍપમાંથી અથવા અમારો સંપર્ક કરીને તેને રદ કરી શકો છો\n• ઓર્ડર ડિસ્પેચ થઈ ગયા પછી તેને રદ કરી શકાતો નથી, પરંતુ અમારી રિફંડ અને રિટર્ન પોલિસી મુજબ પરત કરી શકાય છે\n• ડિસ્પેચ પહેલા રદ કરાયેલા પ્રીપેડ ઓર્ડરનું રિફંડ અમારી રિફંડ અને રિટર્ન પોલિસીમાં જણાવ્યા મુજબ આપવામાં આવે છે';

  @override
  String get termsReturnsTitle => '9. રિટર્ન અને રિફંડ';

  @override
  String get termsReturnsContent =>
      'રિટર્ન, રિપ્લેસમેન્ટ અને રિફંડ અમારી રિફંડ અને રિટર્ન પોલિસી મુજબ થાય છે, જે આ શરતોનો ભાગ છે. ટૂંકમાં:\n\n• રિટર્નની વિનંતી પ્રોડક્ટ માટે દર્શાવેલ રિટર્ન સમયગાળામાં ઍપમાં કરવી પડશે\n• વસ્તુઓ વપરાયેલી ન હોવી જોઈએ અને મૂળ સ્થિતિ તથા પેકેજિંગમાં હોવી જોઈએ\n• પોલિસીમાં જણાવ્યા મુજબ કેટલીક વસ્તુઓ પરત કરી શકાતી નથી\n• પરત કરેલી વસ્તુઓનું મંજૂર થયેલ રિફંડ તમારા Taksh વૉલેટમાં જમા થાય છે';

  @override
  String get termsOffersTitle => '10. ઑફર અને થર્ડ-પાર્ટી વિક્રેતાઓ';

  @override
  String get termsOffersContent =>
      '• ઑફર, ડિસ્કાઉન્ટ અને કૂપન તેમની પોતાની શરતો, માન્યતા અને ઉપયોગ મર્યાદાને આધીન છે અને ગમે ત્યારે પાછા ખેંચી કે બદલી શકાય છે\n• કેટલીક પ્રોડક્ટ્સ થર્ડ-પાર્ટી વિક્રેતાઓ દ્વારા વેચવામાં આવે છે અને અમારા ફુલફિલમેન્ટ સેન્ટર કે ડિલિવરી પાર્ટનર દ્વારા પહોંચાડવામાં આવે છે. Taksh વેચાણમાં સુવિધા આપે છે અને, જ્યાં લાગુ હોય ત્યાં, વિક્રેતાની વિગતો પ્રોડક્ટ પેજ પર બતાવવામાં આવે છે\n• પ્લેટફોર્મમાં થર્ડ-પાર્ટી સેવાઓની લિંક હોઈ શકે છે. તેમના કન્ટેન્ટ કે કાર્યપદ્ધતિ માટે અમે જવાબદાર નથી';

  @override
  String get termsIpTitle => '11. બૌદ્ધિક સંપદા';

  @override
  String get termsIpContent =>
      'પ્લેટફોર્મ પરનું તમામ કન્ટેન્ટ, જેમાં લોગો, ટ્રેડમાર્ક, ટેક્સ્ટ, ગ્રાફિક્સ, ફોટા અને સૉફ્ટવેરનો સમાવેશ થાય છે, તે Taksh અથવા તેના લાઇસન્સધારકોનું છે અને ભારતીય બૌદ્ધિક સંપદા કાયદાઓ હેઠળ સુરક્ષિત છે. અમારી લેખિત પરવાનગી વિના તમે તેની નકલ, ફેરફાર, વિતરણ કે વ્યાવસાયિક ઉપયોગ કરી શકતા નથી.';

  @override
  String get termsPrivacyTitle => '12. ગોપનીયતા અને ડેટા સુરક્ષા';

  @override
  String get termsPrivacyContent =>
      'તમારી ગોપનીયતા અમારા માટે મહત્વની છે. અમે અમારી ગોપનીયતા નીતિમાં જણાવ્યા મુજબ તમારો વ્યક્તિગત ડેટા એકત્ર કરીએ છીએ અને ઉપયોગ કરીએ છીએ. પ્લેટફોર્મનો ઉપયોગ કરીને, તમે તે એકત્રીકરણ અને ઉપયોગ માટે સંમતિ આપો છો.';

  @override
  String get termsLiabilityTitle => '13. જવાબદારીની મર્યાદા';

  @override
  String get termsLiabilityContent =>
      'કાયદા દ્વારા માન્ય હદ સુધી:\n\n• પ્લેટફોર્મ \"જેમ છે તેમ\" અને \"જેમ ઉપલબ્ધ છે તેમ\" આપવામાં આવે છે. અમે વચન આપતા નથી કે તે હંમેશા અવિરત કે ભૂલરહિત રહેશે\n• પરોક્ષ કે પરિણામે થતા નુકસાન માટે અમે જવાબદાર નથી\n• કોઈ ઓર્ડર સંબંધિત કોઈપણ દાવા માટે અમારી કુલ જવાબદારી તે ઓર્ડર માટે તમે ચૂકવેલી રકમ સુધી મર્યાદિત છે\n• ઉત્પાદકની વૉરંટી, જો હોય તો, ઉત્પાદક દ્વારા આપવામાં આવે છે\n\nઆ શરતોમાંની કોઈ પણ બાબત ગ્રાહક સુરક્ષા અધિનિયમ, 2019 હેઠળ તમારા અધિકારોને મર્યાદિત કરતી નથી.';

  @override
  String get termsIndemnifyTitle => '14. નુકસાન ભરપાઈ';

  @override
  String get termsIndemnifyContent =>
      'તમે સંમત થાઓ છો કે આ શરતોના ભંગથી અથવા કોઈ કાયદા કે અન્યના અધિકારોના ઉલ્લંઘનથી ઊભા થતા દાવાઓ, નુકસાન અને ખર્ચ સામે તમે Taksh ને વળતર આપશો અને તેને સુરક્ષિત રાખશો.';

  @override
  String get termsModTitle => '15. આ શરતોમાં ફેરફાર';

  @override
  String get termsModContent =>
      'અમે સમયાંતરે આ શરતો અપડેટ કરી શકીએ છીએ. અપડેટ કરેલી શરતો નવી \"છેલ્લે અપડેટ\" તારીખ સાથે ઍપમાં બતાવવામાં આવશે. ફેરફાર પછી પણ તમે પ્લેટફોર્મનો ઉપયોગ ચાલુ રાખો, તો તમે અપડેટ કરેલી શરતો સ્વીકારો છો.';

  @override
  String get termsTerminationTitle => '16. સસ્પેન્શન અને સમાપ્તિ';

  @override
  String get termsTerminationContent =>
      'જો તમે આ શરતોનો ભંગ કરો, પ્લેટફોર્મનો દુરુપયોગ કરો અથવા કાયદા મુજબ જરૂરી હોય, તો અમે તમારો ઍક્સેસ સસ્પેન્ડ અથવા બંધ કરી શકીએ છીએ. તમે ગમે ત્યારે પ્લેટફોર્મનો ઉપયોગ બંધ કરી શકો છો અને તમારું એકાઉન્ટ ડિલીટ કરી શકો છો. સમાપ્તિ પહેલાં ઉદ્ભવેલા અધિકારો અને જવાબદારીઓ ચાલુ રહે છે.';

  @override
  String get termsLawTitle => '17. લાગુ કાયદો અને અધિકારક્ષેત્ર';

  @override
  String get termsLawContent =>
      'આ શરતો ભારતના કાયદાઓ હેઠળ સંચાલિત છે. લાગુ કાયદા હેઠળ ગ્રાહક તરીકેના તમારા અધિકારોને આધીન, વિવાદો પર ભોપાલ, મધ્ય પ્રદેશની અદાલતોનું અધિકારક્ષેત્ર રહેશે.';

  @override
  String get termsGrievanceTitle => '18. ફરિયાદ અધિકારી';

  @override
  String get termsGrievanceContent =>
      'માહિતી ટેકનોલોજી અધિનિયમ, 2000 અને ગ્રાહક સુરક્ષા (ઈ-કૉમર્સ) નિયમો, 2020 મુજબ, તમે તમારી ફરિયાદો અમારા ફરિયાદ અધિકારીને મોકલી શકો છો:\n\nફરિયાદ અધિકારી\nTAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED\nઈમેલ: customersupport@takshallinone.in\nસરનામું: ભોપાલ, મધ્ય પ્રદેશ, ભારત\n\nઅમે 48 કલાકમાં ફરિયાદ મળ્યાની પુષ્ટિ કરીએ છીએ અને એક મહિનાની અંદર તેનું નિરાકરણ લાવવાનો પ્રયાસ કરીએ છીએ.';

  @override
  String get termsContactTitle => '19. અમારો સંપર્ક કરો';

  @override
  String get termsContactContent =>
      'આ શરતો વિશે કોઈ પણ પ્રશ્ન માટે અમારો સંપર્ક કરો:\n\nઈમેલ: customersupport@takshallinone.in\nસરનામું: ભોપાલ, મધ્ય પ્રદેશ, ભારત';

  @override
  String get termsAck =>
      'Taksh નો ઉપયોગ કરીને, તમે પુષ્ટિ કરો છો કે તમે આ નિયમો અને શરતો વાંચી અને સમજી લીધી છે.';

  @override
  String get refundCommitmentTitle => 'અમારી પ્રતિબદ્ધતા';

  @override
  String get refundCommitmentContent =>
      'જો તમારા ઓર્ડરમાં કંઈ ખોટું હોય, તો આ પોલિસી સમજાવે છે કે રિટર્ન, રિપ્લેસમેન્ટ, કેન્સલેશન અને રિફંડ કેવી રીતે થાય છે.';

  @override
  String get refundReadPolicy =>
      'કૃપા કરીને આ પોલિસી ધ્યાનથી વાંચો. તે અમારા નિયમો અને શરતોનો ભાગ છે.';

  @override
  String get refundEligibilityTitle => '1. રિટર્નની પાત્રતા';

  @override
  String get refundEligibilityContent =>
      'તમે ડિલિવરીની તારીખથી ગણાતા પ્રોડક્ટના રિટર્ન સમયગાળામાં રિટર્નની વિનંતી કરી શકો છો. આ સમયગાળો પ્રોડક્ટ પેજ પર બતાવવામાં આવે છે અને અન્યથા જણાવ્યું ન હોય ત્યાં સુધી 7 દિવસનો છે. તમે રિટર્નની વિનંતી કરી શકો છો જો:';

  @override
  String get refundEligibilityItem1 =>
      'તમને ખોટી, નુકસાન પામેલી કે ખામીવાળી વસ્તુ મળી હોય, અથવા વર્ણનથી અલગ વસ્તુ મળી હોય';

  @override
  String get refundEligibilityItem2 =>
      'તમારા ઓર્ડરમાં પાર્ટ્સ, એક્સેસરીઝ કે જથ્થો ખૂટતો હોય';

  @override
  String get refundEligibilityItem3 =>
      'સાઇઝ, ફિટ કે રંગની સમસ્યા હોય (જ્યાં પ્રોડક્ટ તેની મંજૂરી આપે)';

  @override
  String get refundEligibilityItem4 =>
      'વસ્તુ વપરાયેલી ન હોય અને મૂળ પેકેજિંગ, ટૅગ અને લેબલ સાથે સુરક્ષિત હોય';

  @override
  String get refundEligibilityItem5 =>
      'તમે ઍપમાં કારણ અને સ્પષ્ટ ફોટા સાથે વિનંતી કરો';

  @override
  String get refundNonReturnableTitle => '2. પરત ન થઈ શકે તેવી વસ્તુઓ';

  @override
  String get refundNonReturnableContent =>
      'નીચેની વસ્તુઓ પરત કરી શકાતી નથી, સિવાય કે તે નુકસાન પામેલી, ખામીવાળી કે ખોટી આવી હોય:';

  @override
  String get refundNonReturnableItem1 =>
      'જલદી બગડી જાય તેવો સામાન, જેમ કે તાજો ખોરાક, ફળો અને શાકભાજી';

  @override
  String get refundNonReturnableItem2 =>
      'ખોલેલી કે વપરાયેલી પર્સનલ કેર, હાઇજીન અને ઇન્ટિમેટ વસ્તુઓ';

  @override
  String get refundNonReturnableItem3 => 'કસ્ટમાઇઝ્ડ કે પર્સનલાઇઝ્ડ વસ્તુઓ';

  @override
  String get refundNonReturnableItem4 =>
      'ડિજિટલ પ્રોડક્ટ્સ, ગિફ્ટ કાર્ડ અને વાઉચર';

  @override
  String get refundNonReturnableItem5 =>
      'પ્રોડક્ટ પેજ પર \"પરત ન થઈ શકે\" તરીકે દર્શાવેલ પ્રોડક્ટ્સ';

  @override
  String get refundNonReturnableItem6 =>
      'ડિલિવરી પછી દુરુપયોગથી નુકસાન પામેલી વસ્તુઓ';

  @override
  String get refundProcessTitle => '3. રિટર્ન પ્રક્રિયા';

  @override
  String get refundProcessContent => 'વસ્તુ પરત કરવા માટે આ પગલાં અનુસરો:';

  @override
  String get refundStep1Title => 'રિટર્નની વિનંતી કરો';

  @override
  String get refundStep1Desc =>
      '\"તમારા ઓર્ડર\" માં જાઓ, વસ્તુ પસંદ કરો અને Return પર ટૅપ કરો. કારણ પસંદ કરો, 5 સુધી ફોટા ઉમેરો અને સબમિટ કરો.';

  @override
  String get refundStep2Title => 'વિનંતીની સમીક્ષા';

  @override
  String get refundStep2Desc =>
      'અમારી ટીમ સામાન્ય રીતે 24 થી 48 કલાકમાં તમારી વિનંતીની સમીક્ષા કરે છે. તમે સ્ટેટસ ઍપમાં જોઈ શકો છો.';

  @override
  String get refundStep3Title => 'વસ્તુ પેક કરો';

  @override
  String get refundStep3Desc =>
      'વસ્તુને તેના મૂળ પેકેજિંગમાં બધી એક્સેસરીઝ, ટૅગ અને ઇન્વૉઇસ સાથે રાખો.';

  @override
  String get refundStep4Title => 'પિકઅપ અને નિરાકરણ';

  @override
  String get refundStep4Desc =>
      'મંજૂરી મળ્યા પછી અમે પિકઅપની વ્યવસ્થા કરીશું અથવા સામાન કેવી રીતે પાછો મોકલવો તે જણાવીશું. સામાન મળ્યા અને તપાસ થયા પછી તમારું રિફંડ અથવા રિપ્લેસમેન્ટ પ્રોસેસ કરવામાં આવે છે.';

  @override
  String get refundTimelineTitle => '4. રિફંડની સમયમર્યાદા';

  @override
  String get refundTimelineContent =>
      'તમારી રિટર્ન વિનંતી મંજૂર થયા પછીની સામાન્ય સમયમર્યાદા (વાસ્તવિક સમય સ્થળ અને પ્રોડક્ટ મુજબ બદલાઈ શકે છે):';

  @override
  String get refundTimelineItem1Day => 'દિવસ 1-2';

  @override
  String get refundTimelineItem1Desc =>
      'સામાન પિકઅપ થયો અથવા મળ્યો અને ક્વૉલિટી તપાસ શરૂ';

  @override
  String get refundTimelineItem2Day => 'દિવસ 3-4';

  @override
  String get refundTimelineItem2Desc => 'ક્વૉલિટી તપાસ પૂર્ણ અને રિફંડ મંજૂર';

  @override
  String get refundTimelineItem3Day => 'દિવસ 5-7';

  @override
  String get refundTimelineItem3Desc =>
      'રિફંડ તમારા Taksh વૉલેટમાં જમા અથવા રિપ્લેસમેન્ટ રવાના';

  @override
  String get refundProcessingNote =>
      'આ સમયમર્યાદા અંદાજિત છે. સેલ, રજાઓ દરમિયાન અથવા વધારાની ચકાસણીની જરૂર હોય ત્યારે વિલંબ થઈ શકે છે.';

  @override
  String get refundMethodsTitle => '5. તમને પૈસા કેવી રીતે પાછા મળે છે';

  @override
  String get refundMethodsContent =>
      'તમારા કેસ મુજબ, તમારી વિનંતીનું સમાધાન આમાંથી કોઈ એક રીતે થાય છે:';

  @override
  String get refundMethodOriginalTitle => 'Taksh વૉલેટ ક્રેડિટ';

  @override
  String get refundMethodOriginalDesc =>
      'મંજૂર થયેલા રિટર્નનું રિફંડ તમારા Taksh વૉલેટમાં જમા થાય છે અને આગામી ઓર્ડરમાં વાપરી શકાય છે';

  @override
  String get refundMethodOriginalDays => 'તપાસ પછી';

  @override
  String get refundMethodCreditTitle => 'રિપ્લેસમેન્ટ';

  @override
  String get refundMethodCreditDesc =>
      'એ જ સામાન ફરીથી મોકલવામાં આવે છે, સ્ટૉકની ઉપલબ્ધતા મુજબ';

  @override
  String get refundMethodCreditDays => 'સ્ટૉક મુજબ';

  @override
  String get refundMethodBankTitle => 'મૂળ પેમેન્ટ પદ્ધતિ';

  @override
  String get refundMethodBankDesc =>
      'ડિસ્પેચ પહેલાં રદ કરાયેલા પ્રીપેડ ઓર્ડરનું રિફંડ એ જ કાર્ડ, UPI અથવા બેંક ખાતામાં થાય છે જેનાથી પેમેન્ટ કર્યું હતું';

  @override
  String get refundMethodBankDays => '5-7 દિવસ';

  @override
  String get refundDamagedTitle => '6. નુકસાન પામેલી અથવા ખામીવાળી પ્રોડક્ટ';

  @override
  String get refundDamagedContent =>
      'જો તમને નુકસાન પામેલી અથવા ખામીવાળી પ્રોડક્ટ મળે:\n\n• એપમાં શક્ય તેટલું જલ્દી જણાવો, શક્ય હોય તો ડિલિવરીના 48 કલાકમાં અને હંમેશા રિટર્ન સમયગાળામાં\n• સામાન અને તેના પેકેજિંગના સ્પષ્ટ ફોટા ઉમેરો\n• ચકાસણી પછી અમે રિપ્લેસમેન્ટ અથવા રિફંડ આપીશું\n• જલ્દી બગડી જાય તેવા સામાન માટે, ડિલિવરી સમયે અથવા 24 કલાકમાં જણાવો';

  @override
  String get refundWrongTitle => '7. ખોટી પ્રોડક્ટની ડિલિવરી';

  @override
  String get refundWrongContent =>
      'જો તમને ખોટી પ્રોડક્ટ મળે:\n\n• એપમાં ફોટા સાથે રિટર્ન કરો\n• અમારી ભૂલથી થયેલા રિટર્નનો કોઈ ચાર્જ તમારી પાસેથી લેવામાં નહીં આવે\n• અમે સાચો સામાન મોકલીશું, સ્ટૉક મુજબ\n• સાચો સામાન ઉપલબ્ધ ન હોય તો તમને રિફંડ મળશે';

  @override
  String get refundPartialTitle => '8. આંશિક રિફંડ';

  @override
  String get refundPartialContent =>
      'કેટલાક કિસ્સામાં રકમનો માત્ર એક ભાગ જ પાછો આપવામાં આવી શકે છે:';

  @override
  String get refundPartialItem1 =>
      'સામાન પર વપરાશના નિશાન છે અથવા અમારા કારણે ન થયેલું નાનું નુકસાન છે';

  @override
  String get refundPartialItem2 => 'એક્સેસરીઝ, ટૅગ અથવા મૂળ પેકેજિંગ ગુમ છે';

  @override
  String get refundPartialItem3 =>
      'ઓર્ડરનો માત્ર એક ભાગ જ અસરગ્રસ્ત છે અથવા પાછો કરાયો છે';

  @override
  String get refundPartialItem4 =>
      'ઓર્ડર સાથે આવેલી મફત અથવા પ્રમોશનલ આઇટમ પાછી કરાઈ નથી';

  @override
  String get refundExchangeTitle => '9. રિપ્લેસમેન્ટ';

  @override
  String get refundExchangeContent =>
      'રિટર્ન કરતી વખતે તમે રિફંડને બદલે રિપ્લેસમેન્ટ માગી શકો છો. અમે એ જ સામાન ફરીથી મોકલીએ છીએ, સ્ટૉક મુજબ. ઉપલબ્ધ ન હોય તો રકમ તમારા Taksh વૉલેટમાં પાછી જમા કરવામાં આવે છે.';

  @override
  String get refundCancelTitle => '10. કૅન્સલેશન પૉલિસી';

  @override
  String get refundCancelContent =>
      'તમે ઓર્ડર ડિસ્પેચ થાય તે પહેલાં એપમાંથી અથવા અમારો સંપર્ક કરીને તેને રદ કરી શકો છો:\n\n• ડિસ્પેચ પહેલાં રદ કરવા પર કોઈ ચાર્જ નથી\n• પ્રીપેડ ઓર્ડરનું રિફંડ મૂળ પેમેન્ટ પદ્ધતિમાં સામાન્ય રીતે 5 થી 7 કામકાજના દિવસમાં થાય છે (તમારી બેંકનો સમય અલગ હોઈ શકે છે)\n• કૅશ ઑન ડિલિવરી ઓર્ડરમાં પાછી આપવાની કોઈ રકમ હોતી નથી\n• ડિસ્પેચ પછી ઓર્ડર રદ થઈ શકતો નથી, પરંતુ તમે આ પૉલિસી મુજબ તેને પાછો કરી શકો છો\n• જો ડિલિવરી વખતે ઓર્ડર લેવાની ના પાડવામાં આવે અથવા ખોટા સરનામાને કારણે ડિલિવરી ન થઈ શકે, તો ઓર્ડર રદ થઈ શકે છે અને રિફંડમાંથી ડિલિવરી ચાર્જ કાપી શકાય છે';

  @override
  String get refundContactTitle => '11. રિટર્ન માટે સંપર્ક';

  @override
  String get refundContactContent =>
      'રિટર્ન કે રિફંડમાં મદદ જોઈએ છે? તમારા ઓર્ડર નંબર સાથે અમને customersupport@takshallinone.in પર ઈમેલ કરો, અમે શક્ય તેટલો જલ્દી જવાબ આપીશું.\n\nઆ પૉલિસી ગ્રાહક સુરક્ષા અધિનિયમ, 2019 હેઠળ તમારા અધિકારોને અસર કરતી નથી.';

  @override
  String get refundSatisfactionTitle => 'અમે મદદ માટે અહીં છીએ';

  @override
  String get refundSatisfactionContent =>
      'જો તમારા ઓર્ડરમાં કંઈ બરાબર ન હોય, તો અમને જણાવો અને અમે તેને ઉકેલવા માટે તમારી સાથે કામ કરીશું.';

  @override
  String get privacyIntroTitle => 'પરિચય';

  @override
  String get privacyIntroContent =>
      'TAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED (\"Taksh\", \"અમે\") તમારી ગોપનીયતાનો આદર કરે છે. આ પૉલિસી જણાવે છે કે અમે અમારી મોબાઇલ એપ દ્વારા કયો વ્યક્તિગત ડેટા એકત્ર કરીએ છીએ, શા માટે કરીએ છીએ, તેનો ઉપયોગ, શેરિંગ અને સુરક્ષા કેવી રીતે કરીએ છીએ, અને તમારી પાસે કયા વિકલ્પો છે. આ માહિતી ટેકનોલોજી અધિનિયમ, 2000, IT (વાજબી સુરક્ષા પદ્ધતિઓ અને પ્રક્રિયાઓ) નિયમો, 2011 અને ડિજિટલ વ્યક્તિગત ડેટા સંરક્ષણ અધિનિયમ, 2023 મુજબ છે.';

  @override
  String get privacyAgreeContent =>
      'અમારી એપનો ઉપયોગ કરીને અને જ્યાં અમે માગીએ ત્યાં સંમતિ આપીને, તમે આ પૉલિસીમાં જણાવેલી પદ્ધતિઓ સાથે સંમત થાઓ છો.';

  @override
  String get privacyCollectTitle => '1. અમે કઈ માહિતી એકત્ર કરીએ છીએ';

  @override
  String get privacyCollectContent =>
      'અમે માત્ર એ જ માહિતી એકત્ર કરીએ છીએ જે એપ ચલાવવા અને તમારા ઓર્ડર પહોંચાડવા માટે જરૂરી છે:';

  @override
  String get privacyPersonalTitle => 'તમે આપો છો તે માહિતી';

  @override
  String get privacyPersonalContent =>
      '• નામ અને મોબાઇલ નંબર (OTP થી સાઇન ઇન માટે)\n• ઈમેલ સરનામું, જો તમે આપો\n• ડિલિવરી સરનામાં અને પિનકોડ\n• પ્રોફાઇલની જે વિગતો તમે ઉમેરવા માંગો';

  @override
  String get privacyUsageTitle => 'ડિવાઇસ અને વપરાશ ડેટા';

  @override
  String get privacyUsageContent =>
      '• ડિવાઇસની માહિતી (મૉડલ, ઑપરેટિંગ સિસ્ટમ, એપ વર્ઝન)\n• લોકેશન, માત્ર તમારી પરવાનગીથી, જેથી તમને શું ડિલિવર થઈ શકે છે તે બતાવી શકાય\n• સમસ્યાઓ ઠીક કરવા માટે ટેક્નિકલ લૉગ (જેમ કે એપ અમારા સર્વર સાથે વાત કરે ત્યારે આવતી ભૂલો)\n• ઓર્ડર અપડેટ મોકલવા માટે નોટિફિકેશન ટોકન';

  @override
  String get privacyTransactionTitle => 'ઓર્ડર અને પેમેન્ટ ડેટા';

  @override
  String get privacyTransactionContent =>
      '• ઓર્ડર, ડિલિવરી અને રિટર્નની વિગતો\n• પેમેન્ટની સ્થિતિ અને ટ્રાન્ઝેક્શન રેફરન્સ. કાર્ડ, UPI અને બેંક વિગતો અમારા પેમેન્ટ ગેટવે દ્વારા સંભાળવામાં આવે છે અને અમે તેને સ્ટોર કરતા નથી\n• રિટર્ન વિનંતી સાથે તમે અપલોડ કરેલા ફોટા\n• તમે આપેલા રિવ્યૂ અને રેટિંગ';

  @override
  String get privacyUseTitle =>
      '2. અમે તમારી માહિતીનો ઉપયોગ કેવી રીતે કરીએ છીએ';

  @override
  String get privacyUseContent => 'અમે તમારી માહિતીનો ઉપયોગ આ માટે કરીએ છીએ:';

  @override
  String get privacyUseItem1 => 'તમારું એકાઉન્ટ બનાવવા અને OTP થી ચકાસણી કરવા';

  @override
  String get privacyUseItem2 => 'તમારા ઓર્ડર પ્રોસેસ, ડિલિવર અને ટ્રૅક કરવા';

  @override
  String get privacyUseItem3 => 'પેમેન્ટ, કૅન્સલેશન, રિટર્ન અને રિફંડ સંભાળવા';

  @override
  String get privacyUseItem4 =>
      'ગ્રાહક સહાય આપવા અને તમારા પ્રશ્નોના જવાબ આપવા';

  @override
  String get privacyUseItem5 => 'ઓર્ડર અપડેટ અને મહત્વની સૂચનાઓ મોકલવા';

  @override
  String get privacyUseItem6 =>
      'તમારા સ્થળે ઉપલબ્ધ પ્રોડક્ટ અને ડિલિવરી વિકલ્પો બતાવવા';

  @override
  String get privacyUseItem7 =>
      'ઑફર અને પ્રમોશન મોકલવા, માત્ર તમારી સંમતિ હોય તો';

  @override
  String get privacyUseItem8 =>
      'એપને બહેતર અને સુરક્ષિત રાખવા, તેમજ છેતરપિંડી શોધવા અને રોકવા';

  @override
  String get privacyUseItem9 => 'કાનૂની જવાબદારીઓનું પાલન કરવા';

  @override
  String get privacySharingTitle => '3. માહિતી શેર કરવી';

  @override
  String get privacySharingContent =>
      'અમે તમારો વ્યક્તિગત ડેટા વેચતા નથી. અમે તેને માત્ર આ કિસ્સાઓમાં શેર કરીએ છીએ:';

  @override
  String get privacyProvidersTitle => 'સેવા પ્રદાતાઓ';

  @override
  String get privacyProvidersContent =>
      'પેમેન્ટ ગેટવે, SMS અને નોટિફિકેશન પ્રદાતાઓ, ક્લાઉડ હોસ્ટિંગ પ્રદાતાઓ, જે ગોપનીયતાની જવાબદારીઓ હેઠળ અમારા વતી ડેટા પ્રોસેસ કરે છે.';

  @override
  String get privacyPartnersTitle => 'વિક્રેતાઓ અને ડિલિવરી પાર્ટનર';

  @override
  String get privacyPartnersContent =>
      'વિક્રેતાઓ, ફુલફિલમેન્ટ સેન્ટર અને ડિલિવરી પાર્ટનરને તમારું નામ, સરનામું, ફોન નંબર અને ઓર્ડરની વિગતો માત્ર તમારો ઓર્ડર તૈયાર કરવા અને પહોંચાડવા માટે મળે છે.';

  @override
  String get privacyLegalTitle => 'કાનૂની જરૂરિયાતો';

  @override
  String get privacyLegalContent =>
      'જ્યારે કાયદો, કોર્ટનો આદેશ અથવા સરકારી સત્તાધિકારીની વિનંતી તેની માગ કરે, અથવા અમારા વપરાશકર્તાઓ અને Taksh ના અધિકારો અને સુરક્ષાના રક્ષણ માટે.';

  @override
  String get privacyTransferTitle => 'વ્યવસાય ટ્રાન્સફર';

  @override
  String get privacyTransferContent =>
      'જો Taksh નું અન્ય કોઈ વ્યવસાયમાં વિલીનીકરણ થાય અથવા તેનું અધિગ્રહણ થાય, તો તમારો ડેટા તેને ટ્રાન્સફર થઈ શકે છે, અને કોઈ અલગ પૉલિસી હેઠળ આવે તે પહેલાં અમે તમને જણાવીશું.';

  @override
  String get privacySecurityTitle => '4. ડેટા સુરક્ષા';

  @override
  String get privacySecurityContent =>
      'અમે તમારા ડેટાની સુરક્ષા માટે યોગ્ય ટેક્નિકલ અને સંસ્થાકીય ઉપાયો અપનાવીએ છીએ:\n\n• ટ્રાન્ઝિટમાં ડેટાનું એન્ક્રિપ્શન\n• ઍક્સેસ કંટ્રોલ અને ઑથેન્ટિકેશન\n• ઍક્સેસ માત્ર અધિકૃત કર્મચારીઓ સુધી મર્યાદિત\n• પેમેન્ટ સુરક્ષિત પેમેન્ટ ગેટવે દ્વારા સંભાળવામાં આવે છે';

  @override
  String get privacySecurityNote =>
      'ટ્રાન્સમિશન કે સ્ટોરેજની કોઈ પણ પદ્ધતિ 100% સુરક્ષિત નથી. કૃપા કરીને તમારો OTP ક્યારેય કોઈની સાથે શેર ન કરો.';

  @override
  String get privacyRightsTitle => '5. તમારા અધિકારો';

  @override
  String get privacyRightsContent => 'લાગુ કાયદાને આધીન, તમને આ અધિકારો છે:';

  @override
  String get privacyRightsItem1 =>
      'ઍક્સેસ: અમારી પાસે તમારો કયો વ્યક્તિગત ડેટા છે તે જાણવું';

  @override
  String get privacyRightsItem2 => 'સુધારો: ખોટા ડેટાને અપડેટ કે સુધારવો';

  @override
  String get privacyRightsItem3 =>
      'ડિલીટ કરવું: એપમાંથી અથવા અમને ઈમેલ કરીને તમારું એકાઉન્ટ અને ડેટા ડિલીટ કરાવવો';

  @override
  String get privacyRightsItem4 => 'કોઈ પણ સમયે સંમતિ પાછી ખેંચવી';

  @override
  String get privacyRightsItem5 => 'પ્રમોશનલ મેસેજમાંથી બહાર નીકળવું';

  @override
  String get privacyRightsItem6 =>
      'તમારા મૃત્યુ અથવા અસમર્થતાના કિસ્સામાં તમારા અધિકારોનો ઉપયોગ કરવા માટે કોઈ વ્યક્તિને નોમિનેટ કરવી';

  @override
  String get privacyRightsItem7 => 'અમારા ફરિયાદ અધિકારી પાસે ફરિયાદ નોંધાવવી';

  @override
  String get privacyCookiesTitle => '6. એપ પરવાનગીઓ';

  @override
  String get privacyCookiesContent =>
      'એપ આ પરવાનગીઓ માગી શકે છે:\n\n• લોકેશન: તમારી નજીક ડિલિવરીની ઉપલબ્ધતા બતાવવા માટે\n• નોટિફિકેશન: ઓર્ડર અપડેટ અને ઑફર માટે\n• કૅમેરા અને ફોટા: રિટર્ન વિનંતી અથવા પ્રોફાઇલમાં ફોટો ઉમેરવા માટે\n\nતમે ડિવાઇસ સેટિંગ્સમાં કોઈ પણ પરવાનગી બદલી શકો છો. તેના વિના કેટલીક સુવિધાઓ કામ ન કરી શકે.';

  @override
  String get privacyLinksTitle => '7. થર્ડ-પાર્ટી લિંક';

  @override
  String get privacyLinksContent =>
      'એપમાં થર્ડ-પાર્ટી વેબસાઇટ અથવા સેવાઓની લિંક હોઈ શકે છે. તેમની ગોપનીયતા પદ્ધતિઓ માટે અમે જવાબદાર નથી, તેથી કૃપા કરીને તેમની પૉલિસી વાંચો.';

  @override
  String get privacyChildrenTitle => '8. બાળકોની ગોપનીયતા';

  @override
  String get privacyChildrenContent =>
      'અમારી સેવા 18 વર્ષ અને તેથી વધુ ઉંમરના લોકો માટે છે. અમે માતા-પિતા અથવા વાલીની સંમતિ વિના જાણીજોઈને બાળકોનો વ્યક્તિગત ડેટા એકત્ર કરતા નથી. જો તમને લાગે કે કોઈ બાળકે અમને ડેટા આપ્યો છે, તો કૃપા કરીને અમારો સંપર્ક કરો, અમે તેને ડિલીટ કરી દઈશું.';

  @override
  String get privacyRetentionTitle => '9. ડેટા જાળવણી';

  @override
  String get privacyRetentionContent =>
      'જ્યાં સુધી તમારું એકાઉન્ટ સક્રિય છે અને અમારી સેવાઓ આપવા માટે જરૂરી છે ત્યાં સુધી અમે તમારો ડેટા રાખીએ છીએ. ત્યાર પછી અમે માત્ર એ જ રાખીએ છીએ જે કાયદા મુજબ જરૂરી છે, જેમ કે ઇન્વૉઇસ અને ટ્રાન્ઝેક્શન રેકૉર્ડ, અથવા વિવાદ ઉકેલવા માટે જરૂરી છે. પછી તેને ડિલીટ અથવા અનામી કરી દેવામાં આવે છે. જો તમે એપમાં તમારું એકાઉન્ટ ડિલીટ કરો (પ્રોફાઇલ > એકાઉન્ટ ડિલીટ કરો), તો અમે તમારી પ્રોફાઇલ, સેવ કરેલાં સરનામાં અને બેંક વિગતો દૂર કરીએ છીએ અને તમારું નામ તથા મોબાઇલ નંબર અનામી કરીએ છીએ; ઓર્ડર અને ઇન્વૉઇસ રેકૉર્ડ કાયદા મુજબ તમારા નામ વિના રાખવામાં આવે છે.';

  @override
  String get privacyInternationalTitle => '10. ડેટા સ્ટોરેજ અને ટ્રાન્સફર';

  @override
  String get privacyInternationalContent =>
      'અમારા સેવા પ્રદાતાઓ ડેટાને ભારતની અંદર અથવા બહારના સર્વર પર સ્ટોર અથવા પ્રોસેસ કરી શકે છે. જ્યાં ડેટા ભારતની બહાર પ્રોસેસ થાય છે, ત્યાં અમે કાયદા મુજબ તેની સુરક્ષા સુનિશ્ચિત કરવા પગલાં લઈએ છીએ.';

  @override
  String get privacyChangesTitle => '11. આ પૉલિસીમાં ફેરફાર';

  @override
  String get privacyChangesContent =>
      'અમે સમયાંતરે આ પૉલિસી અપડેટ કરી શકીએ છીએ. નવું વર્ઝન નવી \"છેલ્લે અપડેટ\" તારીખ સાથે એપમાં બતાવવામાં આવશે.';

  @override
  String get privacyContactTitle => '12. સંપર્ક અને ફરિયાદ અધિકારી';

  @override
  String get privacyContactContent =>
      'તમારા ડેટા સંબંધિત પ્રશ્નો, વિનંતીઓ અથવા ફરિયાદો માટે અમારા ફરિયાદ અધિકારીનો સંપર્ક કરો:\n\nફરિયાદ અધિકારી\nTAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED\nઈમેલ: customersupport@takshallinone.in\nસરનામું: ભોપાલ, મધ્ય પ્રદેશ, ભારત\n\nઅમે 48 કલાકમાં વિનંતી મળ્યાની પુષ્ટિ કરીએ છીએ અને એક મહિનામાં તેનું નિરાકરણ કરવાનો પ્રયાસ કરીએ છીએ.';

  @override
  String get privacyMattersTitle => 'તમારી ગોપનીયતા મહત્વની છે';

  @override
  String get privacyMattersContent =>
      'અમે તમારો ડેટા જવાબદારીપૂર્વક અને માત્ર અહીં જણાવેલા હેતુઓ માટે જ સંભાળીએ છીએ.';

  @override
  String get ourStoryContent =>
      'Taksh એ TAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED દ્વારા સંચાલિત શૉપિંગ એપ છે, જે રોજબરોજનો સામાન તમારા ઘર સુધી ઝડપથી અને ભરોસાપૂર્વક પહોંચાડવા માટે બનાવવામાં આવી છે. અમે સ્થાનિક વિક્રેતાઓ અને ફુલફિલમેન્ટ સેન્ટર સાથે કામ કરીએ છીએ, જેથી તમે પસંદગીના વિસ્તારોમાં 30 મિનિટમાં એક્સપ્રેસ ડિલિવરી, નેક્સ્ટ-ડે ડિલિવરી અથવા સ્ટાન્ડર્ડ ડિલિવરી પસંદ કરી શકો, અને ઑનલાઇન અથવા જ્યાં ઉપલબ્ધ હોય ત્યાં કૅશ ઑન ડિલિવરીથી પેમેન્ટ કરી શકો.';

  @override
  String get ourMissionContent =>
      'રોજની ખરીદીને સરળ, ઝડપી અને ભરોસાપાત્ર બનાવવી, સ્પષ્ટ કિંમતો, અસલી પ્રોડક્ટ અને પ્રામાણિક સેવા સાથે, અને સ્થાનિક વ્યવસાયોને ટેકો આપતાં.';

  @override
  String get ourVisionContent =>
      'એવી શૉપિંગ એપ બનવું કે જેના પર સમગ્ર ભારતના લોકો પોતાની રોજિંદી જરૂરિયાતો માટે ભરોસો કરે, જ્યાં તેઓ જે ઇચ્છે તે મેળવી શકે અને જ્યારે જરૂર હોય ત્યારે મેળવી શકે.';

  @override
  String get trustTransparencyDesc =>
      'દરેક પગલે સ્પષ્ટ કિંમતો, સ્પષ્ટ નીતિઓ અને પ્રામાણિક વાતચીત.';

  @override
  String get qualityFirstDesc =>
      'અમે વિક્રેતાઓ અને પાર્ટનર સાથે મળીને અસલી અને સારી સ્થિતિવાળી પ્રોડક્ટ આપવાનો પ્રયાસ કરીએ છીએ.';

  @override
  String get customerCentricityDesc =>
      'અમારા ગ્રાહકો અમારા દરેક કામના કેન્દ્રમાં છે. તમારા પ્રતિભાવથી અમે વધુ સારા બનીએ છીએ.';

  @override
  String get sustainabilityDesc =>
      'અમે સ્થાનિક વિક્રેતાઓ અને ફુલફિલમેન્ટ સેન્ટર સાથે કામ કરીએ છીએ જેથી ડિલિવરી ઝડપી થાય અને સ્થાનિક વ્યવસાયોને ટેકો મળે.';

  @override
  String get innovationDesc =>
      'ખરીદી સરળ બનાવવા માટે અમે અમારી એપ અને સેવાઓને સતત બહેતર બનાવતા રહીએ છીએ.';

  @override
  String get whatWeOfferContent =>
      '• પ્રોડક્ટની વિશાળ શ્રેણી: મંજૂર વિક્રેતાઓ પાસેથી ઘણી કૅટેગરીમાં વધતી પસંદગી\n\n• અનુકૂળ ડિલિવરી: પસંદગીના વિસ્તારોમાં ઝડપી ડિલિવરી (સમય અંદાજિત છે), નેક્સ્ટ-ડે અને સ્ટાન્ડર્ડ ડિલિવરી\n\n• સુરક્ષિત પેમેન્ટ: સુરક્ષિત પેમેન્ટ ગેટવે દ્વારા ઑનલાઇન પેમેન્ટ કરો, અથવા જ્યાં ઉપલબ્ધ હોય ત્યાં કૅશ ઑન ડિલિવરી પસંદ કરો\n\n• સરળ રિટર્ન: રિટર્ન સમયગાળામાં પાત્ર આઇટમ માટે એપમાં રિટર્ન કરો\n\n• સહાય: અમને ગમે ત્યારે લખો, અમે તમને જવાબ આપીશું';

  @override
  String get emailLabel => 'ઈમેલ';

  @override
  String get addressLabel => 'સરનામું';

  @override
  String get addressValue => 'ભોપાલ, મધ્ય પ્રદેશ, ભારત';

  @override
  String get updateProfileTitle => 'પ્રોફાઇલ અપડેટ કરો';

  @override
  String get firstName => 'પ્રથમ નામ';

  @override
  String get lastName => 'અટક';

  @override
  String get mobileLabel => 'મોબાઇલ';

  @override
  String get saveDetails => 'વિગતો સેવ કરો';

  @override
  String get enterValidName => 'કૃપા કરીને માન્ય નામ દાખલ કરો';

  @override
  String get joinDeliveryManTitle => 'ડિલિવરી મૅન તરીકે જોડાઓ';

  @override
  String get fillDetailsDelivery =>
      'ડિલિવરી પાર્ટનર તરીકે જોડાવા માટે તમારી વિગતો ભરો';

  @override
  String get nameLabel => 'નામ';

  @override
  String get nameRequired => 'નામ જરૂરી છે';

  @override
  String get mobileRequired => 'મોબાઇલ નંબર જરૂરી છે';

  @override
  String get emailRequired => 'ઈમેલ જરૂરી છે';

  @override
  String get pincodeLabel => 'પિનકોડ';

  @override
  String get pincodeInvalidLength => 'પિનકોડ 6 અંકનો હોવો જોઈએ';

  @override
  String get pincodeInvalidFormat => 'પિનકોડમાં માત્ર નંબર હોવા જોઈએ';

  @override
  String get descriptionLabel => 'વર્ણન';

  @override
  String get descriptionRequired => 'વર્ણન જરૂરી છે';

  @override
  String get submitRequest => 'વિનંતી મોકલો';

  @override
  String get requiredFieldsNote => '* જરૂરી ફીલ્ડ';

  @override
  String fillDetailsRequest(String type) {
    return '$type ની વિનંતી કરવા માટે તમારી વિગતો ભરો';
  }

  @override
  String get invalidEmail => 'માન્ય ઈમેલ સરનામું દાખલ કરો';

  @override
  String get passwordRequired => 'પાસવર્ડ જરૂરી છે';

  @override
  String get passwordMinLength => 'પાસવર્ડ ઓછામાં ઓછો 8 અક્ષરનો હોવો જોઈએ';

  @override
  String get passwordComplexity =>
      'પાસવર્ડમાં અપરકેસ, લોઅરકેસ અને નંબર હોવા જોઈએ';

  @override
  String get confirmPasswordRequired => 'પાસવર્ડની પુષ્ટિ જરૂરી છે';

  @override
  String get passwordsDoNotMatch => 'પાસવર્ડ મેળ ખાતા નથી';

  @override
  String get nameMinLength => 'નામ ઓછામાં ઓછું 2 અક્ષરનું હોવું જોઈએ';

  @override
  String get appDevelopment => 'એપ ડેવલપમેન્ટ';

  @override
  String get webDevelopment => 'વેબ ડેવલપમેન્ટ';

  @override
  String get orderSummary => 'ઓર્ડર સારાંશ';

  @override
  String get subtotal => 'પેટા સરવાળો';

  @override
  String get deliveryCharges => 'ડિલિવરી ચાર્જ';

  @override
  String get platformFee => 'પ્લેટફોર્મ ફી';

  @override
  String get takshCharge => 'Taksh ચાર્જ';

  @override
  String get quickDeliveryFee => 'ક્વિક ડિલિવરી ફી';

  @override
  String get cgst => 'CGST';

  @override
  String get sgst => 'SGST';

  @override
  String get discountLabel => 'ડિસ્કાઉન્ટ';

  @override
  String get otherCharges => 'અન્ય ચાર્જ';

  @override
  String get free => 'મફત';

  @override
  String get totalAmount => 'કુલ રકમ';

  @override
  String get returnOrder => 'ઓર્ડર પાછો આપો';

  @override
  String get needHelp => 'મદદ જોઈએ છે';

  @override
  String get orderIssues => 'શું તમને આ ઓર્ડરમાં કોઈ સમસ્યા છે?';

  @override
  String get chatWithUs => 'અમારી સાથે ચૅટ કરો';

  @override
  String get sendEmail => 'અમને ઈમેલ મોકલો';

  @override
  String get returnFunctionalityComing =>
      'રિટર્નની સુવિધા જલ્દી ઉપલબ્ધ થશે. મદદ માટે તમે સપોર્ટનો સંપર્ક કરી શકો છો.';

  @override
  String get noCategoriesAvailable => 'કોઈ કૅટેગરી ઉપલબ્ધ નથી';

  @override
  String get description => 'વર્ણન';

  @override
  String get similarProducts => 'સમાન પ્રોડક્ટ';

  @override
  String get selectVariant => 'વેરિઅન્ટ પસંદ કરો';

  @override
  String get ratings => 'રેટિંગ';

  @override
  String get failedToLoadProduct => 'પ્રોડક્ટ લોડ કરી શકાઈ નથી';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get searching => 'શોધી રહ્યા છીએ...';

  @override
  String get recentSearches => 'તાજેતરની શોધ';

  @override
  String typeMinCharsToSearch(int count) {
    return 'શોધ શરૂ કરવા માટે ઓછામાં ઓછા $count અક્ષર ટાઇપ કરો';
  }

  @override
  String get inStock => 'સ્ટૉકમાં છે';

  @override
  String get outOfStock => 'સ્ટૉકમાં નથી';

  @override
  String get checkout => 'ચેકઆઉટ';

  @override
  String get deliveryOptions => 'ડિલિવરી વિકલ્પો';

  @override
  String get priceDetails => 'કિંમતની વિગતો';

  @override
  String get placeOrder => 'ઓર્ડર કરો';

  @override
  String get proceedToPay => 'પેમેન્ટ માટે આગળ વધો';

  @override
  String get addAddress => 'સરનામું ઉમેરો';

  @override
  String get loadingOrderDetails => 'ઓર્ડરની વિગતો લોડ થઈ રહી છે...';

  @override
  String get addAddressToContinue =>
      'આગળ વધવા માટે કૃપા કરીને ડિલિવરી સરનામું ઉમેરો';

  @override
  String get paymentSuccess => 'પેમેન્ટ સફળ';

  @override
  String get paymentFailed => 'પેમેન્ટ નિષ્ફળ';

  @override
  String get orderPlacedSuccessfully => 'તમારો ઓર્ડર સફળતાપૂર્વક થઈ ગયો!';

  @override
  String get somethingWentWrongPayment => 'તમારા પેમેન્ટમાં કંઈક ખોટું થયું';

  @override
  String get viewOrder => 'ઓર્ડર જુઓ';

  @override
  String get continueShopping => 'ખરીદી ચાલુ રાખો';

  @override
  String get selectAddress => 'સરનામું પસંદ કરો';

  @override
  String get myAddresses => 'મારાં સરનામાં';

  @override
  String get noAddressesSaved => 'કોઈ સરનામું સેવ કરેલું નથી';

  @override
  String get addFirstAddress => 'શરૂ કરવા માટે તમારું પહેલું સરનામું ઉમેરો';

  @override
  String get deleteAddress => 'સરનામું ડિલીટ કરો';

  @override
  String get deleteAddressConfirm =>
      'શું તમે ખરેખર આ સરનામું ડિલીટ કરવા માંગો છો? આ ક્રિયા પાછી ફેરવી શકાશે નહીં.';

  @override
  String get setDefault => 'ડિફૉલ્ટ સેટ કરો';

  @override
  String get addNewAddress => 'નવું સરનામું ઉમેરો';

  @override
  String get editAddress => 'સરનામું બદલો';

  @override
  String get selectLocationOnMap => 'મૅપ પર લોકેશન પસંદ કરો';

  @override
  String get locationSelected => 'લોકેશન પસંદ થયું';

  @override
  String get tapToPickLocation => 'મૅપ પર લોકેશન પસંદ કરવા ટૅપ કરો';

  @override
  String get addressType => 'સરનામાનો પ્રકાર';

  @override
  String get recipientName => 'મેળવનારનું નામ';

  @override
  String get enterRecipientName => 'મેળવનારનું પૂરું નામ દાખલ કરો';

  @override
  String get labelOther => 'લેબલ (જેમ કે, મિત્રનું ઘર)';

  @override
  String get enterLabel => 'આ સરનામા માટે લેબલ દાખલ કરો';

  @override
  String get houseFlatNo => 'ઘર/ફ્લેટ/બ્લોક નંબર';

  @override
  String get enterHouseNo => 'ઘર અથવા ફ્લેટ નંબર દાખલ કરો';

  @override
  String get landmarkOptional => 'લેન્ડમાર્ક (વૈકલ્પિક)';

  @override
  String get landmarkHint => 'ઉદાહરણ: સિટી મૉલ પાસે';

  @override
  String get city => 'શહેર';

  @override
  String get enterCity => 'શહેર દાખલ કરો';

  @override
  String get state => 'રાજ્ય';

  @override
  String get enterState => 'રાજ્ય દાખલ કરો';

  @override
  String get pincode => 'પિનકોડ';

  @override
  String get enterPincode => 'પિનકોડ દાખલ કરો';

  @override
  String get pincodeLengthError => 'પિનકોડ 6 અંકનો હોવો જોઈએ';

  @override
  String get setAsDefaultAddress => 'ડિફૉલ્ટ સરનામા તરીકે સેટ કરો';

  @override
  String get setAsDefaultSubtitle =>
      'ડિલિવરી માટે આ સરનામું ડિફૉલ્ટ રીતે વપરાશે';

  @override
  String get updateAddress => 'સરનામું અપડેટ કરો';

  @override
  String get saveAddress => 'સરનામું સેવ કરો';

  @override
  String get pleaseEnterRecipientName => 'કૃપા કરીને મેળવનારનું નામ દાખલ કરો';

  @override
  String get pleaseEnterHouseNo => 'કૃપા કરીને ઘર/ફ્લેટ નંબર દાખલ કરો';

  @override
  String get required => 'જરૂરી';

  @override
  String get pleaseSelectLocation => 'કૃપા કરીને નકશા પર સ્થાન પસંદ કરો';

  @override
  String get ourStory => 'અમારી કહાની';

  @override
  String get ourMission => 'અમારું મિશન';

  @override
  String get ourVision => 'અમારું વિઝન';

  @override
  String get ourCoreValues => 'અમારા મુખ્ય મૂલ્યો';

  @override
  String get trustTransparency => 'વિશ્વાસ અને પારદર્શિતા';

  @override
  String get qualityFirst => 'ગુણવત્તા પહેલા';

  @override
  String get customerCentricity => 'ગ્રાહક સર્વોપરી';

  @override
  String get sustainability => 'સ્થાનિક પહેલા';

  @override
  String get innovation => 'નવીનતા';

  @override
  String get whatWeOffer => 'અમે શું આપીએ છીએ';

  @override
  String get ourImpact => 'Taksh પરથી ખરીદી શા માટે કરવી';

  @override
  String get aboutHighlightLocal => 'સ્થાનિક વિક્રેતાઓ';

  @override
  String get aboutHighlightReturns => 'સરળ રિટર્ન';

  @override
  String get aboutHighlightCod => 'કૅશ ઑન ડિલિવરી';

  @override
  String get aboutHighlightPayments => 'સુરક્ષિત પેમેન્ટ';

  @override
  String get aboutHighlightDelivery => 'અનુકૂળ ડિલિવરી';

  @override
  String get aboutHighlightExpress => 'પસંદગીના વિસ્તારોમાં ઝડપી ડિલિવરી';

  @override
  String get happyCustomers => 'ખુશ ગ્રાહકો';

  @override
  String get products => 'પ્રોડક્ટ્સ';

  @override
  String get brands => 'બ્રાન્ડ્સ';

  @override
  String get cities => 'શહેરો';

  @override
  String get rating => 'રેટિંગ';

  @override
  String get getInTouch => 'સંપર્ક કરો';

  @override
  String redirectingToCart(String seconds) {
    return '$seconds સેકન્ડમાં કાર્ટ પર લઈ જવાઈ રહ્યા છો';
  }

  @override
  String errorCode(String code) {
    return 'એરર કોડ: $code';
  }

  @override
  String get backToHome => 'હોમ પર પાછા જાઓ';

  @override
  String get orderNumberLabel => 'ઓર્ડર નંબર';

  @override
  String get searchForProducts => 'પ્રોડક્ટ્સ શોધો';

  @override
  String get searchForProductsHint => 'પ્રોડક્ટ્સ શોધો';

  @override
  String get noResultsFound => 'કોઈ પરિણામ મળ્યું નથી';

  @override
  String get noProductsFound => 'કોઈ પ્રોડક્ટ મળી નથી';

  @override
  String get edit => 'એડિટ કરો';

  @override
  String get search => 'શોધો';

  @override
  String get productDetails => 'પ્રોડક્ટની વિગતો';

  @override
  String get searchProducts => 'પ્રોડક્ટ્સ શોધો';

  @override
  String get quick => 'ક્વિક';

  @override
  String get services => 'સેવાઓ';

  @override
  String get helpSupport => 'મદદ અને સપોર્ટ';

  @override
  String get standard => 'સ્ટાન્ડર્ડ';

  @override
  String get failedToLoadAddresses => 'સરનામાં લોડ કરી શકાયા નથી';

  @override
  String get couldNotDeleteAddress =>
      'સરનામું ડિલીટ કરી શકાયું નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get couldNotUpdateAddress =>
      'સરનામું અપડેટ કરી શકાયું નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get couldNotAddAddress =>
      'સરનામું ઉમેરી શકાયું નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get couldNotSetDefaultAddress =>
      'ડિફૉલ્ટ સરનામું સેટ કરી શકાયું નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get delete => 'ડિલીટ કરો';

  @override
  String get maybeLater => 'પછી ક્યારેક';

  @override
  String get enable => 'ચાલુ કરો';

  @override
  String get enableLocation => 'લોકેશન ચાલુ કરો';

  @override
  String get home => 'હોમ';

  @override
  String get locationEnabledMessage =>
      'લોકેશન ચાલુ થયું! નજીકની દુકાનો બતાવી રહ્યા છીએ...';

  @override
  String get nearbyStores => 'નજીકની દુકાનો';

  @override
  String get findNearbyStores => 'નજીકની દુકાનો શોધો';

  @override
  String get loadingNearbyStores => 'નજીકની દુકાનો લોડ થઈ રહી છે...';

  @override
  String get skipForNow => 'હમણાં છોડો';

  @override
  String get useCurrentLocation => 'હાલનું લોકેશન વાપરો';

  @override
  String get autoDetectLocation => 'તમારું ડિલિવરી સરનામું આપમેળે શોધો';

  @override
  String get yourAppContent => 'તમારી ઍપ સામગ્રી';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get locationServices => 'લોકેશન સેવાઓ';

  @override
  String get currentLocation => 'હાલનું લોકેશન';

  @override
  String get disableLocation => 'લોકેશન બંધ કરો';

  @override
  String get ok => 'ઠીક છે';

  @override
  String get locationAccess => 'લોકેશન ઍક્સેસ';

  @override
  String get notNow => 'હમણાં નહીં';

  @override
  String get allow => 'મંજૂરી આપો';

  @override
  String get locationPermissionRequired => 'લોકેશન પરવાનગી જરૂરી છે';

  @override
  String get openSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get permissionPermanentlyDenied => 'પરવાનગી કાયમ માટે નકારવામાં આવી';

  @override
  String get appSettings => 'ઍપ સેટિંગ્સ';

  @override
  String get locationServicesDisabled => 'લોકેશન સેવાઓ બંધ છે';

  @override
  String get allowLocationAccess => 'લોકેશન ઍક્સેસની મંજૂરી આપો';

  @override
  String get permissionUIComponents => 'લોકેશન પરવાનગી UI ઘટકો';

  @override
  String get showBottomSheet => 'બોટમ શીટ બતાવો';

  @override
  String get showRationaleDialog => 'કારણ સમજાવતો ડાયલોગ બતાવો';

  @override
  String get showSettingsDialog => 'સેટિંગ્સ ડાયલોગ બતાવો';

  @override
  String get requestPermissionFullFlow => 'પરવાનગી માંગો (સંપૂર્ણ પ્રક્રિયા)';

  @override
  String get getCurrentLocation => 'હાલનું લોકેશન મેળવો';

  @override
  String get locationPermissionGranted => 'લોકેશન પરવાનગી મળી ગઈ';

  @override
  String get grantLocationPermission => 'લોકેશન પરવાનગી આપો';

  @override
  String get dataAlreadyLoaded => 'અપ ટુ ડેટ';

  @override
  String get searchSavedAddresses => 'સેવ કરેલાં સરનામાં શોધો';

  @override
  String get searchCategories => 'કેટેગરી શોધો...';

  @override
  String get searchRestaurantsDishes =>
      'પ્રોડક્ટ્સ, બ્રાન્ડ્સ અને સેવાઓ શોધો...';

  @override
  String get searchAreaStreetName => 'વિસ્તાર, શેરીનું નામ શોધો...';

  @override
  String get joinAsVendorTitle => 'વિક્રેતા તરીકે જોડાઓ';

  @override
  String get vendorFillDetails =>
      'તમારી વિક્રેતા દુકાનની વિગતો ભરો. જરૂરી ફીલ્ડ * વડે દર્શાવેલ છે';

  @override
  String get vendorShopDetails => 'દુકાનની વિગતો';

  @override
  String get vendorShopDetailsSubtitle => 'તમારી દુકાનની માહિતી દાખલ કરો';

  @override
  String get vendorOwnerDetails => 'માલિકની વિગતો';

  @override
  String get vendorOwnerDetailsSubtitle => 'માલિકની માહિતી દાખલ કરો';

  @override
  String get vendorDocuments => 'દસ્તાવેજો';

  @override
  String get vendorDocumentsSubtitle => 'ચકાસણી માટે જરૂરી દસ્તાવેજો અપલોડ કરો';

  @override
  String get vendorShopName => 'દુકાનનું નામ';

  @override
  String get vendorShopNameHint => 'દુકાનનું નામ દાખલ કરો';

  @override
  String get vendorShopAddress => 'દુકાનનું સરનામું';

  @override
  String get vendorShopAddressHint => 'દુકાનનું પૂરું સરનામું દાખલ કરો';

  @override
  String get vendorShopPincode => 'દુકાનનો પિનકોડ';

  @override
  String get vendorShopPincodeHint => '6 અંકનો પિનકોડ દાખલ કરો';

  @override
  String get vendorShopLocation => 'દુકાનનું લોકેશન *';

  @override
  String get vendorShopImages => 'દુકાનના ફોટા *';

  @override
  String get vendorShopImagesSubtitle => 'દુકાનના 5 સુધી ફોટા અપલોડ કરો';

  @override
  String get vendorOwnerName => 'માલિકનું નામ';

  @override
  String get vendorOwnerNameHint => 'માલિકનું પૂરું નામ દાખલ કરો';

  @override
  String get vendorOwnerAddress => 'માલિકનું સરનામું';

  @override
  String get vendorOwnerAddressHint => 'માલિકનું પૂરું સરનામું દાખલ કરો';

  @override
  String get vendorOwnerPincode => 'માલિકનો પિનકોડ';

  @override
  String get vendorOwnerPincodeHint => '6 અંકનો પિનકોડ દાખલ કરો';

  @override
  String get vendorOwnerLocation => 'માલિકનું લોકેશન *';

  @override
  String get vendorMobileNumber => 'મોબાઇલ નંબર';

  @override
  String get vendorMobileNumberHint => '10 અંકનો મોબાઇલ નંબર દાખલ કરો';

  @override
  String get vendorEmailId => 'ઇમેઇલ ID';

  @override
  String get vendorEmailIdHint => 'ઇમેઇલ સરનામું દાખલ કરો';

  @override
  String get vendorOwnerImages => 'માલિકના ફોટા *';

  @override
  String get vendorOwnerImagesSubtitle => 'માલિકના 2 સુધી ફોટા અપલોડ કરો';

  @override
  String get vendorPickLocation => 'નકશા પરથી લોકેશન પસંદ કરો';

  @override
  String get vendorAadharCard => 'આધાર કાર્ડ';

  @override
  String get vendorPanCard => 'PAN કાર્ડ';

  @override
  String get vendorBankAccount => 'બેંક ખાતું';

  @override
  String get vendorGstNumber => 'GST નંબર';

  @override
  String get vendorNonGstCertificate => 'નોન GST પ્રમાણપત્ર';

  @override
  String get vendorNonGstCertificateSubtitle => 'નોન GST પ્રમાણપત્ર અપલોડ કરો';

  @override
  String get vendorMsmeCertificate => 'MSME પ્રમાણપત્ર';

  @override
  String get vendorMsmeCertificateSubtitle =>
      'MSME પ્રમાણપત્ર અપલોડ કરો (જો લાગુ પડતું હોય)';

  @override
  String get vendorFssaiCertificate => 'FSSAI પ્રમાણપત્ર *';

  @override
  String get vendorFssaiCertificateSubtitle =>
      'ખાદ્ય વ્યવસાયો માટે FSSAI લાઇસન્સ અપલોડ કરો';

  @override
  String get vendorShopAgreement => 'દુકાનનો કરાર';

  @override
  String get vendorShopAgreementSubtitle => 'દુકાનનો કરાર અપલોડ કરો (વૈકલ્પિક)';

  @override
  String get vendorSubmitApplication => 'અરજી સબમિટ કરો';

  @override
  String get vendorAadharDetails => 'આધારની વિગતો';

  @override
  String get vendorAadharNumber => 'આધાર નંબર *';

  @override
  String get vendorAadharNumberHint => '12 અંકનો આધાર નંબર દાખલ કરો';

  @override
  String get vendorAadharDocument => 'આધાર નંબર દસ્તાવેજ *';

  @override
  String get vendorPanDetails => 'PAN વિગતો';

  @override
  String get vendorPanCardNumber => 'PAN કાર્ડ નંબર *';

  @override
  String get vendorPanCardNumberHint =>
      'PAN કાર્ડ નંબર દાખલ કરો (જેમ કે, ABCDE1234F)';

  @override
  String get vendorPanDocument => 'PAN કાર્ડ નંબર દસ્તાવેજ *';

  @override
  String get vendorBankDetails => 'બેંકની વિગતો';

  @override
  String get vendorAccountNumber => 'ખાતા નંબર *';

  @override
  String get vendorAccountNumberHint => 'બેંક ખાતા નંબર દાખલ કરો';

  @override
  String get vendorIfscCode => 'IFSC કોડ *';

  @override
  String get vendorIfscCodeHint => 'IFSC કોડ દાખલ કરો';

  @override
  String get vendorAccountHolderName => 'ખાતાધારકનું નામ *';

  @override
  String get vendorAccountHolderNameHint => 'ખાતાધારકનું નામ દાખલ કરો';

  @override
  String get vendorBankName => 'બેંકનું નામ *';

  @override
  String get vendorBankNameHint => 'બેંકનું નામ દાખલ કરો (વૈકલ્પિક)';

  @override
  String get vendorBranchName => 'શાખાનું નામ';

  @override
  String get vendorBranchNameHint => 'શાખાનું નામ દાખલ કરો (વૈકલ્પિક)';

  @override
  String get vendorUploadBankProof => 'બેંક પુરાવો અપલોડ કરો';

  @override
  String get vendorUploadBankProofSubtitle =>
      'બેંક પાસબુક અથવા રદ કરેલો ચેક અપલોડ કરો';

  @override
  String get vendorBankDocument => 'બેંક દસ્તાવેજ *';

  @override
  String get vendorGstDetails => 'GST વિગતો';

  @override
  String get vendorGstNumberLabel => 'GST નંબર *';

  @override
  String get vendorGstNumberHint => '15 અંકનો GST નંબર દાખલ કરો';

  @override
  String get vendorGstDocument => 'GST નંબર દસ્તાવેજ *';

  @override
  String get vendorSaveAndVerify => 'સેવ કરો અને ચકાસો';

  @override
  String get vendorUploadDocument => 'દસ્તાવેજ અપલોડ કરો';

  @override
  String get vendorUploadDocumentHint => 'PDF, JPG, PNG (મહત્તમ 5MB)';

  @override
  String get vendorAddImage => 'ઉમેરો';

  @override
  String get vendorJoinSuccess => 'વિક્રેતા અરજી સફળતાપૂર્વક સબમિટ થઈ!';

  @override
  String get vendorShopNameRequired => 'દુકાનનું નામ જરૂરી છે';

  @override
  String get vendorShopLocationRequired => 'દુકાનનું લોકેશન જરૂરી છે';

  @override
  String get vendorShopImagesRequired => 'દુકાનનો ઓછામાં ઓછો એક ફોટો જરૂરી છે';

  @override
  String get vendorOwnerLocationRequired => 'માલિકનું લોકેશન જરૂરી છે';

  @override
  String get vendorOwnerImagesRequired => 'માલિકનો ઓછામાં ઓછો એક ફોટો જરૂરી છે';

  @override
  String get vendorOwnerImageRequired => 'માલિકનો ફોટો જરૂરી છે';

  @override
  String get vendorVendorDetails => 'વિક્રેતાની વિગતો';

  @override
  String get vendorVendorDetailsSubtitle =>
      'તમારી વિક્રેતા નોંધણીની વિગતો દાખલ કરો';

  @override
  String get vendorVendorName => 'વિક્રેતાનું નામ';

  @override
  String get vendorVendorNameHint => 'વિક્રેતા/સ્ટોરનું નામ દાખલ કરો';

  @override
  String get vendorVendorNameRequired => 'વિક્રેતાનું નામ જરૂરી છે';

  @override
  String get vendorAddress => 'સરનામું';

  @override
  String get vendorAddressHint => 'વિક્રેતાનું સરનામું દાખલ કરો';

  @override
  String get vendorAddressRequired => 'સરનામું જરૂરી છે';

  @override
  String get vendorPincode => 'પિનકોડ';

  @override
  String get vendorPincodeHint => 'પિનકોડ દાખલ કરો';

  @override
  String get vendorPincodeRequired => 'પિનકોડ જરૂરી છે';

  @override
  String get vendorStateId => 'રાજ્ય';

  @override
  String get vendorStateIdHint => 'રાજ્ય ID દાખલ કરો';

  @override
  String get vendorStateIdRequired => 'રાજ્ય જરૂરી છે';

  @override
  String get vendorCityId => 'શહેર';

  @override
  String get vendorCityIdHint => 'શહેર ID દાખલ કરો';

  @override
  String get vendorCityIdRequired => 'શહેર જરૂરી છે';

  @override
  String get vendorOwnerImage => 'માલિકનો ફોટો *';

  @override
  String get vendorOwnerImageSubtitle => 'માલિકનો ફોટો અપલોડ કરો';

  @override
  String get vendorShopAddressRequired => 'દુકાનનું સરનામું જરૂરી છે';

  @override
  String get vendorShopPincodeRequired => 'દુકાનનો પિનકોડ જરૂરી છે';

  @override
  String get vendorOwnerNameRequired => 'માલિકનું નામ જરૂરી છે';

  @override
  String get vendorOwnerAddressRequired => 'માલિકનું સરનામું જરૂરી છે';

  @override
  String get vendorOwnerPincodeRequired => 'માલિકનો પિનકોડ જરૂરી છે';

  @override
  String get vendorMobileNumberRequired => 'મોબાઇલ નંબર જરૂરી છે';

  @override
  String get vendorEmailRequired => 'ઈમેલ જરૂરી છે';

  @override
  String get vendorAadhaarNumberRequired => 'આધાર નંબર જરૂરી છે';

  @override
  String get vendorAadhaarFileRequired => 'આધાર દસ્તાવેજ જરૂરી છે';

  @override
  String get vendorPanFileRequired => 'PAN દસ્તાવેજ જરૂરી છે';

  @override
  String get vendorBankFileRequired => 'બેંક દસ્તાવેજ જરૂરી છે';

  @override
  String get vendorGstFileRequired => 'GST દસ્તાવેજ જરૂરી છે';

  @override
  String get vendorGstOrNonGstRequired =>
      'GST દસ્તાવેજ અથવા નૉન-GST પ્રમાણપત્ર અપલોડ કરો';

  @override
  String get vendorFssaiFileRequired => 'FSSAI પ્રમાણપત્ર જરૂરી છે';

  @override
  String get chooseHowToReachUs => 'અમારો સંપર્ક કેવી રીતે કરવો છે તે પસંદ કરો';

  @override
  String get requestCallback => 'કૉલબૅકની વિનંતી';

  @override
  String get requestCallbackDescription => 'અમારી સપોર્ટ ટીમ તરફથી કૉલ મેળવો';

  @override
  String get emailSupport => 'ઈમેલ સપોર્ટ';

  @override
  String get emailSupportDescription =>
      'અમને customersupport@takshallinone.in પર ઈમેલ મોકલો';

  @override
  String get emailAppError =>
      'ઈમેલ ઍપ ખોલી શકાઈ નથી. કૃપા કરીને અમને customersupport@takshallinone.in પર ઈમેલ કરો';

  @override
  String get myWishlist => 'મારી વિશલિસ્ટ';

  @override
  String get addedToWishlist => 'વિશલિસ્ટમાં ઉમેરાયું';

  @override
  String get removedFromWishlist => 'વિશલિસ્ટમાંથી કાઢી નાખ્યું';

  @override
  String get wishlistEmpty => 'તમારી વિશલિસ્ટ ખાલી છે';

  @override
  String get wishlistEmptySubtitle =>
      'પ્રોડક્ટ જુઓ અને તમારી પસંદગીની વસ્તુઓ અહીં ઉમેરો';

  @override
  String get removeFromWishlistConfirm => 'વિશલિસ્ટમાંથી કાઢી નાખવું છે?';

  @override
  String get failedToLoadWishlist => 'વિશલિસ્ટ લોડ થઈ શકી નથી';

  @override
  String get couldNotAddToCart =>
      'કાર્ટમાં આઇટમ ઉમેરી શકાઈ નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get couldNotLoadProduct =>
      'પ્રોડક્ટની વિગતો લોડ થઈ શકી નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get noVariantsAvailable => 'આ પ્રોડક્ટ હાલમાં ઉપલબ્ધ નથી.';

  @override
  String get cartUnexpectedError =>
      'કંઈક ખોટું થયું. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get checkDeliveryAvailability => 'ડિલિવરી ઉપલબ્ધતા તપાસો';

  @override
  String get invalidPincode => 'કૃપા કરીને માન્ય 6-અંકનો પિનકોડ દાખલ કરો';

  @override
  String get check => 'તપાસો';

  @override
  String fulfilledBy(String shopName) {
    return '$shopName દ્વારા પૂરું પાડવામાં આવે છે';
  }

  @override
  String get couldNotCheckDelivery =>
      'ડિલિવરી ઉપલબ્ધતા તપાસી શકાઈ નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get homeServices => 'હોમ સર્વિસ';

  @override
  String get homeServicesSubtitle => 'તમારા ઘરઆંગણે પ્રોફેશનલ સર્વિસ બુક કરો';

  @override
  String get couldNotLoadServices => 'સર્વિસ લોડ થઈ શકી નથી';

  @override
  String get courierBooking => 'કુરિયર બુકિંગ';

  @override
  String get customerAndPickupDetails => 'ગ્રાહક અને પિકઅપ વિગતો';

  @override
  String get electrician => 'ઇલેક્ટ્રિશિયન';

  @override
  String get plumber => 'પ્લમ્બર';

  @override
  String get salonParlor => 'સલૂન / પાર્લર';

  @override
  String get pickupDetails => 'પિકઅપ વિગતો';

  @override
  String get pickupAddress => 'પિકઅપ સરનામું';

  @override
  String get enterPickupAddress => 'પિકઅપનું પૂરું સરનામું દાખલ કરો';

  @override
  String get pickupPincode => 'પિકઅપ પિનકોડ';

  @override
  String get deliveryDetails => 'ડિલિવરી વિગતો';

  @override
  String get enterDeliveryAddress => 'ડિલિવરીનું પૂરું સરનામું દાખલ કરો';

  @override
  String get deliveryPincode => 'ડિલિવરી પિનકોડ';

  @override
  String get parcelDetails => 'પાર્સલ વિગતો';

  @override
  String get packagingDetails => 'પેકેજિંગ વિગતો';

  @override
  String get enterProductDetails => 'પ્રોડક્ટનું નામ અને વિગતો દાખલ કરો';

  @override
  String get enterPackagingDetails => 'કવર, બૉક્સ વગેરે';

  @override
  String get weightKg => 'વજન (kg)';

  @override
  String get dimensionUnit => 'માપનો એકમ';

  @override
  String get additionalInfo => 'વધારાની માહિતી';

  @override
  String get customerNotes => 'ગ્રાહકની નોંધ (વૈકલ્પિક)';

  @override
  String get addProductImage => 'પ્રોડક્ટનો ફોટો ઉમેરો (વૈકલ્પિક)';

  @override
  String get checkPrice => 'કિંમત તપાસો';

  @override
  String get bookService => 'સર્વિસ બુક કરો';

  @override
  String get priceCheckComplete => 'કિંમત તપાસ પૂર્ણ';

  @override
  String get bookingSubmitted => 'બુકિંગ સબમિટ થયું';

  @override
  String get tokenAmount => 'ટોકન રકમ';

  @override
  String get serviceHistory => 'સર્વિસ હિસ્ટ્રી';

  @override
  String get history => 'હિસ્ટ્રી';

  @override
  String get noPreviousOrders => 'કોઈ અગાઉના ઓર્ડર નથી';

  @override
  String get serviceHistoryEmpty => 'તમારી સર્વિસ બુકિંગ હિસ્ટ્રી અહીં દેખાશે';

  @override
  String get couldNotLoadHistory => 'હિસ્ટ્રી લોડ થઈ શકી નથી';

  @override
  String get inquiryId => 'પૂછપરછ ID';

  @override
  String get yourAddress => 'તમારું સરનામું';

  @override
  String get fullAddress => 'પૂરું સરનામું';

  @override
  String get enterCompleteAddress => 'તમારું પૂરું સરનામું દાખલ કરો';

  @override
  String get serviceDescription => 'સર્વિસનું વર્ણન';

  @override
  String get describeServiceNeeded => 'તમને કઈ સર્વિસ જોઈએ છે તે જણાવો';

  @override
  String get sixDigitPincode => '6-અંકનો પિનકોડ';

  @override
  String get enterValidPincode => 'માન્ય 6-અંકનો પિનકોડ દાખલ કરો';

  @override
  String guestWallTitle(String contentLabel) {
    return '$contentLabel જોવા માટે લૉગિન કરો';
  }

  @override
  String guestWallSubtitle(String contentLabel) {
    return '$contentLabel જોવા માટે સાઇન ઇન કરો અને ઓર્ડર ટ્રેકિંગ, સેવ કરેલા સરનામાં અને ઘણું બધું સાથે તમારા માટે ખાસ શોપિંગ અનુભવનો આનંદ માણો.';
  }

  @override
  String get guestWallLoginButton => 'આગળ વધવા લૉગિન કરો';

  @override
  String get guestWallContinueBrowsing => 'ગેસ્ટ તરીકે બ્રાઉઝ કરો';

  @override
  String get loginCancelButton => 'રદ કરો';

  @override
  String get orderReview => 'ઓર્ડર તપાસો';

  @override
  String get reviewYourOrder => 'કન્ફર્મ કરતા પહેલા તમારો ઓર્ડર તપાસો';

  @override
  String get reviewOrderDescription =>
      'કૃપા કરીને નીચેની વિગતો તપાસો અને ઓર્ડર આપવા માટે \"ઓર્ડર કન્ફર્મ કરો\" પર ટૅપ કરો.';

  @override
  String get confirmOrder => 'ઓર્ડર કન્ફર્મ કરો';

  @override
  String get confirmingOrder => 'તમારો ઓર્ડર અપાઈ રહ્યો છે...';

  @override
  String get deliveryTo => 'ડિલિવરી સરનામું';

  @override
  String get payment => 'પેમેન્ટ';

  @override
  String get orderSummaryTitle => 'ઓર્ડર સારાંશ';

  @override
  String get itemTotal => 'આઇટમ કુલ';

  @override
  String get platformFees => 'પ્લેટફોર્મ ફી';

  @override
  String get otherChargesLabel => 'અન્ય ચાર્જ';

  @override
  String get orderPlacedTitle => 'ઓર્ડર અપાઈ ગયો';

  @override
  String get orderPlacedSubtitle =>
      'તમારો ઓર્ડર સફળતાપૂર્વક અપાઈ ગયો છે. ડિલિવરી વખતે પેમેન્ટ કરો.';

  @override
  String get orderPlacedOnlineSubtitle =>
      'તમારો ઓર્ડર સફળતાપૂર્વક અપાઈ ગયો છે. પેમેન્ટ પર લઈ જઈ રહ્યા છીએ...';

  @override
  String get thankYouForOrder => 'તમારા ઓર્ડર બદલ આભાર!';

  @override
  String get viewMyOrders => 'મારા ઓર્ડર જુઓ';

  @override
  String get back => 'પાછા';

  @override
  String get readMore => 'વધુ વાંચો';

  @override
  String get readLess => 'ઓછું વાંચો';

  @override
  String get skip => 'છોડો';

  @override
  String get next => 'આગળ';

  @override
  String get getStarted => 'શરૂ કરો';

  @override
  String get onboardingTitle1 => '30 મિનિટમાં મેળવો';

  @override
  String get onboardingSubtitle1 =>
      'રોજિંદી જરૂરિયાતો, કરિયાણું અને ઘણું બધું સુપર ફાસ્ટ તમારા ઘરે.';

  @override
  String get onboardingTitle2 => 'તમને ગમતું બધું ખરીદો';

  @override
  String get onboardingSubtitle2 =>
      'ઈ-કૉમર્સ, કરિયાણું, ઇલેક્ટ્રોનિક્સ અને ઘણું બધું, બધું એક જ ઍપમાં.';

  @override
  String get onboardingTitle3 => 'ભરોસાપાત્ર હોમ સર્વિસ';

  @override
  String get onboardingSubtitle3 =>
      'ઇલેક્ટ્રિશિયન, પ્લમ્બર, સલૂન, ક્લીનિંગ અને ઘણું બધું તમારા ઘરઆંગણે.';

  @override
  String get onboardingTitle4 => 'સુરક્ષિત અને સરળ પેમેન્ટ';

  @override
  String get onboardingSubtitle4 =>
      'UPI, કાર્ડ, વૉલેટ અથવા કૅશ ઑન ડિલિવરી — તમને ગમે તે રીતે પેમેન્ટ કરો.';

  @override
  String get exitAppSavedNote => 'તમારી શોપિંગ કાર્ટ અને પ્રગતિ સેવ થઈ જશે.';

  @override
  String get cartEmptyDescription =>
      'લાગે છે કે તમે હજી કંઈ ઉમેર્યું નથી.\nઅમારી પ્રોડક્ટની વિશાળ શ્રેણી જોવાનું શરૂ કરો.';

  @override
  String get splashPreparing => 'તૈયાર થઈ રહ્યું છે...';

  @override
  String get trustFastDelivery => 'ઝડપી ડિલિવરી';

  @override
  String get trustSecureShopping => 'સુરક્ષિત શોપિંગ';

  @override
  String get trustQualityProducts => 'ગુણવત્તાવાળી પ્રોડક્ટ';

  @override
  String get trustByIndia => 'સરળ શોપિંગ';

  @override
  String get trustWideSelection => 'વિશાળ પસંદગી';

  @override
  String get trustBestPrices => 'યોગ્ય કિંમતો';

  @override
  String get trustSecurePayment => 'સુરક્ષિત પેમેન્ટ';

  @override
  String get quickNoCategories =>
      'આ સરનામા માટે હજી કોઈ ક્વિક ડિલિવરી કૅટેગરી ઉપલબ્ધ નથી.';

  @override
  String get quickLocationNeededTitle => 'ડિલિવરી સરનામું પસંદ કરો';

  @override
  String get quickLocationNeededBody =>
      'ક્વિક ડિલિવરી માટે મૅપ લોકેશનવાળું ડિલિવરી સરનામું જરૂરી છે. તમારી નજીક શું ઉપલબ્ધ છે તે જોવા સરનામું પસંદ કરો અથવા ઉમેરો.';

  @override
  String get quickNotServiceableTitle => 'ક્વિક ડિલિવરી અહીં ઉપલબ્ધ નથી';

  @override
  String get quickNotServiceableDefault =>
      'આ સરનામે હાલમાં ક્વિક ડિલિવરી ઉપલબ્ધ નથી. તમે સરનામું બદલી શકો છો અથવા સ્ટાન્ડર્ડ ડિલિવરી પસંદ કરી શકો છો.';

  @override
  String get changeAddress => 'સરનામું બદલો';

  @override
  String get quickCheckoutUnavailable =>
      'આ સરનામા માટે હાલમાં ક્વિક ડિલિવરી કન્ફર્મ થઈ શકતી નથી. કૃપા કરીને સરનામું બદલો અથવા સ્ટાન્ડર્ડ ડિલિવરી પસંદ કરો.';

  @override
  String get quickDeliveryNearbyStore => 'નજીકના સ્ટોરમાંથી ક્વિક ડિલિવરી';

  @override
  String get loginRequiredTitle => 'લૉગિન જરૂરી છે';

  @override
  String get loginToAddToCart =>
      'કાર્ટમાં આઇટમ ઉમેરવા માટે કૃપા કરીને લૉગિન કરો.';

  @override
  String get quickAvailabilityTitle => 'ઉપલબ્ધતા';

  @override
  String get quickAvailabilityChecking =>
      'તમારા સરનામે ઉપલબ્ધતા તપાસી રહ્યા છીએ…';

  @override
  String get quickAvailabilityAvailable =>
      'તમારા સરનામે ક્વિક ડિલિવરી માટે ઉપલબ્ધ';

  @override
  String get quickAvailabilityNotInArea =>
      'આ પ્રોડક્ટ હાલમાં તમારા વિસ્તારમાં ઉપલબ્ધ નથી.';

  @override
  String get quickAvailabilityOutOfStock => 'આ પ્રોડક્ટ હાલમાં સ્ટૉકમાં નથી.';

  @override
  String get quickAvailabilityLocationRequired =>
      'ઉપલબ્ધતા તપાસવા માટે મૅપ લોકેશનવાળું સરનામું પસંદ કરો.';

  @override
  String get quickAvailabilityUnavailable =>
      'આ પ્રોડક્ટ હાલમાં ક્વિક ડિલિવરી માટે ઉપલબ્ધ નથી.';

  @override
  String get quickAvailabilityFailed =>
      'અમે ઉપલબ્ધતા તપાસી શક્યા નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get quickBadgeNotInArea => 'તમારા વિસ્તારમાં નથી';

  @override
  String get quickCatalogueFallbackNotice =>
      'આ સરનામે ક્વિક ડિલિવરી ઉપલબ્ધ નથી. તમે હજી પણ આ પ્રોડક્ટ જોઈ શકો છો.';

  @override
  String multiOrderTitle(int count) {
    return 'તમારી આઇટમ $count ઓર્ડરમાં વહેંચાયેલી છે';
  }

  @override
  String get multiOrderSubtitle =>
      'દરેક દુકાન પોતાનો ઓર્ડર જાતે તૈયાર કરીને પહોંચાડે છે.';

  @override
  String checkoutSplitNotice(int count) {
    return 'તમારી આઇટમ $count દુકાનોની છે, તેથી $count અલગ-અલગ ઓર્ડર અપાશે.';
  }

  @override
  String orderOfTotal(int index, int total) {
    return 'ઓર્ડર $index / $total';
  }

  @override
  String get notificationPermissionTitle => 'નોટિફિકેશન ચાલુ કરો';

  @override
  String get notificationPermissionMessage =>
      'Taksh તરફથી ઓર્ડર અપડેટ, પેમેન્ટ કન્ફર્મેશન અને ઑફર મેળવવા નોટિફિકેશનની મંજૂરી આપો. તમે તેને તમારા ડિવાઇસના સેટિંગ્સમાં ચાલુ કરી શકો છો.';

  @override
  String get homeDeliverTo => 'ડિલિવરી અહીં';

  @override
  String get homeSelectLocation => 'લોકેશન પસંદ કરો';

  @override
  String get homeSearchHintCommon => 'પ્રોડક્ટ, સર્વિસ અને ઘણું બધું શોધો...';

  @override
  String get homeServicesTitle => 'સર્વિસ';

  @override
  String get homeServicesBody => 'ઘરે ભરોસાપાત્ર પ્રોફેશનલ બુક કરો';

  @override
  String get homeShopTitle => 'શોપ્સ';

  @override
  String get homeShopBody =>
      'કરિયાણું, રોજિંદી જરૂરિયાતો અને ઘણું બધું શ્રેષ્ઠ ભાવે';

  @override
  String get homeViewAll => 'બધું જુઓ';

  @override
  String get homeShopByCategory => 'કૅટેગરી મુજબ ખરીદો';

  @override
  String get homePopularServices => 'લોકપ્રિય સર્વિસ';

  @override
  String get homeRecommendedShops => 'ભલામણ કરેલી દુકાનો';

  @override
  String homeShopDistance(String km) {
    return '$km km દૂર';
  }

  @override
  String get homeQuickAvailable => 'તમારા લોકેશન પર ક્વિક ડિલિવરી ઉપલબ્ધ છે';

  @override
  String get homeQuickUnavailable =>
      'અહીં હજી ક્વિક ડિલિવરી ઉપલબ્ધ નથી. સ્ટાન્ડર્ડ ડિલિવરીવાળી પ્રોડક્ટ બતાવી રહ્યા છીએ.';

  @override
  String get homeSetLocationTitle => 'તમારું ડિલિવરી લોકેશન સેટ કરો';

  @override
  String get homeSetLocationBody =>
      'તમારી નજીક ઉપલબ્ધ પ્રોડક્ટ જોવા માટે સરનામું પસંદ કરો.';

  @override
  String get homeSetLocationAction => 'લોકેશન સેટ કરો';

  @override
  String get homeEmptyTitle => 'અહીં હજી બતાવવા માટે કંઈ નથી';

  @override
  String get homeEmptyBody =>
      'તમારા લોકેશનની પ્રોડક્ટ જલ્દી અહીં દેખાશે. બીજું સરનામું અજમાવો.';

  @override
  String get homeErrorTitle => 'હોમ લોડ થઈ શક્યું નથી';

  @override
  String get homeOfflineBody =>
      'તમે ઑફલાઇન છો. તમારું કનેક્શન તપાસો અને ફરી પ્રયાસ કરો.';

  @override
  String homeDiscountOff(int percent) {
    return '$percent% છૂટ';
  }

  @override
  String get homeSearchPrompt => 'પ્રોડક્ટ અને બ્રાન્ડ શોધો';

  @override
  String get homeAllInCategory => 'બધું';

  @override
  String get homeAllProducts => 'બધી પ્રોડક્ટ';

  @override
  String get productShare => 'શેર કરો';

  @override
  String productShareText(String name, String url) {
    return 'Taksh All In One પર $name જુઓ:\n$url';
  }

  @override
  String get imageSearch => 'ફોટાથી સર્ચ કરો';

  @override
  String get imageSearchTakePhoto => 'ફોટો લો';

  @override
  String get imageSearchFromGallery => 'ગેલેરીમાંથી પસંદ કરો';

  @override
  String get imageSearchLooking => 'તમારા ફોટામાં પ્રોડક્ટ શોધી રહ્યા છીએ…';

  @override
  String imageSearchResultsFor(String keyword) {
    return '\"$keyword\" માટેનાં પરિણામો';
  }

  @override
  String get imageSearchNoProduct =>
      'આ ફોટામાં અમને કોઈ પ્રોડક્ટ મળી નથી. પ્રોડક્ટનો સ્પષ્ટ ફોટો લઈને પ્રયાસ કરો.';

  @override
  String get imageSearchPickFailed => 'કૅમેરા અથવા ગેલેરી ખોલી શકાઈ નહીં.';

  @override
  String get homeProductNotHere => 'આ પ્રોડક્ટ તમારા લોકેશન પર ઉપલબ્ધ નથી.';

  @override
  String get homeServicesPageTitle => 'સર્વિસ';

  @override
  String get homePromoTitleLine1 => 'રોજિંદી જરૂરિયાતો';

  @override
  String get homePromoTitleLine2 => 'શ્રેષ્ઠ ભાવે!';

  @override
  String get homePromoOffers => 'શાનદાર ઑફર';

  @override
  String get homePromoDelivery => 'ભરોસાપાત્ર ડિલિવરી';

  @override
  String get homePromoQuality => 'ક્વૉલિટી પ્રોડક્ટ';

  @override
  String get joinVendorTitle => 'વેન્ડર તરીકે જોડાઓ';

  @override
  String get vendorLeadInfo => 'તમારા વ્યવસાયની વિગતો શેર કરો. Taksh ટીમ તમને કૉલ કરશે અને વેન્ડર પેનલ પર રજિસ્ટર કરવામાં મદદ કરશે.';

  @override
  String get deliveryLeadInfo => 'તમારી વિગતો શેર કરો. Taksh ટીમ તમને કૉલ કરશે અને ડિલિવરી પાર્ટનર તરીકે રજિસ્ટર કરવામાં મદદ કરશે.';

  @override
  String get businessNameLabel => 'દુકાન / વ્યવસાયનું નામ';

  @override
  String get businessNameRequired => 'દુકાન / વ્યવસાયનું નામ જરૂરી છે';

  @override
  String get businessCategoryLabel => 'તમે શું વેચો છો?';

  @override
  String get businessCategoryHint => 'દા.ત. કરિયાણું, ફેશન, ઇલેક્ટ્રોનિક્સ';

  @override
  String get cityRequired => 'શહેર જરૂરી છે';

  @override
  String get vehicleTypeLabel => 'વાહન';

  @override
  String get vehicleMotorcycle => 'મોટરસાયકલ';

  @override
  String get vehicleScooter => 'સ્કૂટર';

  @override
  String get vehicleBicycle => 'સાયકલ';

  @override
  String get vehicleNone => 'વાહન નથી';

  @override
  String get joinRequestThankYou => 'આભાર! તમારી વિનંતી મળી ગઈ છે. Taksh ટીમ ટૂંક સમયમાં તમારો સંપર્ક કરશે.';

  @override
  String get rateReviewTaksh => 'Taksh ને રેટિંગ અને રિવ્યૂ આપો';

  @override
  String get appReviewHeading => 'તમને Taksh કેવું લાગ્યું?';

  @override
  String get appReviewSubheading => 'તમારું રેટિંગ Taksh ને બધા માટે વધુ સારું બનાવવામાં મદદ કરે છે.';

  @override
  String get appReviewHint => 'તમને શું ગમ્યું અથવા અમે શું સુધારી શકીએ તે જણાવો (વૈકલ્પિક)';

  @override
  String get appReviewOnceNote => 'તમે Taksh ને માત્ર એક જ વાર રેટિંગ આપી શકો છો.';

  @override
  String get appReviewSubmit => 'રિવ્યૂ સબમિટ કરો';

  @override
  String get appReviewSelectRating => 'કૃપા કરીને સ્ટાર રેટિંગ પસંદ કરો';

  @override
  String get appReviewTapToRate => 'રેટિંગ આપવા સ્ટાર પર ટેપ કરો';

  @override
  String get appReviewRating1 => 'ખરાબ';

  @override
  String get appReviewRating2 => 'ઠીક';

  @override
  String get appReviewRating3 => 'સારું';

  @override
  String get appReviewRating4 => 'ખૂબ સારું';

  @override
  String get appReviewRating5 => 'ઉત્તમ';

  @override
  String get appReviewThanksTitle => 'તમારા રિવ્યૂ બદલ આભાર!';

  @override
  String get appReviewThanksBody => 'તમે Taksh ને પહેલેથી રેટિંગ આપ્યું છે. તમે અમને આ જણાવ્યું હતું.';

  @override
  String get myWalletBannerTitle => 'મારું વૉલેટ';

  @override
  String get myWalletBannerSubtitle => 'ગિફ્ટ કાર્ડ, કેશબેક અને વૉલેટ બેલેન્સ';

  @override
  String get myWalletBannerCta => 'વૉલેટ ખોલો';

  @override
  String shopShareText(String name, String url) {
    return 'Taksh All In One પર $name દુકાન જુઓ:\n$url';
  }

  @override
  String get deliveryBadgeQuick => '30 મિનિટ';

  @override
  String get deliveryBadgeStandard => '1-2 દિવસ';

  @override
  String get serviceUnavailable => 'હાલ ઉપલબ્ધ નથી';

  @override
  String get myCouponsTitle => 'મારા કૂપન';

  @override
  String get myCouponsSubtitle => 'તમારા બધા ડિસ્કાઉન્ટ કોડ એક જ જગ્યાએ';

  @override
  String myCouponsActiveCount(String count) {
    return '$count વાપરવા તૈયાર';
  }

  @override
  String get couponSectionActive => 'વાપરવા તૈયાર';

  @override
  String get couponSectionUpcoming => 'ટૂંક સમયમાં';

  @override
  String get couponSectionPast => 'વપરાયેલા અને એક્સપાયર';

  @override
  String get couponCopy => 'કૉપિ';

  @override
  String get couponCopied => 'કોડ કૉપિ થયો';

  @override
  String get couponCopiedHint => 'ડિસ્કાઉન્ટ માટે કાર્ટમાં લગાવો.';

  @override
  String get couponOff => 'છૂટ';

  @override
  String couponMinOrder(String amount) {
    return '₹$amount થી વધુના ઓર્ડર પર';
  }

  @override
  String get couponNoMinOrder => 'કોઈપણ ઓર્ડર પર';

  @override
  String couponUpTo(String amount) {
    return '₹$amount સુધીની છૂટ';
  }

  @override
  String couponDefaultTitle(String discount) {
    return 'તમારા ઓર્ડર પર $discount';
  }

  @override
  String couponValidTill(String date) {
    return '$date સુધી માન્ય';
  }

  @override
  String get couponExpiresToday => 'આજે એક્સપાયર થશે';

  @override
  String couponExpiresInDays(String days) {
    return '$days દિવસમાં એક્સપાયર';
  }

  @override
  String get couponNoExpiry => 'કોઈ એક્સપાયરી નહીં';

  @override
  String couponStartsOn(String date) {
    return '$date થી શરૂ';
  }

  @override
  String couponExpiredOn(String date) {
    return '$date એ એક્સપાયર';
  }

  @override
  String get couponUsedStamp => 'વપરાયેલ';

  @override
  String get couponExpiredStamp => 'એક્સપાયર';

  @override
  String get couponForYou => 'ફક્ત તમારા માટે';

  @override
  String get couponsEmptyTitle => 'હજુ કોઈ કૂપન નથી';

  @override
  String get couponsEmptyBody => 'Taksh તરફથી મળેલા કૂપન અહીં દેખાશે.';

  @override
  String get couponsLoadError => 'તમારા કૂપન લોડ થઈ શક્યા નહીં.';

  @override
  String get couponsEntrySubtitle => 'દરેક ઓર્ડર પર વધુ બચત';

  @override
  String get referEarnTitle => 'રેફર કરો અને કમાઓ';

  @override
  String get referEntrySubtitle => 'મિત્રોને બોલાવો, ઇનામ મેળવો';

  @override
  String referHeroTitle(String reward) {
    return 'મિત્રને બોલાવો, $reward મેળવો';
  }

  @override
  String get referHeroGeneric => 'મિત્રોને બોલાવો અને ઇનામ કમાઓ';

  @override
  String referFriendGets(String reward) {
    return 'તમારા મિત્રને પણ $reward મળશે';
  }

  @override
  String get referYourCode => 'તમારો રેફરલ કોડ';

  @override
  String get referShare => 'મિત્રો સાથે શેર કરો';

  @override
  String get referCodeCopied => 'રેફરલ કોડ કૉપિ થયો';

  @override
  String get referHowTitle => 'કેવી રીતે કામ કરે છે';

  @override
  String get referStep1 => 'તમારો કોડ મિત્રો સાથે શેર કરો';

  @override
  String get referStep2 => 'તમારો મિત્ર પહેલી વાર તમારા કોડથી Taksh માં લૉગિન કરે';

  @override
  String referStep3(String reward) {
    return 'તમને $reward મળે';
  }

  @override
  String get referStep3Generic => 'તમને ઇનામ મળે';

  @override
  String get referStatInvited => 'આમંત્રિત';

  @override
  String get referStatRewarded => 'ઇનામ મળ્યું';

  @override
  String get referStatReview => 'ચકાસણીમાં';

  @override
  String get referMyReferrals => 'તમારા રેફરલ';

  @override
  String get referNoReferrals => 'હજુ કોઈ રેફરલ નથી. કમાવા માટે તમારો કોડ શેર કરો!';

  @override
  String get referStatusRewarded => 'ઇનામ મળ્યું';

  @override
  String get referStatusReview => 'ચકાસણીમાં';

  @override
  String get referStatusRejected => 'સ્વીકાર્યું નહીં';

  @override
  String get referHaveCode => 'રેફરલ કોડ છે?';

  @override
  String get referEnterCode => 'રેફરલ કોડ દાખલ કરો';

  @override
  String get referApply => 'લાગુ કરો';

  @override
  String get referApplyHint => 'મિત્ર પાસેથી કોડ મળ્યો છે? પહેલા ઓર્ડર પહેલાં દાખલ કરો.';

  @override
  String get referNotActive => 'રેફર કરો અને કમાઓ હાલ ચાલુ નથી.';

  @override
  String get referLoadError => 'રેફર કરો અને કમાઓ લોડ ન થયું.';

  @override
  String get referFairUse => 'ઇનામ ફક્ત સાચા નવા ગ્રાહકો માટે છે. ખોટા કે વારંવારના એકાઉન્ટને ઇનામ મળતું નથી.';

  @override
  String get referLoginCodeHint => 'રેફરલ કોડ (વૈકલ્પિક)';

  @override
  String get referViewCoupons => 'મારા કૂપન જુઓ';

  @override
  String get offerCodeCopied => 'કોડ કૉપિ થયો';

  @override
  String get offerTapToCopy => 'કૉપિ કરવા ટૅપ કરો';

  @override
  String get offerClose => 'બંધ કરો';

  @override
  String get profileTileWalletSub => 'બેલેન્સ અને ગિફ્ટ કાર્ડ';

  @override
  String get profileTileCouponsSub => 'તમારા કૂપન કોડ';

  @override
  String profileTileCouponsReady(String count) {
    return '$count વાપરવા તૈયાર';
  }

  @override
  String get profileTileReferSub => 'આમંત્રિત કરો અને કમાઓ';

  @override
  String get profileNudgeTitle => 'તમારી પ્રોફાઇલ પૂર્ણ કરો';

  @override
  String get profileNudgeBody => 'તમારો ઈમેલ, જન્મદિવસ અને બીજી વિગતો ઉમેરો';
}
