// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'Taksh All In One';

  @override
  String get madeInIndia => 'स्थानिक स्टोअर्सची साथ';

  @override
  String get initializing => 'सुरू होत आहे...';

  @override
  String get checkingAuthentication => 'ऑथेंटिकेशन तपासत आहे...';

  @override
  String get loadingData => 'डेटा लोड होत आहे...';

  @override
  String get login => 'लॉगिन';

  @override
  String get loginTagline => 'जेवण थेट तुमच्या दारात';

  @override
  String get enterPhoneDescription => 'OTP मिळवण्यासाठी तुमचा फोन नंबर टाका';

  @override
  String get phoneNumber => 'फोन नंबर';

  @override
  String get enterPhoneNumberHint => '10 अंकी फोन नंबर टाका';

  @override
  String get sendOtp => 'OTP पाठवा';

  @override
  String get termsAndPrivacy =>
      'पुढे जाऊन, तुम्ही आमच्या सेवा अटी आणि गोपनीयता धोरणाशी सहमत होता';

  @override
  String get verifyOtp => 'OTP पडताळा';

  @override
  String enterOtpDescription(String phone) {
    return '$phone वर पाठवलेला 4 अंकी कोड टाका';
  }

  @override
  String get otpHint => '0000';

  @override
  String get verifyOtpButton => 'OTP पडताळा';

  @override
  String get didNotReceiveCode => 'कोड मिळाला नाही? ';

  @override
  String resendIn(int seconds) {
    return '${seconds}s मध्ये पुन्हा पाठवा';
  }

  @override
  String get resendOtp => 'OTP पुन्हा पाठवा';

  @override
  String get otpResentSuccess => 'OTP यशस्वीरित्या पुन्हा पाठवला';

  @override
  String get loginSuccess => 'लॉगिन यशस्वी झाले';

  @override
  String get phoneRequired => 'फोन नंबर आवश्यक आहे';

  @override
  String get invalidPhone => 'वैध 10 अंकी फोन नंबर टाका';

  @override
  String get otpRequired => 'OTP आवश्यक आहे';

  @override
  String get invalidOtp => 'वैध 4 अंकी OTP टाका';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get appearance => 'दिसणे';

  @override
  String get light => 'लाइट';

  @override
  String get dark => 'डार्क';

  @override
  String get system => 'सिस्टम';

  @override
  String themeChanged(String theme) {
    return 'थीम बदलून $theme केली';
  }

  @override
  String get preferences => 'प्राधान्ये';

  @override
  String get language => 'भाषा';

  @override
  String get english => 'इंग्रजी';

  @override
  String get hindi => 'हिंदी';

  @override
  String get gujarati => 'गुजराती';

  @override
  String get marathi => 'मराठी';

  @override
  String languageChanged(String language) {
    return 'भाषा बदलून $language केली';
  }

  @override
  String get general => 'सामान्य';

  @override
  String get myAddress => 'माझा पत्ता';

  @override
  String get coupons => 'कूपन';

  @override
  String get paymentMethodsComingSoon => 'पेमेंट पद्धती - लवकरच येत आहे';

  @override
  String get earnings => 'कमाई';

  @override
  String get joinAsDeliveryMan => 'डिलिव्हरी मॅन म्हणून सामील व्हा';

  @override
  String get openVendor => 'व्हेंडर उघडा';

  @override
  String get languageSettingsComingSoon => 'भाषा सेटिंग्ज - लवकरच येत आहे';

  @override
  String get createApplication => 'ॲप्लिकेशन तयार करा';

  @override
  String get createWebsite => 'वेबसाइट तयार करा';

  @override
  String get helpAndSupport => 'मदत आणि सपोर्ट';

  @override
  String get liveChat => 'लाइव्ह चॅट';

  @override
  String get aboutUs => 'आमच्याबद्दल';

  @override
  String get termsAndConditions => 'नियम आणि अटी';

  @override
  String get privacyPolicy => 'गोपनीयता धोरण';

  @override
  String get refundPolicy => 'रिफंड धोरण';

  @override
  String get support => 'सपोर्ट';

  @override
  String get remove => 'काढा';

  @override
  String get clear => 'क्लिअर करा';

  @override
  String get logout => 'लॉगआउट';

  @override
  String version(String version) {
    return 'व्हर्जन $version';
  }

  @override
  String get standardDelivery => 'स्टँडर्ड डिलिव्हरी';

  @override
  String get standardDeliveryDescription =>
      'स्टँडर्ड डिलिव्हरी - तुमच्या आवडीच्या वस्तू खरेदी करा!';

  @override
  String get quickDelivery => 'क्विक डिलिव्हरी';

  @override
  String get quickDeliveryDescription => 'क्विक डिलिव्हरी - Express 30';

  @override
  String get homeService => 'होम सर्व्हिस';

  @override
  String get homeServiceDescription => 'होम सर्व्हिसेस लवकरच येत आहेत';

  @override
  String get searchHint => 'प्रॉडक्ट्स शोधा...';

  @override
  String get somethingWentWrong => 'अरेरे! काहीतरी चुकले';

  @override
  String get tryAgain => 'पुन्हा प्रयत्न करा';

  @override
  String get exitAppTitle => 'ॲपमधून बाहेर पडायचे?';

  @override
  String get exitAppContent => 'तुम्हाला नक्की बाहेर पडायचे आहे का?';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get exit => 'बाहेर पडा';

  @override
  String get homeTab => 'होम';

  @override
  String get categoriesTab => 'कॅटेगरी';

  @override
  String get cartTab => 'कार्ट';

  @override
  String get ordersTab => 'ऑर्डर';

  @override
  String get profileTab => 'प्रोफाइल';

  @override
  String get cart => 'कार्ट';

  @override
  String get clearCart => 'कार्ट रिकामे करा';

  @override
  String get cartEmptyTitle => 'तुमचे कार्ट रिकामे आहे';

  @override
  String get cartEmptySubtitle => 'सुरू करण्यासाठी आयटम जोडा';

  @override
  String get startShopping => 'खरेदी सुरू करा';

  @override
  String sku(String sku) {
    return 'SKU: $sku';
  }

  @override
  String total(String amount) {
    return 'एकूण: ₹$amount';
  }

  @override
  String get removeItemTitle => 'आयटम काढा';

  @override
  String removeItemConfirm(String product) {
    return 'कार्टमधून $product काढायचे?';
  }

  @override
  String get clearCartConfirm => 'कार्टमधील सर्व आयटम काढायचे?';

  @override
  String totalItemsLabel(int count) {
    return 'एकूण आयटम: $count';
  }

  @override
  String get proceedToCheckout => 'चेकआउटसाठी पुढे जा';

  @override
  String get myOrders => 'माझ्या ऑर्डर';

  @override
  String get filterByStatus => 'स्टेटसनुसार फिल्टर करा';

  @override
  String get allOrders => 'सर्व ऑर्डर';

  @override
  String get readyForDispatch => 'डिस्पॅचसाठी तयार';

  @override
  String get dispatched => 'पाठवली';

  @override
  String get delivered => 'डिलिव्हर झाली';

  @override
  String get dateNewestFirst => 'तारीख: नवीन आधी';

  @override
  String get dateOldestFirst => 'तारीख: जुनी आधी';

  @override
  String get amountHighToLow => 'रक्कम: जास्त ते कमी';

  @override
  String get amountLowToHigh => 'रक्कम: कमी ते जास्त';

  @override
  String get recentlyUpdated => 'अलीकडे अपडेट झालेले';

  @override
  String get leastRecentlyUpdated => 'सर्वात आधी अपडेट झालेले';

  @override
  String get noOrdersFound => 'एकही ऑर्डर सापडली नाही';

  @override
  String get tryAdjustingFilters => 'तुमचे फिल्टर बदलून पाहा';

  @override
  String get filterByDate => 'तारखेनुसार फिल्टर करा';

  @override
  String get clearDateFilter => 'तारीख फिल्टर काढा';

  @override
  String get noOrdersYet => 'अजून एकही ऑर्डर नाही';

  @override
  String get yourOrdersAppearHere => 'तुमच्या ऑर्डर येथे दिसतील';

  @override
  String orderNumber(String number) {
    return 'ऑर्डर #$number';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'काल';

  @override
  String daysAgo(int days) {
    return '$days दिवसांपूर्वी';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयटम',
      one: '1 आयटम',
    );
    return '$_temp0';
  }

  @override
  String estDelivery(String date) {
    return 'अंदाजे डिलिव्हरी: $date';
  }

  @override
  String get orderDetails => 'ऑर्डर तपशील';

  @override
  String placedOn(String date) {
    return '$date रोजी दिली';
  }

  @override
  String get deliveryType => 'डिलिव्हरी प्रकार';

  @override
  String get paymentMethod => 'पेमेंट पद्धत';

  @override
  String get paymentStatus => 'पेमेंट स्टेटस';

  @override
  String get estimatedDelivery => 'अंदाजे डिलिव्हरी';

  @override
  String get invoice => 'इनव्हॉइस';

  @override
  String get cancelOrder => 'ऑर्डर रद्द करा';

  @override
  String orderItems(int count) {
    return 'ऑर्डर आयटम ($count)';
  }

  @override
  String qtyPrice(int qty, String price) {
    return 'नग: $qty × ₹$price';
  }

  @override
  String get returnItem => 'आयटम परत करा';

  @override
  String get deliveryAddress => 'डिलिव्हरी पत्ता';

  @override
  String get paymentInformation => 'पेमेंट माहिती';

  @override
  String paidVia(String method) {
    return '$method द्वारे पेमेंट केले';
  }

  @override
  String get orders => 'ऑर्डर';

  @override
  String get wishlist => 'विशलिस्ट';

  @override
  String get reviews => 'रिव्ह्यू';

  @override
  String get whatsappError =>
      'WhatsApp उघडता आले नाही. कृपया WhatsApp इंस्टॉल असल्याची खात्री करा.';

  @override
  String lastUpdated(String date) {
    return 'शेवटचे अपडेट: $date';
  }

  @override
  String get termsIntroTitle => '1. परिचय आणि स्वीकृती';

  @override
  String get termsIntroContent =>
      'TAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED (\"Taksh\", \"आम्ही\") द्वारे चालवल्या जाणाऱ्या Taksh मध्ये तुमचे स्वागत आहे. हे नियम आणि अटी आमच्या मोबाइल ॲप्लिकेशन आणि संबंधित सेवांच्या (\"प्लॅटफॉर्म\") वापराला लागू होतात. प्लॅटफॉर्म डाउनलोड करून, रजिस्टर करून किंवा वापरून, तुम्ही या अटींशी सहमत होता. तुम्ही सहमत नसल्यास, कृपया प्लॅटफॉर्म वापरू नका.\n\nतुमचे वय किमान 18 वर्षे असले पाहिजे आणि भारतीय करार कायदा, 1872 अंतर्गत करार करण्यास तुम्ही कायदेशीररित्या सक्षम असले पाहिजे. अल्पवयीन व्यक्ती केवळ पालक किंवा संरक्षकाच्या देखरेखीखालीच प्लॅटफॉर्म वापरू शकतात.';

  @override
  String get termsAccountTitle => '2. अकाउंट रजिस्ट्रेशन';

  @override
  String get termsAccountContent =>
      'तुम्ही तुमच्या मोबाइल नंबरने साइन इन करता, जो वन-टाइम पासवर्डद्वारे (OTP) पडताळला जातो. तुम्ही सहमत आहात की तुम्ही:\n\n• अचूक आणि पूर्ण माहिती द्याल\n• तुमचे डिव्हाइस आणि OTP गोपनीय ठेवाल आणि तुमचा OTP कधीही कोणालाही शेअर करणार नाही\n• अनधिकृत वापराचा संशय आल्यास आम्हाला लगेच कळवाल\n• तुमच्या अकाउंटवरील सर्व ॲक्टिव्हिटीची जबाबदारी स्वीकाराल\n\nखोटी माहिती देणारी किंवा या अटींचे उल्लंघन करणारी अकाउंट्स आम्ही निलंबित किंवा बंद करू शकतो.';

  @override
  String get termsUserRespTitle => '3. युजरच्या जबाबदाऱ्या';

  @override
  String get termsUserRespContent =>
      'प्लॅटफॉर्मचे युजर म्हणून, तुम्ही सहमत आहात की तुम्ही:\n\n• त्याचा वापर फक्त कायदेशीर हेतूंसाठी कराल\n• खोटी माहिती देणार नाही किंवा दुसरे कोणी असल्याचे भासवणार नाही\n• ऑफर, कूपन किंवा रेफरल फायद्यांचा गैरवापर करणार नाही\n• अपमानास्पद, दिशाभूल करणारे किंवा बेकायदेशीर रिव्ह्यू किंवा कंटेंट पोस्ट करणार नाही\n• प्लॅटफॉर्मची कॉपी, स्क्रॅपिंग किंवा त्यात हस्तक्षेप करणार नाही आणि आमच्या सिस्टममध्ये अनधिकृत प्रवेशाचा प्रयत्न करणार नाही\n• इतरांच्या बौद्धिक संपदा हक्कांचे उल्लंघन करणार नाही';

  @override
  String get termsProductsTitle => '4. प्रॉडक्ट्स आणि किंमती';

  @override
  String get termsProductsContent =>
      'आम्ही प्रॉडक्टचे वर्णन, फोटो, किंमती आणि उपलब्धता अचूक दाखवण्याचा प्रयत्न करतो. तरीही:\n\n• फोटो फक्त उदाहरणासाठी आहेत आणि रंग किंवा पॅकेजिंग थोडे वेगळे असू शकते\n• सर्व किंमती भारतीय रुपयांमध्ये (INR) आहेत आणि अन्यथा नमूद केल्याशिवाय लागू करांसह आहेत\n• डिलिव्हरी किंवा हँडलिंग शुल्क, असल्यास, ऑर्डर देण्यापूर्वी दाखवले जाते\n• किंमती, ऑफर आणि उपलब्धता सूचनेशिवाय बदलू शकतात; ऑर्डर देताना दाखवलेली किंमत लागू होईल\n• तांत्रिक किंवा टायपिंगच्या चुकीमुळे एखाद्या प्रॉडक्टची किंमत चुकीची दाखवली गेल्यास, आम्ही ऑर्डर रद्द करू शकतो आणि भरलेली रक्कम परत करू';

  @override
  String get termsOrdersTitle => '5. ऑर्डर';

  @override
  String get termsOrdersContent =>
      '• ऑर्डर देणे म्हणजे खरेदीचा प्रस्ताव आहे. आम्ही तुमची ऑर्डर कन्फर्म केल्यावरच करार होतो\n• तुम्ही दिलेले तपशील (डिलिव्हरी पत्ता आणि फोन नंबरसह) अचूक असल्याची तुम्ही खात्री देता\n• स्टॉक उपलब्ध नसल्यास, किंमतीत चूक असल्यास, फसवणुकीचा संशय असल्यास किंवा पत्त्यावर सेवा देता येत नसल्यास, आम्ही ऑर्डर रद्द किंवा नाकारू शकतो. तुम्ही आधीच पेमेंट केले असल्यास, आम्ही रिफंड देऊ\n• काही प्रॉडक्ट्सवर नगसंख्येची मर्यादा लागू असू शकते';

  @override
  String get termsPaymentTitle => '6. पेमेंट';

  @override
  String get termsPaymentContent =>
      '• तुम्ही आमच्या पेमेंट गेटवेद्वारे ऑनलाइन (UPI, कार्ड, नेट बँकिंग किंवा वॉलेट) पेमेंट करू शकता किंवा जिथे उपलब्ध असेल तिथे कॅश ऑन डिलिव्हरी निवडू शकता\n• ऑनलाइन पेमेंट थर्ड-पार्टी पेमेंट गेटवेद्वारे प्रोसेस होतात. आम्ही तुमचा कार्ड नंबर, CVV, UPI PIN किंवा बँकिंग पासवर्ड स्टोअर करत नाही\n• तुम्ही निवडलेली पेमेंट पद्धत वापरण्यास तुम्ही अधिकृत असल्याची तुम्ही खात्री देता\n• पैसे कापले गेले पण ऑर्डर कन्फर्म झाली नाही, तर रक्कम साधारणपणे 5 ते 7 कामकाजाच्या दिवसांत आपोआप परत येते. परत न आल्यास, कृपया व्यवहाराच्या तपशिलांसह आमच्याशी संपर्क साधा\n• कॅश ऑन डिलिव्हरीसाठी, कृपया डिलिव्हरीच्या वेळी पेमेंट तयार ठेवा. वारंवार ऑर्डर नाकारणाऱ्या किंवा डिलिव्हर न झालेल्या ऑर्डर असणाऱ्या अकाउंट्ससाठी आम्ही कॅश ऑन डिलिव्हरी मर्यादित किंवा बंद करू शकतो';

  @override
  String get termsShippingTitle => '7. डिलिव्हरी';

  @override
  String get termsShippingContent =>
      '• डिलिव्हरीचे पर्याय (Express 30-मिनिट, नेक्स्ट-डे आणि स्टँडर्ड) तुमच्या लोकेशनवर आणि प्रॉडक्टच्या उपलब्धतेवर अवलंबून असतात\n• डिलिव्हरीची वेळ अंदाजे आहे, हमी नाही. हवामान, ट्रॅफिक, जास्त मागणी किंवा आमच्या नियंत्रणाबाहेरील घटनांमुळे उशीर होऊ शकतो\n• कृपया पूर्ण आणि अचूक पत्ता द्या आणि तुमचा फोन चालू ठेवा. चुकीच्या किंवा अपूर्ण तपशिलांमुळे डिलिव्हरी न झाल्यास आम्ही जबाबदार नाही\n• कृपया डिलिव्हरीच्या वेळी तुमच्या वस्तू तपासा आणि काही अडचण असल्यास शक्य तितक्या लवकर कळवा\n• डिलिव्हरीनंतर नुकसानीची जोखीम तुमची असेल';

  @override
  String get termsCancelTitle => '8. कॅन्सलेशन';

  @override
  String get termsCancelContent =>
      '• ऑर्डर डिस्पॅच होण्यापूर्वी तुम्ही ॲपमधून किंवा आमच्याशी संपर्क साधून ती रद्द करू शकता\n• ऑर्डर डिस्पॅच झाल्यानंतर ती रद्द करता येत नाही, परंतु आमच्या रिफंड आणि रिटर्न धोरणानुसार परत करता येऊ शकते\n• डिस्पॅचपूर्वी रद्द केलेल्या प्रीपेड ऑर्डरचा रिफंड आमच्या रिफंड आणि रिटर्न धोरणात सांगितल्याप्रमाणे दिला जातो';

  @override
  String get termsReturnsTitle => '9. रिटर्न आणि रिफंड';

  @override
  String get termsReturnsContent =>
      'रिटर्न, रिप्लेसमेंट आणि रिफंड आमच्या रिफंड आणि रिटर्न धोरणानुसार होतात, जे या अटींचा भाग आहे. थोडक्यात:\n\n• रिटर्नची विनंती प्रॉडक्टसाठी दाखवलेल्या रिटर्न कालावधीत ॲपमध्ये करावी लागेल\n• वस्तू न वापरलेल्या आणि मूळ स्थितीत व पॅकेजिंगमध्ये असाव्यात\n• धोरणात नमूद केल्याप्रमाणे काही वस्तू परत करता येत नाहीत\n• परत केलेल्या वस्तूंचा मंजूर रिफंड तुमच्या Taksh वॉलेटमध्ये जमा केला जातो';

  @override
  String get termsOffersTitle => '10. ऑफर आणि थर्ड-पार्टी विक्रेते';

  @override
  String get termsOffersContent =>
      '• ऑफर, डिस्काउंट आणि कूपन यांच्या स्वतःच्या अटी, वैधता आणि वापर मर्यादा असतात आणि ते कधीही मागे घेतले किंवा बदलले जाऊ शकतात\n• काही प्रॉडक्ट्स थर्ड-पार्टी विक्रेत्यांकडून विकले जातात आणि आमच्या फुलफिलमेंट सेंटर किंवा डिलिव्हरी पार्टनरमार्फत पोहोचवले जातात. Taksh विक्रीची सुविधा देते आणि, लागू असेल तिथे, विक्रेत्याचे तपशील प्रॉडक्ट पेजवर दाखवले जातात\n• प्लॅटफॉर्मवर थर्ड-पार्टी सेवांच्या लिंक असू शकतात. त्यांच्या कंटेंट किंवा पद्धतींसाठी आम्ही जबाबदार नाही';

  @override
  String get termsIpTitle => '11. बौद्धिक संपदा';

  @override
  String get termsIpContent =>
      'प्लॅटफॉर्मवरील सर्व कंटेंट, ज्यात लोगो, ट्रेडमार्क, टेक्स्ट, ग्राफिक्स, फोटो आणि सॉफ्टवेअर यांचा समावेश आहे, Taksh किंवा त्याच्या लायसन्सधारकांचे आहे आणि भारतीय बौद्धिक संपदा कायद्यांनुसार संरक्षित आहे. आमच्या लेखी परवानगीशिवाय तुम्ही त्याची कॉपी, बदल, वितरण किंवा व्यावसायिक वापर करू शकत नाही.';

  @override
  String get termsPrivacyTitle => '12. गोपनीयता आणि डेटा संरक्षण';

  @override
  String get termsPrivacyContent =>
      'तुमची गोपनीयता आमच्यासाठी महत्त्वाची आहे. आम्ही आमच्या गोपनीयता धोरणात सांगितल्याप्रमाणे तुमचा वैयक्तिक डेटा गोळा करतो आणि वापरतो. प्लॅटफॉर्म वापरून, तुम्ही त्या संकलनाला आणि वापराला संमती देता.';

  @override
  String get termsLiabilityTitle => '13. दायित्वाची मर्यादा';

  @override
  String get termsLiabilityContent =>
      'कायद्याने परवानगी दिलेल्या मर्यादेपर्यंत:\n\n• प्लॅटफॉर्म \"जसे आहे तसे\" आणि \"जसे उपलब्ध आहे तसे\" दिले जाते. ते नेहमी अखंडित किंवा त्रुटीमुक्त असेल असे आम्ही वचन देत नाही\n• अप्रत्यक्ष किंवा परिणामी नुकसानासाठी आम्ही जबाबदार नाही\n• एखाद्या ऑर्डरसंबंधी कोणत्याही दाव्यासाठी आमचे एकूण दायित्व त्या ऑर्डरसाठी तुम्ही भरलेल्या रकमेपर्यंत मर्यादित आहे\n• उत्पादकाची वॉरंटी, असल्यास, उत्पादकाकडून दिली जाते\n\nया अटींमधील कोणतीही गोष्ट ग्राहक संरक्षण कायदा, 2019 अंतर्गत तुमचे हक्क मर्यादित करत नाही.';

  @override
  String get termsIndemnifyTitle => '14. नुकसानभरपाई';

  @override
  String get termsIndemnifyContent =>
      'तुम्ही सहमत आहात की या अटींच्या उल्लंघनामुळे किंवा कोणत्याही कायद्याच्या किंवा इतरांच्या हक्कांच्या उल्लंघनामुळे उद्भवणाऱ्या दावे, नुकसान आणि खर्चांपासून तुम्ही Taksh ला भरपाई द्याल आणि सुरक्षित ठेवाल.';

  @override
  String get termsModTitle => '15. या अटींमधील बदल';

  @override
  String get termsModContent =>
      'आम्ही वेळोवेळी या अटी अपडेट करू शकतो. अपडेट केलेल्या अटी नवीन \"शेवटचे अपडेट\" तारखेसह ॲपमध्ये दाखवल्या जातील. बदलानंतरही तुम्ही प्लॅटफॉर्म वापरत राहिल्यास, तुम्ही अपडेट केलेल्या अटी स्वीकारता.';

  @override
  String get termsTerminationTitle => '16. निलंबन आणि समाप्ती';

  @override
  String get termsTerminationContent =>
      'तुम्ही या अटींचे उल्लंघन केल्यास, प्लॅटफॉर्मचा गैरवापर केल्यास किंवा कायद्याने आवश्यक असल्यास, आम्ही तुमचा ॲक्सेस निलंबित किंवा बंद करू शकतो. तुम्ही कधीही प्लॅटफॉर्म वापरणे थांबवू शकता आणि तुमचे अकाउंट डिलीट करू शकता. समाप्तीपूर्वी निर्माण झालेले हक्क आणि जबाबदाऱ्या कायम राहतात.';

  @override
  String get termsLawTitle => '17. लागू कायदा आणि अधिकारक्षेत्र';

  @override
  String get termsLawContent =>
      'या अटी भारताच्या कायद्यांनुसार नियंत्रित आहेत. लागू कायद्यानुसार ग्राहक म्हणून तुमच्या हक्कांच्या अधीन राहून, वादांवर भोपाळ, मध्य प्रदेश येथील न्यायालयांचे अधिकारक्षेत्र असेल.';

  @override
  String get termsGrievanceTitle => '18. तक्रार अधिकारी';

  @override
  String get termsGrievanceContent =>
      'माहिती तंत्रज्ञान कायदा, 2000 आणि ग्राहक संरक्षण (ई-कॉमर्स) नियम, 2020 नुसार, तुम्ही तुमच्या तक्रारी आमच्या तक्रार अधिकाऱ्याकडे पाठवू शकता:\n\nतक्रार अधिकारी\nTAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED\nईमेल: customersupport@takshallinone.in\nपत्ता: भोपाळ, मध्य प्रदेश, भारत\n\nआम्ही 48 तासांत तक्रार मिळाल्याची पोच देतो आणि एका महिन्याच्या आत ती सोडवण्याचा प्रयत्न करतो.';

  @override
  String get termsContactTitle => '19. आमच्याशी संपर्क साधा';

  @override
  String get termsContactContent =>
      'या अटींबद्दल कोणत्याही प्रश्नासाठी आमच्याशी संपर्क साधा:\n\nईमेल: customersupport@takshallinone.in\nपत्ता: भोपाळ, मध्य प्रदेश, भारत';

  @override
  String get termsAck =>
      'Taksh वापरून, तुम्ही खात्री देता की तुम्ही हे नियम आणि अटी वाचल्या आणि समजून घेतल्या आहेत.';

  @override
  String get refundCommitmentTitle => 'आमची बांधिलकी';

  @override
  String get refundCommitmentContent =>
      'तुमच्या ऑर्डरमध्ये काही चूक असल्यास, रिटर्न, रिप्लेसमेंट, कॅन्सलेशन आणि रिफंड कसे होतात हे हे धोरण स्पष्ट करते.';

  @override
  String get refundReadPolicy =>
      'कृपया हे धोरण काळजीपूर्वक वाचा. ते आमच्या नियम आणि अटींचा भाग आहे.';

  @override
  String get refundEligibilityTitle => '1. रिटर्नसाठी पात्रता';

  @override
  String get refundEligibilityContent =>
      'डिलिव्हरीच्या तारखेपासून मोजल्या जाणाऱ्या प्रॉडक्टच्या रिटर्न कालावधीत तुम्ही रिटर्नची विनंती करू शकता. हा कालावधी प्रॉडक्ट पेजवर दाखवला जातो आणि अन्यथा नमूद केल्याशिवाय 7 दिवसांचा असतो. तुम्ही रिटर्नची विनंती करू शकता जर:';

  @override
  String get refundEligibilityItem1 =>
      'तुम्हाला चुकीची, खराब झालेली किंवा सदोष वस्तू मिळाली, किंवा वर्णनापेक्षा वेगळी वस्तू मिळाली';

  @override
  String get refundEligibilityItem2 =>
      'तुमच्या ऑर्डरमधून पार्ट्स, ॲक्सेसरीज किंवा नग कमी आहेत';

  @override
  String get refundEligibilityItem3 =>
      'साइज, फिट किंवा रंगाची अडचण आहे (जिथे प्रॉडक्टसाठी परवानगी असेल)';

  @override
  String get refundEligibilityItem4 =>
      'वस्तू न वापरलेली आहे आणि मूळ पॅकेजिंग, टॅग आणि लेबल सुरक्षित आहेत';

  @override
  String get refundEligibilityItem5 =>
      'तुम्ही ॲपमध्ये कारण आणि स्पष्ट फोटोंसह विनंती करता';

  @override
  String get refundNonReturnableTitle => '2. परत न होणाऱ्या वस्तू';

  @override
  String get refundNonReturnableContent =>
      'खालील वस्तू परत करता येत नाहीत, जोपर्यंत त्या खराब, सदोष किंवा चुकीच्या आलेल्या नसतील:';

  @override
  String get refundNonReturnableItem1 =>
      'लवकर खराब होणाऱ्या वस्तू, जसे की ताजे अन्न, फळे आणि भाज्या';

  @override
  String get refundNonReturnableItem2 =>
      'उघडलेल्या किंवा वापरलेल्या पर्सनल केअर, हायजीन आणि इंटिमेट वस्तू';

  @override
  String get refundNonReturnableItem3 => 'कस्टमाइज्ड किंवा पर्सनलाइज्ड वस्तू';

  @override
  String get refundNonReturnableItem4 =>
      'डिजिटल प्रॉडक्ट्स, गिफ्ट कार्ड आणि व्हाउचर';

  @override
  String get refundNonReturnableItem5 =>
      'प्रॉडक्ट पेजवर \"परत न होणारे\" असे नमूद केलेले प्रॉडक्ट्स';

  @override
  String get refundNonReturnableItem6 =>
      'डिलिव्हरीनंतर गैरवापरामुळे खराब झालेल्या वस्तू';

  @override
  String get refundProcessTitle => '3. रिटर्न प्रक्रिया';

  @override
  String get refundProcessContent =>
      'वस्तू परत करण्यासाठी या पायऱ्या फॉलो करा:';

  @override
  String get refundStep1Title => 'रिटर्नची विनंती करा';

  @override
  String get refundStep1Desc =>
      '\"तुमच्या ऑर्डर\" मध्ये जा, वस्तू निवडा आणि Return वर टॅप करा. कारण निवडा, 5 पर्यंत फोटो जोडा आणि सबमिट करा.';

  @override
  String get refundStep2Title => 'विनंतीचे पुनरावलोकन';

  @override
  String get refundStep2Desc =>
      'आमची टीम साधारणपणे 24 ते 48 तासांत तुमच्या विनंतीचे पुनरावलोकन करते. तुम्ही ॲपमध्ये स्टेटस पाहू शकता.';

  @override
  String get refundStep3Title => 'वस्तू पॅक करा';

  @override
  String get refundStep3Desc =>
      'वस्तू तिच्या मूळ पॅकेजिंगमध्ये सर्व ॲक्सेसरीज, टॅग आणि इनव्हॉइससह ठेवा.';

  @override
  String get refundStep4Title => 'पिकअप आणि निराकरण';

  @override
  String get refundStep4Desc =>
      'मंजुरी मिळाल्यावर आम्ही पिकअपची व्यवस्था करू किंवा वस्तू परत कशी पाठवायची ते सांगू. वस्तू मिळाल्यावर आणि तपासणी झाल्यावर तुमचा रिफंड किंवा रिप्लेसमेंट प्रोसेस केला जातो.';

  @override
  String get refundTimelineTitle => '4. रिफंडची कालमर्यादा';

  @override
  String get refundTimelineContent =>
      'तुमची रिटर्न विनंती मंजूर झाल्यानंतरची सामान्य कालमर्यादा (प्रत्यक्ष वेळ ठिकाण आणि प्रॉडक्टनुसार बदलू शकतो):';

  @override
  String get refundTimelineItem1Day => 'दिवस 1-2';

  @override
  String get refundTimelineItem1Desc =>
      'वस्तू पिकअप झाली किंवा मिळाली आणि क्वालिटी तपासणी सुरू';

  @override
  String get refundTimelineItem2Day => 'दिवस 3-4';

  @override
  String get refundTimelineItem2Desc => 'क्वालिटी तपासणी पूर्ण आणि रिफंड मंजूर';

  @override
  String get refundTimelineItem3Day => 'दिवस 5-7';

  @override
  String get refundTimelineItem3Desc =>
      'रिफंड तुमच्या Taksh वॉलेटमध्ये जमा किंवा रिप्लेसमेंट रवाना';

  @override
  String get refundProcessingNote =>
      'ही कालमर्यादा अंदाजे आहे. सेल, सुट्ट्यांच्या काळात किंवा अतिरिक्त पडताळणीची गरज असल्यास उशीर होऊ शकतो.';

  @override
  String get refundMethodsTitle => '5. तुम्हाला पैसे परत कसे मिळतात';

  @override
  String get refundMethodsContent =>
      'तुमच्या केसनुसार, तुमची विनंती यापैकी एका प्रकारे निकाली काढली जाते:';

  @override
  String get refundMethodOriginalTitle => 'Taksh वॉलेट क्रेडिट';

  @override
  String get refundMethodOriginalDesc =>
      'मंजूर रिटर्नचा रिफंड तुमच्या Taksh वॉलेटमध्ये जमा होतो आणि पुढील ऑर्डरमध्ये वापरता येतो';

  @override
  String get refundMethodOriginalDays => 'तपासणीनंतर';

  @override
  String get refundMethodCreditTitle => 'रिप्लेसमेंट';

  @override
  String get refundMethodCreditDesc =>
      'तीच वस्तू पुन्हा पाठवली जाते, स्टॉकच्या उपलब्धतेनुसार';

  @override
  String get refundMethodCreditDays => 'स्टॉकनुसार';

  @override
  String get refundMethodBankTitle => 'मूळ पेमेंट पद्धत';

  @override
  String get refundMethodBankDesc =>
      'डिस्पॅचपूर्वी रद्द केलेल्या प्रीपेड ऑर्डरचा रिफंड ज्या कार्ड, UPI किंवा बँक खात्यातून पेमेंट केले होते त्यातच होतो';

  @override
  String get refundMethodBankDays => '5-7 दिवस';

  @override
  String get refundDamagedTitle => '6. खराब किंवा सदोष प्रॉडक्ट';

  @override
  String get refundDamagedContent =>
      'तुम्हाला खराब किंवा सदोष प्रॉडक्ट मिळाल्यास:\n\n• ॲपमध्ये लवकरात लवकर कळवा, शक्यतो डिलिव्हरीच्या 48 तासांच्या आत आणि नेहमी रिटर्न कालावधीत\n• वस्तू आणि तिच्या पॅकेजिंगचे स्पष्ट फोटो जोडा\n• पडताळणीनंतर आम्ही रिप्लेसमेंट किंवा रिफंड देऊ\n• लवकर खराब होणाऱ्या वस्तूंसाठी, डिलिव्हरीच्या वेळी किंवा 24 तासांच्या आत कळवा';

  @override
  String get refundWrongTitle => '7. चुकीच्या प्रॉडक्टची डिलिव्हरी';

  @override
  String get refundWrongContent =>
      'तुम्हाला चुकीचे प्रॉडक्ट मिळाल्यास:\n\n• ॲपमध्ये फोटोसह रिटर्न करा\n• आमच्या चुकीमुळे झालेल्या रिटर्नसाठी तुमच्याकडून कोणतेही शुल्क घेतले जाणार नाही\n• आम्ही योग्य वस्तू पाठवू, स्टॉकनुसार\n• योग्य वस्तू उपलब्ध नसल्यास तुम्हाला रिफंड मिळेल';

  @override
  String get refundPartialTitle => '8. आंशिक रिफंड';

  @override
  String get refundPartialContent =>
      'काही प्रकरणांमध्ये रकमेचा फक्त काही भागच परत केला जाऊ शकतो:';

  @override
  String get refundPartialItem1 =>
      'वस्तूवर वापराच्या खुणा आहेत किंवा आमच्यामुळे न झालेले किरकोळ नुकसान आहे';

  @override
  String get refundPartialItem2 => 'ॲक्सेसरीज, टॅग किंवा मूळ पॅकेजिंग गहाळ आहे';

  @override
  String get refundPartialItem3 =>
      'ऑर्डरचा फक्त काही भाग प्रभावित झाला आहे किंवा परत केला आहे';

  @override
  String get refundPartialItem4 =>
      'ऑर्डरसोबत आलेल्या मोफत किंवा प्रमोशनल वस्तू परत केल्या नाहीत';

  @override
  String get refundExchangeTitle => '9. रिप्लेसमेंट';

  @override
  String get refundExchangeContent =>
      'रिटर्न करताना तुम्ही रिफंडऐवजी रिप्लेसमेंट मागू शकता. आम्ही तीच वस्तू पुन्हा पाठवतो, स्टॉकनुसार. उपलब्ध नसल्यास रक्कम तुमच्या Taksh वॉलेटमध्ये परत जमा केली जाते.';

  @override
  String get refundCancelTitle => '10. कॅन्सलेशन पॉलिसी';

  @override
  String get refundCancelContent =>
      'ऑर्डर डिस्पॅच होण्यापूर्वी तुम्ही ॲपमधून किंवा आमच्याशी संपर्क साधून ती रद्द करू शकता:\n\n• डिस्पॅचपूर्वी रद्द केल्यास कोणतेही शुल्क नाही\n• प्रीपेड ऑर्डरचा रिफंड मूळ पेमेंट पद्धतीत साधारणपणे 5 ते 7 कामकाजाच्या दिवसांत होतो (तुमच्या बँकेचा वेळ वेगळा असू शकतो)\n• कॅश ऑन डिलिव्हरी ऑर्डरमध्ये परत करण्यासाठी कोणतीही रक्कम नसते\n• डिस्पॅचनंतर ऑर्डर रद्द करता येत नाही, पण तुम्ही या पॉलिसीनुसार ती परत करू शकता\n• डिलिव्हरीच्या वेळी ऑर्डर घेण्यास नकार दिल्यास किंवा चुकीच्या पत्त्यामुळे डिलिव्हरी होऊ न शकल्यास, ऑर्डर रद्द होऊ शकते आणि रिफंडमधून डिलिव्हरी शुल्क कापले जाऊ शकते';

  @override
  String get refundContactTitle => '11. रिटर्नसाठी संपर्क';

  @override
  String get refundContactContent =>
      'रिटर्न किंवा रिफंडसाठी मदत हवी आहे? तुमच्या ऑर्डर नंबरसह आम्हाला customersupport@takshallinone.in वर ईमेल करा, आम्ही लवकरात लवकर उत्तर देऊ.\n\nही पॉलिसी ग्राहक संरक्षण अधिनियम, 2019 अंतर्गत तुमच्या अधिकारांवर परिणाम करत नाही.';

  @override
  String get refundSatisfactionTitle => 'आम्ही मदतीसाठी आहोत';

  @override
  String get refundSatisfactionContent =>
      'तुमच्या ऑर्डरमध्ये काही बरोबर नसल्यास, आम्हाला कळवा आणि ते सोडवण्यासाठी आम्ही तुमच्यासोबत काम करू.';

  @override
  String get privacyIntroTitle => 'परिचय';

  @override
  String get privacyIntroContent =>
      'TAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED (\"Taksh\", \"आम्ही\") तुमच्या गोपनीयतेचा आदर करते. ही पॉलिसी सांगते की आम्ही आमच्या मोबाइल ॲपद्वारे कोणता वैयक्तिक डेटा गोळा करतो, का गोळा करतो, त्याचा वापर, शेअरिंग आणि संरक्षण कसे करतो, आणि तुमच्याकडे कोणते पर्याय आहेत. ही माहिती तंत्रज्ञान अधिनियम, 2000, IT (वाजवी सुरक्षा पद्धती आणि प्रक्रिया) नियम, 2011 आणि डिजिटल वैयक्तिक डेटा संरक्षण अधिनियम, 2023 नुसार आहे.';

  @override
  String get privacyAgreeContent =>
      'आमचे ॲप वापरून आणि आम्ही मागू तेथे संमती देऊन, तुम्ही या पॉलिसीमध्ये सांगितलेल्या पद्धतींना सहमती देता.';

  @override
  String get privacyCollectTitle => '1. आम्ही कोणती माहिती गोळा करतो';

  @override
  String get privacyCollectContent =>
      'आम्ही फक्त तीच माहिती गोळा करतो जी ॲप चालवण्यासाठी आणि तुमच्या ऑर्डर पोहोचवण्यासाठी आवश्यक आहे:';

  @override
  String get privacyPersonalTitle => 'तुम्ही देता ती माहिती';

  @override
  String get privacyPersonalContent =>
      '• नाव आणि मोबाइल नंबर (OTP ने साइन इन करण्यासाठी)\n• ईमेल पत्ता, तुम्ही दिल्यास\n• डिलिव्हरीचे पत्ते आणि पिनकोड\n• तुम्ही जोडू इच्छिता ते प्रोफाइल तपशील';

  @override
  String get privacyUsageTitle => 'डिव्हाइस आणि वापर डेटा';

  @override
  String get privacyUsageContent =>
      '• डिव्हाइसची माहिती (मॉडेल, ऑपरेटिंग सिस्टम, ॲप व्हर्जन)\n• लोकेशन, फक्त तुमच्या परवानगीने, जेणेकरून तुमच्याकडे काय डिलिव्हर होऊ शकते ते दाखवता येईल\n• समस्या दूर करण्यासाठी तांत्रिक लॉग (उदा. ॲप आमच्या सर्व्हरशी संवाद साधताना येणाऱ्या त्रुटी)\n• ऑर्डर अपडेट पाठवण्यासाठी नोटिफिकेशन टोकन';

  @override
  String get privacyTransactionTitle => 'ऑर्डर आणि पेमेंट डेटा';

  @override
  String get privacyTransactionContent =>
      '• ऑर्डर, डिलिव्हरी आणि रिटर्नचे तपशील\n• पेमेंटची स्थिती आणि ट्रान्झॅक्शन रेफरन्स. कार्ड, UPI आणि बँक तपशील आमच्या पेमेंट गेटवेद्वारे हाताळले जातात आणि आम्ही ते स्टोअर करत नाही\n• रिटर्न विनंतीसोबत तुम्ही अपलोड केलेले फोटो\n• तुम्ही दिलेले रिव्ह्यू आणि रेटिंग';

  @override
  String get privacyUseTitle => '2. आम्ही तुमची माहिती कशी वापरतो';

  @override
  String get privacyUseContent => 'आम्ही तुमची माहिती यासाठी वापरतो:';

  @override
  String get privacyUseItem1 =>
      'तुमचे अकाउंट तयार करणे आणि OTP ने पडताळणी करणे';

  @override
  String get privacyUseItem2 =>
      'तुमच्या ऑर्डर प्रोसेस, डिलिव्हर आणि ट्रॅक करणे';

  @override
  String get privacyUseItem3 => 'पेमेंट, कॅन्सलेशन, रिटर्न आणि रिफंड हाताळणे';

  @override
  String get privacyUseItem4 =>
      'ग्राहक सहाय्य देणे आणि तुमच्या प्रश्नांची उत्तरे देणे';

  @override
  String get privacyUseItem5 => 'ऑर्डर अपडेट आणि महत्त्वाच्या सूचना पाठवणे';

  @override
  String get privacyUseItem6 =>
      'तुमच्या ठिकाणी उपलब्ध प्रॉडक्ट आणि डिलिव्हरी पर्याय दाखवणे';

  @override
  String get privacyUseItem7 =>
      'ऑफर आणि प्रमोशन पाठवणे, फक्त तुमची संमती असल्यास';

  @override
  String get privacyUseItem8 =>
      'ॲप अधिक चांगले आणि सुरक्षित ठेवणे, तसेच फसवणूक ओळखणे आणि रोखणे';

  @override
  String get privacyUseItem9 => 'कायदेशीर बंधनांचे पालन करणे';

  @override
  String get privacySharingTitle => '3. माहिती शेअर करणे';

  @override
  String get privacySharingContent =>
      'आम्ही तुमचा वैयक्तिक डेटा विकत नाही. आम्ही तो फक्त या प्रकरणांमध्ये शेअर करतो:';

  @override
  String get privacyProvidersTitle => 'सेवा प्रदाते';

  @override
  String get privacyProvidersContent =>
      'पेमेंट गेटवे, SMS आणि नोटिफिकेशन प्रदाते, क्लाउड होस्टिंग प्रदाते, जे गोपनीयतेच्या बंधनांअंतर्गत आमच्या वतीने डेटा प्रोसेस करतात.';

  @override
  String get privacyPartnersTitle => 'विक्रेते आणि डिलिव्हरी पार्टनर';

  @override
  String get privacyPartnersContent =>
      'विक्रेते, फुलफिलमेंट सेंटर आणि डिलिव्हरी पार्टनरना तुमचे नाव, पत्ता, फोन नंबर आणि ऑर्डर तपशील फक्त तुमची ऑर्डर तयार करण्यासाठी आणि पोहोचवण्यासाठी मिळतात.';

  @override
  String get privacyLegalTitle => 'कायदेशीर आवश्यकता';

  @override
  String get privacyLegalContent =>
      'जेव्हा कायदा, न्यायालयीन आदेश किंवा सरकारी प्राधिकरणाची विनंती याची मागणी करते, किंवा आमचे वापरकर्ते आणि Taksh यांचे अधिकार आणि सुरक्षितता जपण्यासाठी.';

  @override
  String get privacyTransferTitle => 'व्यवसाय हस्तांतरण';

  @override
  String get privacyTransferContent =>
      'Taksh चे इतर एखाद्या व्यवसायात विलीनीकरण झाल्यास किंवा त्याचे अधिग्रहण झाल्यास, तुमचा डेटा त्याला हस्तांतरित केला जाऊ शकतो, आणि तो वेगळ्या पॉलिसीअंतर्गत येण्यापूर्वी आम्ही तुम्हाला कळवू.';

  @override
  String get privacySecurityTitle => '4. डेटा सुरक्षा';

  @override
  String get privacySecurityContent =>
      'तुमच्या डेटाच्या संरक्षणासाठी आम्ही योग्य तांत्रिक आणि संस्थात्मक उपाय वापरतो:\n\n• ट्रान्झिटमध्ये डेटाचे एन्क्रिप्शन\n• ॲक्सेस कंट्रोल आणि ऑथेंटिकेशन\n• ॲक्सेस फक्त अधिकृत कर्मचाऱ्यांपुरता मर्यादित\n• पेमेंट सुरक्षित पेमेंट गेटवेद्वारे हाताळले जाते';

  @override
  String get privacySecurityNote =>
      'ट्रान्समिशन किंवा स्टोरेजची कोणतीही पद्धत 100% सुरक्षित नसते. कृपया तुमचा OTP कधीही कोणाशीही शेअर करू नका.';

  @override
  String get privacyRightsTitle => '5. तुमचे अधिकार';

  @override
  String get privacyRightsContent =>
      'लागू कायद्याच्या अधीन राहून, तुम्हाला हे अधिकार आहेत:';

  @override
  String get privacyRightsItem1 =>
      'ॲक्सेस: आमच्याकडे तुमचा कोणता वैयक्तिक डेटा आहे ते जाणून घेणे';

  @override
  String get privacyRightsItem2 =>
      'दुरुस्ती: चुकीचा डेटा अपडेट किंवा दुरुस्त करणे';

  @override
  String get privacyRightsItem3 =>
      'हटवणे: ॲपमधून किंवा आम्हाला ईमेल करून तुमचे अकाउंट आणि डेटा हटवणे';

  @override
  String get privacyRightsItem4 => 'कधीही संमती मागे घेणे';

  @override
  String get privacyRightsItem5 => 'प्रमोशनल मेसेजमधून बाहेर पडणे';

  @override
  String get privacyRightsItem6 =>
      'तुमचा मृत्यू किंवा अक्षमतेच्या परिस्थितीत तुमचे अधिकार वापरण्यासाठी एखाद्या व्यक्तीला नॉमिनेट करणे';

  @override
  String get privacyRightsItem7 => 'आमच्या तक्रार अधिकाऱ्याकडे तक्रार नोंदवणे';

  @override
  String get privacyCookiesTitle => '6. ॲप परवानग्या';

  @override
  String get privacyCookiesContent =>
      'ॲप या परवानग्या मागू शकते:\n\n• लोकेशन: तुमच्या जवळ डिलिव्हरीची उपलब्धता दाखवण्यासाठी\n• नोटिफिकेशन: ऑर्डर अपडेट आणि ऑफरसाठी\n• कॅमेरा आणि फोटो: रिटर्न विनंती किंवा प्रोफाइलमध्ये फोटो जोडण्यासाठी\n\nतुम्ही डिव्हाइस सेटिंग्जमध्ये कोणतीही परवानगी बदलू शकता. त्यांच्याशिवाय काही सुविधा काम करू शकत नाहीत.';

  @override
  String get privacyLinksTitle => '7. थर्ड-पार्टी लिंक';

  @override
  String get privacyLinksContent =>
      'ॲपमध्ये थर्ड-पार्टी वेबसाइट किंवा सेवांच्या लिंक असू शकतात. त्यांच्या गोपनीयता पद्धतींसाठी आम्ही जबाबदार नाही, म्हणून कृपया त्यांची पॉलिसी वाचा.';

  @override
  String get privacyChildrenTitle => '8. मुलांची गोपनीयता';

  @override
  String get privacyChildrenContent =>
      'आमची सेवा 18 वर्षे आणि त्याहून अधिक वयाच्या लोकांसाठी आहे. आम्ही पालक किंवा संरक्षकाच्या संमतीशिवाय जाणूनबुजून मुलांचा वैयक्तिक डेटा गोळा करत नाही. एखाद्या मुलाने आम्हाला डेटा दिला आहे असे तुम्हाला वाटत असल्यास, कृपया आमच्याशी संपर्क साधा, आम्ही तो हटवू.';

  @override
  String get privacyRetentionTitle => '9. डेटा जतन';

  @override
  String get privacyRetentionContent =>
      'तुमचे अकाउंट सक्रिय आहे तोपर्यंत आणि आमच्या सेवा देण्यासाठी आवश्यक आहे तोपर्यंत आम्ही तुमचा डेटा ठेवतो. त्यानंतर आम्ही फक्त कायद्यानुसार आवश्यक असलेलाच डेटा ठेवतो, जसे की इन्व्हॉइस आणि व्यवहार रेकॉर्ड, किंवा वाद सोडवण्यासाठी आवश्यक असलेला. त्यानंतर तो हटवला किंवा निनावी केला जातो. तुम्ही ॲपमध्ये तुमचे अकाउंट हटवल्यास (प्रोफाइल > अकाउंट हटवा), आम्ही तुमचे प्रोफाइल, सेव्ह केलेले पत्ते आणि बँक तपशील काढून टाकतो आणि तुमचे नाव व मोबाइल नंबर निनावी करतो; ऑर्डर आणि इन्व्हॉइस रेकॉर्ड कायद्यानुसार तुमच्या नावाशिवाय ठेवले जातात.';

  @override
  String get privacyInternationalTitle => '10. डेटा स्टोरेज आणि हस्तांतरण';

  @override
  String get privacyInternationalContent =>
      'आमचे सेवा प्रदाते भारतातील किंवा भारताबाहेरील सर्व्हरवर डेटा स्टोअर किंवा प्रोसेस करू शकतात. जेथे डेटा भारताबाहेर प्रोसेस होतो, तेथे कायद्यानुसार तो सुरक्षित राहील याची खात्री करण्यासाठी आम्ही पावले उचलतो.';

  @override
  String get privacyChangesTitle => '11. या पॉलिसीमधील बदल';

  @override
  String get privacyChangesContent =>
      'आम्ही वेळोवेळी ही पॉलिसी अपडेट करू शकतो. नवीन व्हर्जन नवीन \"शेवटचे अपडेट\" तारखेसह ॲपमध्ये दाखवले जाईल.';

  @override
  String get privacyContactTitle => '12. संपर्क आणि तक्रार अधिकारी';

  @override
  String get privacyContactContent =>
      'तुमच्या डेटाशी संबंधित प्रश्न, विनंत्या किंवा तक्रारींसाठी आमच्या तक्रार अधिकाऱ्याशी संपर्क साधा:\n\nतक्रार अधिकारी\nTAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED\nईमेल: customersupport@takshallinone.in\nपत्ता: भोपाळ, मध्य प्रदेश, भारत\n\nआम्ही 48 तासांत विनंती मिळाल्याची पोच देतो आणि एका महिन्याच्या आत ती सोडवण्याचा प्रयत्न करतो.';

  @override
  String get privacyMattersTitle => 'तुमची गोपनीयता महत्त्वाची आहे';

  @override
  String get privacyMattersContent =>
      'आम्ही तुमचा डेटा जबाबदारीने आणि फक्त येथे सांगितलेल्या उद्देशांसाठीच हाताळतो.';

  @override
  String get ourStoryContent =>
      'Taksh हे TAKSH ALL IN ONE ECOMMERCE & LOGISTICS WITH MULTI SERVICES PRIVATE LIMITED द्वारे चालवले जाणारे शॉपिंग ॲप आहे, जे रोजच्या वापरातील वस्तू तुमच्या दारापर्यंत जलद आणि विश्वासार्हपणे पोहोचवण्यासाठी बनवले आहे. आम्ही स्थानिक विक्रेते आणि फुलफिलमेंट सेंटरसोबत काम करतो, जेणेकरून तुम्ही निवडक भागांत 30 मिनिटांत एक्सप्रेस डिलिव्हरी, नेक्स्ट-डे डिलिव्हरी किंवा स्टँडर्ड डिलिव्हरी निवडू शकता, आणि ऑनलाइन किंवा उपलब्ध असेल तेथे कॅश ऑन डिलिव्हरीने पेमेंट करू शकता.';

  @override
  String get ourMissionContent =>
      'रोजची खरेदी सोपी, जलद आणि विश्वासार्ह बनवणे, स्पष्ट किमती, अस्सल प्रॉडक्ट आणि प्रामाणिक सेवेसह, आणि स्थानिक व्यवसायांना पाठिंबा देत.';

  @override
  String get ourVisionContent =>
      'असे शॉपिंग ॲप बनणे ज्यावर संपूर्ण भारतातील लोक आपल्या रोजच्या गरजांसाठी विश्वास ठेवतील, जिथे त्यांना हवे ते मिळेल आणि हवे तेव्हा मिळेल.';

  @override
  String get trustTransparencyDesc =>
      'प्रत्येक टप्प्यावर स्पष्ट किमती, स्पष्ट धोरणे आणि प्रामाणिक संवाद.';

  @override
  String get qualityFirstDesc =>
      'आम्ही विक्रेते आणि पार्टनरसोबत मिळून अस्सल आणि चांगल्या स्थितीतील प्रॉडक्ट देण्याचा प्रयत्न करतो.';

  @override
  String get customerCentricityDesc =>
      'आमचे ग्राहक आमच्या प्रत्येक कामाच्या केंद्रस्थानी आहेत. तुमच्या अभिप्रायामुळे आम्ही अधिक चांगले होतो.';

  @override
  String get sustainabilityDesc =>
      'आम्ही स्थानिक विक्रेते आणि फुलफिलमेंट सेंटरसोबत काम करतो, जेणेकरून डिलिव्हरी जलद होईल आणि स्थानिक व्यवसायांना आधार मिळेल.';

  @override
  String get innovationDesc =>
      'खरेदी सोपी करण्यासाठी आम्ही आमचे ॲप आणि सेवा सतत सुधारत राहतो.';

  @override
  String get whatWeOfferContent =>
      '• प्रॉडक्टची विस्तृत श्रेणी: मंजूर विक्रेत्यांकडून अनेक कॅटेगरीमध्ये वाढती निवड\n\n• सोयीची डिलिव्हरी: निवडक भागांत जलद डिलिव्हरी (वेळ अंदाजे आहे), नेक्स्ट-डे आणि स्टँडर्ड डिलिव्हरी\n\n• सुरक्षित पेमेंट: सुरक्षित पेमेंट गेटवेद्वारे ऑनलाइन पेमेंट करा, किंवा उपलब्ध असेल तेथे कॅश ऑन डिलिव्हरी निवडा\n\n• सोपे रिटर्न: रिटर्न कालावधीत पात्र वस्तूंसाठी ॲपमध्ये रिटर्न करा\n\n• सहाय्य: आम्हाला कधीही लिहा, आम्ही तुम्हाला उत्तर देऊ';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String get addressLabel => 'पत्ता';

  @override
  String get addressValue => 'भोपाळ, मध्य प्रदेश, भारत';

  @override
  String get updateProfileTitle => 'प्रोफाइल अपडेट करा';

  @override
  String get firstName => 'पहिले नाव';

  @override
  String get lastName => 'आडनाव';

  @override
  String get mobileLabel => 'मोबाइल';

  @override
  String get saveDetails => 'तपशील सेव्ह करा';

  @override
  String get enterValidName => 'कृपया वैध नाव टाका';

  @override
  String get joinDeliveryManTitle => 'डिलिव्हरी मॅन म्हणून सामील व्हा';

  @override
  String get fillDetailsDelivery =>
      'डिलिव्हरी पार्टनर म्हणून सामील होण्यासाठी तुमचे तपशील भरा';

  @override
  String get nameLabel => 'नाव';

  @override
  String get nameRequired => 'नाव आवश्यक आहे';

  @override
  String get mobileRequired => 'मोबाइल नंबर आवश्यक आहे';

  @override
  String get emailRequired => 'ईमेल आवश्यक आहे';

  @override
  String get pincodeLabel => 'पिनकोड';

  @override
  String get pincodeInvalidLength => 'पिनकोड 6 अंकी असावा';

  @override
  String get pincodeInvalidFormat => 'पिनकोडमध्ये फक्त अंक असावेत';

  @override
  String get descriptionLabel => 'वर्णन';

  @override
  String get descriptionRequired => 'वर्णन आवश्यक आहे';

  @override
  String get submitRequest => 'विनंती पाठवा';

  @override
  String get requiredFieldsNote => '* आवश्यक फील्ड';

  @override
  String fillDetailsRequest(String type) {
    return '$type ची विनंती करण्यासाठी तुमचे तपशील भरा';
  }

  @override
  String get invalidEmail => 'वैध ईमेल पत्ता टाका';

  @override
  String get passwordRequired => 'पासवर्ड आवश्यक आहे';

  @override
  String get passwordMinLength => 'पासवर्ड किमान 8 अक्षरांचा असावा';

  @override
  String get passwordComplexity =>
      'पासवर्डमध्ये अपरकेस, लोअरकेस आणि अंक असावेत';

  @override
  String get confirmPasswordRequired => 'पासवर्डची पुष्टी आवश्यक आहे';

  @override
  String get passwordsDoNotMatch => 'पासवर्ड जुळत नाहीत';

  @override
  String get nameMinLength => 'नाव किमान 2 अक्षरांचे असावे';

  @override
  String get appDevelopment => 'ॲप डेव्हलपमेंट';

  @override
  String get webDevelopment => 'वेब डेव्हलपमेंट';

  @override
  String get orderSummary => 'ऑर्डर सारांश';

  @override
  String get subtotal => 'उप-एकूण';

  @override
  String get deliveryCharges => 'डिलिव्हरी शुल्क';

  @override
  String get platformFee => 'प्लॅटफॉर्म फी';

  @override
  String get takshCharge => 'Taksh शुल्क';

  @override
  String get quickDeliveryFee => 'क्विक डिलिव्हरी फी';

  @override
  String get cgst => 'CGST';

  @override
  String get sgst => 'SGST';

  @override
  String get discountLabel => 'सूट';

  @override
  String get otherCharges => 'इतर शुल्क';

  @override
  String get free => 'मोफत';

  @override
  String get totalAmount => 'एकूण रक्कम';

  @override
  String get returnOrder => 'ऑर्डर परत करा';

  @override
  String get needHelp => 'मदत हवी आहे';

  @override
  String get orderIssues => 'तुम्हाला या ऑर्डरमध्ये काही समस्या आहे का?';

  @override
  String get chatWithUs => 'आमच्याशी चॅट करा';

  @override
  String get sendEmail => 'आम्हाला ईमेल पाठवा';

  @override
  String get returnFunctionalityComing =>
      'रिटर्नची सुविधा लवकरच उपलब्ध होईल. मदतीसाठी तुम्ही सपोर्टशी संपर्क साधू शकता.';

  @override
  String get noCategoriesAvailable => 'कोणतीही कॅटेगरी उपलब्ध नाही';

  @override
  String get description => 'वर्णन';

  @override
  String get similarProducts => 'समान प्रॉडक्ट';

  @override
  String get selectVariant => 'व्हेरिएंट निवडा';

  @override
  String get ratings => 'रेटिंग';

  @override
  String get failedToLoadProduct => 'प्रॉडक्ट लोड करता आले नाही';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get searching => 'शोधत आहे...';

  @override
  String get recentSearches => 'अलीकडील शोध';

  @override
  String typeMinCharsToSearch(int count) {
    return 'शोध सुरू करण्यासाठी किमान $count अक्षरे टाइप करा';
  }

  @override
  String get inStock => 'स्टॉकमध्ये आहे';

  @override
  String get outOfStock => 'स्टॉकमध्ये नाही';

  @override
  String get checkout => 'चेकआउट';

  @override
  String get deliveryOptions => 'डिलिव्हरी पर्याय';

  @override
  String get priceDetails => 'किंमत तपशील';

  @override
  String get placeOrder => 'ऑर्डर करा';

  @override
  String get proceedToPay => 'पेमेंटसाठी पुढे जा';

  @override
  String get addAddress => 'पत्ता जोडा';

  @override
  String get loadingOrderDetails => 'ऑर्डर तपशील लोड होत आहेत...';

  @override
  String get addAddressToContinue =>
      'पुढे जाण्यासाठी कृपया डिलिव्हरी पत्ता जोडा';

  @override
  String get paymentSuccess => 'पेमेंट यशस्वी';

  @override
  String get paymentFailed => 'पेमेंट अयशस्वी';

  @override
  String get orderPlacedSuccessfully => 'तुमची ऑर्डर यशस्वीरित्या दिली गेली!';

  @override
  String get somethingWentWrongPayment =>
      'तुमच्या पेमेंटमध्ये काहीतरी चूक झाली';

  @override
  String get viewOrder => 'ऑर्डर पाहा';

  @override
  String get continueShopping => 'खरेदी सुरू ठेवा';

  @override
  String get selectAddress => 'पत्ता निवडा';

  @override
  String get myAddresses => 'माझे पत्ते';

  @override
  String get noAddressesSaved => 'कोणताही पत्ता सेव्ह केलेला नाही';

  @override
  String get addFirstAddress => 'सुरुवात करण्यासाठी तुमचा पहिला पत्ता जोडा';

  @override
  String get deleteAddress => 'पत्ता हटवा';

  @override
  String get deleteAddressConfirm =>
      'तुम्हाला खरोखर हा पत्ता हटवायचा आहे का? ही क्रिया पूर्ववत करता येणार नाही.';

  @override
  String get setDefault => 'डिफॉल्ट सेट करा';

  @override
  String get addNewAddress => 'नवीन पत्ता जोडा';

  @override
  String get editAddress => 'पत्ता बदला';

  @override
  String get selectLocationOnMap => 'मॅपवर लोकेशन निवडा';

  @override
  String get locationSelected => 'लोकेशन निवडले';

  @override
  String get tapToPickLocation => 'मॅपवर लोकेशन निवडण्यासाठी टॅप करा';

  @override
  String get addressType => 'पत्त्याचा प्रकार';

  @override
  String get recipientName => 'प्राप्तकर्त्याचे नाव';

  @override
  String get enterRecipientName => 'प्राप्तकर्त्याचे पूर्ण नाव टाका';

  @override
  String get labelOther => 'लेबल (उदा., मित्राचे घर)';

  @override
  String get enterLabel => 'या पत्त्यासाठी लेबल टाका';

  @override
  String get houseFlatNo => 'घर/फ्लॅट/ब्लॉक नंबर';

  @override
  String get enterHouseNo => 'घर किंवा फ्लॅट नंबर टाका';

  @override
  String get landmarkOptional => 'लँडमार्क (पर्यायी)';

  @override
  String get landmarkHint => 'उदा.: सिटी मॉलजवळ';

  @override
  String get city => 'शहर';

  @override
  String get enterCity => 'शहर टाका';

  @override
  String get state => 'राज्य';

  @override
  String get enterState => 'राज्य टाका';

  @override
  String get pincode => 'पिनकोड';

  @override
  String get enterPincode => 'पिनकोड टाका';

  @override
  String get pincodeLengthError => 'पिनकोड 6 अंकी असावा';

  @override
  String get setAsDefaultAddress => 'डिफॉल्ट पत्ता म्हणून सेट करा';

  @override
  String get setAsDefaultSubtitle =>
      'डिलिव्हरीसाठी हा पत्ता डिफॉल्ट म्हणून वापरला जाईल';

  @override
  String get updateAddress => 'पत्ता अपडेट करा';

  @override
  String get saveAddress => 'पत्ता सेव्ह करा';

  @override
  String get pleaseEnterRecipientName => 'कृपया प्राप्तकर्त्याचे नाव टाका';

  @override
  String get pleaseEnterHouseNo => 'कृपया घर/फ्लॅट नंबर टाका';

  @override
  String get required => 'आवश्यक';

  @override
  String get pleaseSelectLocation => 'कृपया नकाशावर ठिकाण निवडा';

  @override
  String get ourStory => 'आमची कहाणी';

  @override
  String get ourMission => 'आमचे मिशन';

  @override
  String get ourVision => 'आमचे व्हिजन';

  @override
  String get ourCoreValues => 'आमची मूलभूत मूल्ये';

  @override
  String get trustTransparency => 'विश्वास आणि पारदर्शकता';

  @override
  String get qualityFirst => 'गुणवत्ता प्रथम';

  @override
  String get customerCentricity => 'ग्राहक केंद्रितता';

  @override
  String get sustainability => 'स्थानिक प्रथम';

  @override
  String get innovation => 'नावीन्य';

  @override
  String get whatWeOffer => 'आम्ही काय देतो';

  @override
  String get ourImpact => 'Taksh वरून खरेदी का करावी';

  @override
  String get aboutHighlightLocal => 'स्थानिक विक्रेते';

  @override
  String get aboutHighlightReturns => 'सोपे रिटर्न';

  @override
  String get aboutHighlightCod => 'कॅश ऑन डिलिव्हरी';

  @override
  String get aboutHighlightPayments => 'सुरक्षित पेमेंट';

  @override
  String get aboutHighlightDelivery => 'सोयीस्कर डिलिव्हरी';

  @override
  String get aboutHighlightExpress => 'निवडक भागांत जलद डिलिव्हरी';

  @override
  String get happyCustomers => 'आनंदी ग्राहक';

  @override
  String get products => 'प्रॉडक्ट्स';

  @override
  String get brands => 'ब्रँड्स';

  @override
  String get cities => 'शहरे';

  @override
  String get rating => 'रेटिंग';

  @override
  String get getInTouch => 'संपर्क करा';

  @override
  String redirectingToCart(String seconds) {
    return '$seconds सेकंदांत कार्टवर नेले जात आहे';
  }

  @override
  String errorCode(String code) {
    return 'एरर कोड: $code';
  }

  @override
  String get backToHome => 'होमवर परत जा';

  @override
  String get orderNumberLabel => 'ऑर्डर नंबर';

  @override
  String get searchForProducts => 'प्रॉडक्ट्स शोधा';

  @override
  String get searchForProductsHint => 'प्रॉडक्ट्स शोधा';

  @override
  String get noResultsFound => 'कोणतेही परिणाम सापडले नाहीत';

  @override
  String get noProductsFound => 'कोणतेही प्रॉडक्ट सापडले नाही';

  @override
  String get edit => 'एडिट करा';

  @override
  String get search => 'शोधा';

  @override
  String get productDetails => 'प्रॉडक्ट तपशील';

  @override
  String get searchProducts => 'प्रॉडक्ट्स शोधा';

  @override
  String get quick => 'क्विक';

  @override
  String get services => 'सेवा';

  @override
  String get helpSupport => 'मदत आणि सपोर्ट';

  @override
  String get standard => 'स्टँडर्ड';

  @override
  String get failedToLoadAddresses => 'पत्ते लोड करता आले नाहीत';

  @override
  String get couldNotDeleteAddress =>
      'पत्ता डिलीट करता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get couldNotUpdateAddress =>
      'पत्ता अपडेट करता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get couldNotAddAddress =>
      'पत्ता जोडता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get couldNotSetDefaultAddress =>
      'डिफॉल्ट पत्ता सेट करता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get delete => 'डिलीट करा';

  @override
  String get maybeLater => 'नंतर कधीतरी';

  @override
  String get enable => 'सुरू करा';

  @override
  String get enableLocation => 'लोकेशन सुरू करा';

  @override
  String get home => 'होम';

  @override
  String get locationEnabledMessage =>
      'लोकेशन सुरू झाले! जवळची दुकाने दाखवत आहोत...';

  @override
  String get nearbyStores => 'जवळची दुकाने';

  @override
  String get findNearbyStores => 'जवळची दुकाने शोधा';

  @override
  String get loadingNearbyStores => 'जवळची दुकाने लोड होत आहेत...';

  @override
  String get skipForNow => 'आत्ता वगळा';

  @override
  String get useCurrentLocation => 'सध्याचे लोकेशन वापरा';

  @override
  String get autoDetectLocation => 'तुमचा डिलिव्हरी पत्ता आपोआप शोधा';

  @override
  String get yourAppContent => 'तुमच्या ॲपचा मजकूर';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get locationServices => 'लोकेशन सेवा';

  @override
  String get currentLocation => 'सध्याचे लोकेशन';

  @override
  String get disableLocation => 'लोकेशन बंद करा';

  @override
  String get ok => 'ठीक आहे';

  @override
  String get locationAccess => 'लोकेशन ॲक्सेस';

  @override
  String get notNow => 'आत्ता नाही';

  @override
  String get allow => 'परवानगी द्या';

  @override
  String get locationPermissionRequired => 'लोकेशन परवानगी आवश्यक आहे';

  @override
  String get openSettings => 'सेटिंग्ज उघडा';

  @override
  String get permissionPermanentlyDenied => 'परवानगी कायमची नाकारली';

  @override
  String get appSettings => 'ॲप सेटिंग्ज';

  @override
  String get locationServicesDisabled => 'लोकेशन सेवा बंद आहेत';

  @override
  String get allowLocationAccess => 'लोकेशन ॲक्सेसला परवानगी द्या';

  @override
  String get permissionUIComponents => 'लोकेशन परवानगी UI घटक';

  @override
  String get showBottomSheet => 'बॉटम शीट दाखवा';

  @override
  String get showRationaleDialog => 'कारण सांगणारा डायलॉग दाखवा';

  @override
  String get showSettingsDialog => 'सेटिंग्ज डायलॉग दाखवा';

  @override
  String get requestPermissionFullFlow => 'परवानगी मागा (संपूर्ण प्रक्रिया)';

  @override
  String get getCurrentLocation => 'सध्याचे लोकेशन मिळवा';

  @override
  String get locationPermissionGranted => 'लोकेशन परवानगी मिळाली';

  @override
  String get grantLocationPermission => 'लोकेशन परवानगी द्या';

  @override
  String get dataAlreadyLoaded => 'अद्ययावत';

  @override
  String get searchSavedAddresses => 'सेव्ह केलेले पत्ते शोधा';

  @override
  String get searchCategories => 'कॅटेगरी शोधा...';

  @override
  String get searchRestaurantsDishes => 'प्रॉडक्ट्स, ब्रँड्स आणि सेवा शोधा...';

  @override
  String get searchAreaStreetName => 'परिसर, रस्त्याचे नाव शोधा...';

  @override
  String get joinAsVendorTitle => 'विक्रेता म्हणून सामील व्हा';

  @override
  String get vendorFillDetails =>
      'तुमच्या विक्रेता दुकानाचा तपशील भरा. आवश्यक फील्ड * ने दर्शवले आहेत';

  @override
  String get vendorShopDetails => 'दुकानाचा तपशील';

  @override
  String get vendorShopDetailsSubtitle => 'तुमच्या दुकानाची माहिती टाका';

  @override
  String get vendorOwnerDetails => 'मालकाचा तपशील';

  @override
  String get vendorOwnerDetailsSubtitle => 'मालकाची माहिती टाका';

  @override
  String get vendorDocuments => 'कागदपत्रे';

  @override
  String get vendorDocumentsSubtitle =>
      'पडताळणीसाठी आवश्यक कागदपत्रे अपलोड करा';

  @override
  String get vendorShopName => 'दुकानाचे नाव';

  @override
  String get vendorShopNameHint => 'दुकानाचे नाव टाका';

  @override
  String get vendorShopAddress => 'दुकानाचा पत्ता';

  @override
  String get vendorShopAddressHint => 'दुकानाचा पूर्ण पत्ता टाका';

  @override
  String get vendorShopPincode => 'दुकानाचा पिनकोड';

  @override
  String get vendorShopPincodeHint => '6 अंकी पिनकोड टाका';

  @override
  String get vendorShopLocation => 'दुकानाचे लोकेशन *';

  @override
  String get vendorShopImages => 'दुकानाचे फोटो *';

  @override
  String get vendorShopImagesSubtitle => 'दुकानाचे 5 पर्यंत फोटो अपलोड करा';

  @override
  String get vendorOwnerName => 'मालकाचे नाव';

  @override
  String get vendorOwnerNameHint => 'मालकाचे पूर्ण नाव टाका';

  @override
  String get vendorOwnerAddress => 'मालकाचा पत्ता';

  @override
  String get vendorOwnerAddressHint => 'मालकाचा पूर्ण पत्ता टाका';

  @override
  String get vendorOwnerPincode => 'मालकाचा पिनकोड';

  @override
  String get vendorOwnerPincodeHint => '6 अंकी पिनकोड टाका';

  @override
  String get vendorOwnerLocation => 'मालकाचे लोकेशन *';

  @override
  String get vendorMobileNumber => 'मोबाइल नंबर';

  @override
  String get vendorMobileNumberHint => '10 अंकी मोबाइल नंबर टाका';

  @override
  String get vendorEmailId => 'ईमेल आयडी';

  @override
  String get vendorEmailIdHint => 'ईमेल पत्ता टाका';

  @override
  String get vendorOwnerImages => 'मालकाचे फोटो *';

  @override
  String get vendorOwnerImagesSubtitle => 'मालकाचे 2 पर्यंत फोटो अपलोड करा';

  @override
  String get vendorPickLocation => 'नकाशावरून लोकेशन निवडा';

  @override
  String get vendorAadharCard => 'आधार कार्ड';

  @override
  String get vendorPanCard => 'पॅन कार्ड';

  @override
  String get vendorBankAccount => 'बँक खाते';

  @override
  String get vendorGstNumber => 'GST नंबर';

  @override
  String get vendorNonGstCertificate => 'नॉन GST प्रमाणपत्र';

  @override
  String get vendorNonGstCertificateSubtitle => 'नॉन GST प्रमाणपत्र अपलोड करा';

  @override
  String get vendorMsmeCertificate => 'MSME प्रमाणपत्र';

  @override
  String get vendorMsmeCertificateSubtitle =>
      'MSME प्रमाणपत्र अपलोड करा (लागू असल्यास)';

  @override
  String get vendorFssaiCertificate => 'FSSAI प्रमाणपत्र *';

  @override
  String get vendorFssaiCertificateSubtitle =>
      'खाद्य व्यवसायांसाठी FSSAI परवाना अपलोड करा';

  @override
  String get vendorShopAgreement => 'दुकानाचा करार';

  @override
  String get vendorShopAgreementSubtitle => 'दुकानाचा करार अपलोड करा (पर्यायी)';

  @override
  String get vendorSubmitApplication => 'अर्ज सबमिट करा';

  @override
  String get vendorAadharDetails => 'आधार तपशील';

  @override
  String get vendorAadharNumber => 'आधार नंबर *';

  @override
  String get vendorAadharNumberHint => '12 अंकी आधार नंबर टाका';

  @override
  String get vendorAadharDocument => 'आधार नंबर कागदपत्र *';

  @override
  String get vendorPanDetails => 'पॅन तपशील';

  @override
  String get vendorPanCardNumber => 'पॅन कार्ड नंबर *';

  @override
  String get vendorPanCardNumberHint =>
      'पॅन कार्ड नंबर टाका (उदा., ABCDE1234F)';

  @override
  String get vendorPanDocument => 'पॅन कार्ड नंबर कागदपत्र *';

  @override
  String get vendorBankDetails => 'बँक तपशील';

  @override
  String get vendorAccountNumber => 'खाते क्रमांक *';

  @override
  String get vendorAccountNumberHint => 'बँक खाते क्रमांक टाका';

  @override
  String get vendorIfscCode => 'IFSC कोड *';

  @override
  String get vendorIfscCodeHint => 'IFSC कोड टाका';

  @override
  String get vendorAccountHolderName => 'खातेधारकाचे नाव *';

  @override
  String get vendorAccountHolderNameHint => 'खातेधारकाचे नाव टाका';

  @override
  String get vendorBankName => 'बँकेचे नाव *';

  @override
  String get vendorBankNameHint => 'बँकेचे नाव टाका (पर्यायी)';

  @override
  String get vendorBranchName => 'शाखेचे नाव';

  @override
  String get vendorBranchNameHint => 'शाखेचे नाव टाका (पर्यायी)';

  @override
  String get vendorUploadBankProof => 'बँक पुरावा अपलोड करा';

  @override
  String get vendorUploadBankProofSubtitle =>
      'बँक पासबुक किंवा रद्द केलेला चेक अपलोड करा';

  @override
  String get vendorBankDocument => 'बँक कागदपत्र *';

  @override
  String get vendorGstDetails => 'GST तपशील';

  @override
  String get vendorGstNumberLabel => 'GST नंबर *';

  @override
  String get vendorGstNumberHint => '15 अंकी GST नंबर टाका';

  @override
  String get vendorGstDocument => 'GST नंबर कागदपत्र *';

  @override
  String get vendorSaveAndVerify => 'सेव्ह करा आणि पडताळा';

  @override
  String get vendorUploadDocument => 'कागदपत्र अपलोड करा';

  @override
  String get vendorUploadDocumentHint => 'PDF, JPG, PNG (कमाल 5MB)';

  @override
  String get vendorAddImage => 'जोडा';

  @override
  String get vendorJoinSuccess => 'विक्रेता अर्ज यशस्वीरित्या सबमिट झाला!';

  @override
  String get vendorShopNameRequired => 'दुकानाचे नाव आवश्यक आहे';

  @override
  String get vendorShopLocationRequired => 'दुकानाचे लोकेशन आवश्यक आहे';

  @override
  String get vendorShopImagesRequired => 'दुकानाचा किमान एक फोटो आवश्यक आहे';

  @override
  String get vendorOwnerLocationRequired => 'मालकाचे लोकेशन आवश्यक आहे';

  @override
  String get vendorOwnerImagesRequired => 'मालकाचा किमान एक फोटो आवश्यक आहे';

  @override
  String get vendorOwnerImageRequired => 'मालकाचा फोटो आवश्यक आहे';

  @override
  String get vendorVendorDetails => 'विक्रेता तपशील';

  @override
  String get vendorVendorDetailsSubtitle => 'तुमचा विक्रेता नोंदणी तपशील टाका';

  @override
  String get vendorVendorName => 'विक्रेत्याचे नाव';

  @override
  String get vendorVendorNameHint => 'विक्रेता/स्टोअरचे नाव टाका';

  @override
  String get vendorVendorNameRequired => 'विक्रेत्याचे नाव आवश्यक आहे';

  @override
  String get vendorAddress => 'पत्ता';

  @override
  String get vendorAddressHint => 'विक्रेत्याचा पत्ता टाका';

  @override
  String get vendorAddressRequired => 'पत्ता आवश्यक आहे';

  @override
  String get vendorPincode => 'पिनकोड';

  @override
  String get vendorPincodeHint => 'पिनकोड टाका';

  @override
  String get vendorPincodeRequired => 'पिनकोड आवश्यक आहे';

  @override
  String get vendorStateId => 'राज्य';

  @override
  String get vendorStateIdHint => 'राज्य आयडी टाका';

  @override
  String get vendorStateIdRequired => 'राज्य आवश्यक आहे';

  @override
  String get vendorCityId => 'शहर';

  @override
  String get vendorCityIdHint => 'शहर आयडी टाका';

  @override
  String get vendorCityIdRequired => 'शहर आवश्यक आहे';

  @override
  String get vendorOwnerImage => 'मालकाचा फोटो *';

  @override
  String get vendorOwnerImageSubtitle => 'मालकाचा फोटो अपलोड करा';

  @override
  String get vendorShopAddressRequired => 'दुकानाचा पत्ता आवश्यक आहे';

  @override
  String get vendorShopPincodeRequired => 'दुकानाचा पिनकोड आवश्यक आहे';

  @override
  String get vendorOwnerNameRequired => 'मालकाचे नाव आवश्यक आहे';

  @override
  String get vendorOwnerAddressRequired => 'मालकाचा पत्ता आवश्यक आहे';

  @override
  String get vendorOwnerPincodeRequired => 'मालकाचा पिनकोड आवश्यक आहे';

  @override
  String get vendorMobileNumberRequired => 'मोबाइल नंबर आवश्यक आहे';

  @override
  String get vendorEmailRequired => 'ईमेल आवश्यक आहे';

  @override
  String get vendorAadhaarNumberRequired => 'आधार नंबर आवश्यक आहे';

  @override
  String get vendorAadhaarFileRequired => 'आधार दस्तऐवज आवश्यक आहे';

  @override
  String get vendorPanFileRequired => 'पॅन दस्तऐवज आवश्यक आहे';

  @override
  String get vendorBankFileRequired => 'बँक दस्तऐवज आवश्यक आहे';

  @override
  String get vendorGstFileRequired => 'GST दस्तऐवज आवश्यक आहे';

  @override
  String get vendorGstOrNonGstRequired =>
      'GST दस्तऐवज किंवा नॉन-GST प्रमाणपत्र अपलोड करा';

  @override
  String get vendorFssaiFileRequired => 'FSSAI प्रमाणपत्र आवश्यक आहे';

  @override
  String get chooseHowToReachUs => 'आमच्याशी कसा संपर्क साधायचा ते निवडा';

  @override
  String get requestCallback => 'कॉलबॅकची विनंती';

  @override
  String get requestCallbackDescription => 'आमच्या सपोर्ट टीमकडून कॉल मिळवा';

  @override
  String get emailSupport => 'ईमेल सपोर्ट';

  @override
  String get emailSupportDescription =>
      'आम्हाला customersupport@takshallinone.in वर ईमेल पाठवा';

  @override
  String get emailAppError =>
      'ईमेल ॲप उघडता आले नाही. कृपया आम्हाला customersupport@takshallinone.in वर ईमेल करा';

  @override
  String get myWishlist => 'माझी विशलिस्ट';

  @override
  String get addedToWishlist => 'विशलिस्टमध्ये जोडले';

  @override
  String get removedFromWishlist => 'विशलिस्टमधून काढले';

  @override
  String get wishlistEmpty => 'तुमची विशलिस्ट रिकामी आहे';

  @override
  String get wishlistEmptySubtitle =>
      'प्रॉडक्ट पाहा आणि तुमच्या आवडीच्या वस्तू इथे जोडा';

  @override
  String get removeFromWishlistConfirm => 'विशलिस्टमधून काढायचे?';

  @override
  String get failedToLoadWishlist => 'विशलिस्ट लोड करता आली नाही';

  @override
  String get couldNotAddToCart =>
      'कार्टमध्ये आयटम जोडता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get couldNotLoadProduct =>
      'प्रॉडक्टचे तपशील लोड करता आले नाहीत. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get noVariantsAvailable => 'हे प्रॉडक्ट सध्या उपलब्ध नाही.';

  @override
  String get cartUnexpectedError => 'काहीतरी चुकले. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get checkDeliveryAvailability => 'डिलिव्हरी उपलब्धता तपासा';

  @override
  String get invalidPincode => 'कृपया वैध 6-अंकी पिनकोड टाका';

  @override
  String get check => 'तपासा';

  @override
  String fulfilledBy(String shopName) {
    return '$shopName द्वारे पुरवले जाते';
  }

  @override
  String get couldNotCheckDelivery =>
      'डिलिव्हरी उपलब्धता तपासता आली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get homeServices => 'होम सर्व्हिसेस';

  @override
  String get homeServicesSubtitle => 'तुमच्या दारात प्रोफेशनल सर्व्हिस बुक करा';

  @override
  String get couldNotLoadServices => 'सर्व्हिसेस लोड करता आल्या नाहीत';

  @override
  String get courierBooking => 'कुरिअर बुकिंग';

  @override
  String get customerAndPickupDetails => 'ग्राहक आणि पिकअप तपशील';

  @override
  String get electrician => 'इलेक्ट्रिशियन';

  @override
  String get plumber => 'प्लंबर';

  @override
  String get salonParlor => 'सलून / पार्लर';

  @override
  String get pickupDetails => 'पिकअप तपशील';

  @override
  String get pickupAddress => 'पिकअप पत्ता';

  @override
  String get enterPickupAddress => 'पिकअपचा पूर्ण पत्ता टाका';

  @override
  String get pickupPincode => 'पिकअप पिनकोड';

  @override
  String get deliveryDetails => 'डिलिव्हरी तपशील';

  @override
  String get enterDeliveryAddress => 'डिलिव्हरीचा पूर्ण पत्ता टाका';

  @override
  String get deliveryPincode => 'डिलिव्हरी पिनकोड';

  @override
  String get parcelDetails => 'पार्सल तपशील';

  @override
  String get packagingDetails => 'पॅकेजिंग तपशील';

  @override
  String get enterProductDetails => 'प्रॉडक्टचे नाव आणि तपशील टाका';

  @override
  String get enterPackagingDetails => 'लिफाफा, बॉक्स इ.';

  @override
  String get weightKg => 'वजन (kg)';

  @override
  String get dimensionUnit => 'मापाचे एकक';

  @override
  String get additionalInfo => 'अतिरिक्त माहिती';

  @override
  String get customerNotes => 'ग्राहकाची नोंद (पर्यायी)';

  @override
  String get addProductImage => 'प्रॉडक्टचा फोटो जोडा (पर्यायी)';

  @override
  String get checkPrice => 'किंमत तपासा';

  @override
  String get bookService => 'सर्व्हिस बुक करा';

  @override
  String get priceCheckComplete => 'किंमत तपासणी पूर्ण';

  @override
  String get bookingSubmitted => 'बुकिंग सबमिट झाले';

  @override
  String get tokenAmount => 'टोकन रक्कम';

  @override
  String get serviceHistory => 'सर्व्हिस हिस्ट्री';

  @override
  String get history => 'हिस्ट्री';

  @override
  String get noPreviousOrders => 'कोणतेही मागील ऑर्डर नाहीत';

  @override
  String get serviceHistoryEmpty => 'तुमची सर्व्हिस बुकिंग हिस्ट्री इथे दिसेल';

  @override
  String get couldNotLoadHistory => 'हिस्ट्री लोड करता आली नाही';

  @override
  String get inquiryId => 'चौकशी आयडी';

  @override
  String get yourAddress => 'तुमचा पत्ता';

  @override
  String get fullAddress => 'पूर्ण पत्ता';

  @override
  String get enterCompleteAddress => 'तुमचा पूर्ण पत्ता टाका';

  @override
  String get serviceDescription => 'सर्व्हिसचे वर्णन';

  @override
  String get describeServiceNeeded =>
      'तुम्हाला कोणती सर्व्हिस हवी आहे ते सांगा';

  @override
  String get sixDigitPincode => '6-अंकी पिनकोड';

  @override
  String get enterValidPincode => 'वैध 6-अंकी पिनकोड टाका';

  @override
  String guestWallTitle(String contentLabel) {
    return '$contentLabel पाहण्यासाठी लॉगिन करा';
  }

  @override
  String guestWallSubtitle(String contentLabel) {
    return '$contentLabel पाहण्यासाठी साइन इन करा आणि ऑर्डर ट्रॅकिंग, सेव्ह केलेले पत्ते आणि बरेच काही यांसह तुमच्यासाठी खास शॉपिंग अनुभवाचा आनंद घ्या.';
  }

  @override
  String get guestWallLoginButton => 'पुढे जाण्यासाठी लॉगिन करा';

  @override
  String get guestWallContinueBrowsing => 'गेस्ट म्हणून ब्राउझ करा';

  @override
  String get loginCancelButton => 'रद्द करा';

  @override
  String get orderReview => 'ऑर्डर तपासा';

  @override
  String get reviewYourOrder => 'कन्फर्म करण्यापूर्वी तुमची ऑर्डर तपासा';

  @override
  String get reviewOrderDescription =>
      'कृपया खालील तपशील तपासा आणि ऑर्डर देण्यासाठी \"ऑर्डर कन्फर्म करा\" वर टॅप करा.';

  @override
  String get confirmOrder => 'ऑर्डर कन्फर्म करा';

  @override
  String get confirmingOrder => 'तुमची ऑर्डर दिली जात आहे...';

  @override
  String get deliveryTo => 'डिलिव्हरी पत्ता';

  @override
  String get payment => 'पेमेंट';

  @override
  String get orderSummaryTitle => 'ऑर्डर सारांश';

  @override
  String get itemTotal => 'आयटम एकूण';

  @override
  String get platformFees => 'प्लॅटफॉर्म फी';

  @override
  String get otherChargesLabel => 'इतर शुल्क';

  @override
  String get orderPlacedTitle => 'ऑर्डर दिली गेली';

  @override
  String get orderPlacedSubtitle =>
      'तुमची ऑर्डर यशस्वीरित्या दिली गेली आहे. डिलिव्हरीच्या वेळी पेमेंट करा.';

  @override
  String get orderPlacedOnlineSubtitle =>
      'तुमची ऑर्डर यशस्वीरित्या दिली गेली आहे. पेमेंटकडे नेत आहोत...';

  @override
  String get thankYouForOrder => 'तुमच्या ऑर्डरबद्दल धन्यवाद!';

  @override
  String get viewMyOrders => 'माझ्या ऑर्डर पाहा';

  @override
  String get back => 'मागे';

  @override
  String get readMore => 'अधिक वाचा';

  @override
  String get readLess => 'कमी वाचा';

  @override
  String get skip => 'वगळा';

  @override
  String get next => 'पुढे';

  @override
  String get getStarted => 'सुरू करा';

  @override
  String get onboardingTitle1 => '30 मिनिटांत मिळवा';

  @override
  String get onboardingSubtitle1 =>
      'रोजच्या गरजा, किराणा आणि बरेच काही सुपर फास्ट तुमच्या दारात.';

  @override
  String get onboardingTitle2 => 'आवडणारे सर्व काही खरेदी करा';

  @override
  String get onboardingSubtitle2 =>
      'ई-कॉमर्स, किराणा, इलेक्ट्रॉनिक्स आणि बरेच काही, सर्व एकाच ॲपमध्ये.';

  @override
  String get onboardingTitle3 => 'विश्वासार्ह होम सर्व्हिसेस';

  @override
  String get onboardingSubtitle3 =>
      'इलेक्ट्रिशियन, प्लंबर, सलून, क्लीनिंग आणि बरेच काही तुमच्या दारात.';

  @override
  String get onboardingTitle4 => 'सुरक्षित आणि सोपे पेमेंट';

  @override
  String get onboardingSubtitle4 =>
      'UPI, कार्ड, वॉलेट किंवा कॅश ऑन डिलिव्हरी — हवे तसे पेमेंट करा.';

  @override
  String get exitAppSavedNote =>
      'तुमची शॉपिंग कार्ट आणि प्रगती सेव्ह केली जाईल.';

  @override
  String get cartEmptyDescription =>
      'असे दिसते की तुम्ही अजून काहीही जोडलेले नाही.\nआमच्या प्रॉडक्टची विस्तृत श्रेणी पाहायला सुरुवात करा.';

  @override
  String get splashPreparing => 'तयारी सुरू आहे...';

  @override
  String get trustFastDelivery => 'जलद डिलिव्हरी';

  @override
  String get trustSecureShopping => 'सुरक्षित शॉपिंग';

  @override
  String get trustQualityProducts => 'दर्जेदार प्रॉडक्ट';

  @override
  String get trustByIndia => 'सोपी शॉपिंग';

  @override
  String get trustWideSelection => 'भरपूर पर्याय';

  @override
  String get trustBestPrices => 'योग्य किमती';

  @override
  String get trustSecurePayment => 'सुरक्षित पेमेंट';

  @override
  String get quickNoCategories =>
      'या पत्त्यासाठी अजून कोणतीही क्विक डिलिव्हरी कॅटेगरी उपलब्ध नाही.';

  @override
  String get quickLocationNeededTitle => 'डिलिव्हरी पत्ता निवडा';

  @override
  String get quickLocationNeededBody =>
      'क्विक डिलिव्हरीसाठी मॅप लोकेशन असलेला डिलिव्हरी पत्ता हवा. तुमच्या जवळ काय उपलब्ध आहे ते पाहण्यासाठी पत्ता निवडा किंवा जोडा.';

  @override
  String get quickNotServiceableTitle => 'क्विक डिलिव्हरी इथे उपलब्ध नाही';

  @override
  String get quickNotServiceableDefault =>
      'या पत्त्यावर सध्या क्विक डिलिव्हरी उपलब्ध नाही. तुम्ही पत्ता बदलू शकता किंवा स्टँडर्ड डिलिव्हरी निवडू शकता.';

  @override
  String get changeAddress => 'पत्ता बदला';

  @override
  String get quickCheckoutUnavailable =>
      'या पत्त्यासाठी सध्या क्विक डिलिव्हरी कन्फर्म होऊ शकत नाही. कृपया पत्ता बदला किंवा स्टँडर्ड डिलिव्हरी निवडा.';

  @override
  String get quickDeliveryNearbyStore => 'जवळच्या स्टोअरमधून क्विक डिलिव्हरी';

  @override
  String get loginRequiredTitle => 'लॉगिन आवश्यक आहे';

  @override
  String get loginToAddToCart => 'कार्टमध्ये आयटम जोडण्यासाठी कृपया लॉगिन करा.';

  @override
  String get quickAvailabilityTitle => 'उपलब्धता';

  @override
  String get quickAvailabilityChecking =>
      'तुमच्या पत्त्यावर उपलब्धता तपासत आहोत…';

  @override
  String get quickAvailabilityAvailable =>
      'तुमच्या पत्त्यावर क्विक डिलिव्हरीसाठी उपलब्ध';

  @override
  String get quickAvailabilityNotInArea =>
      'हे प्रॉडक्ट सध्या तुमच्या भागात उपलब्ध नाही.';

  @override
  String get quickAvailabilityOutOfStock =>
      'हे प्रॉडक्ट सध्या स्टॉकमध्ये नाही.';

  @override
  String get quickAvailabilityLocationRequired =>
      'उपलब्धता तपासण्यासाठी मॅप लोकेशन असलेला पत्ता निवडा.';

  @override
  String get quickAvailabilityUnavailable =>
      'हे प्रॉडक्ट सध्या क्विक डिलिव्हरीसाठी उपलब्ध नाही.';

  @override
  String get quickAvailabilityFailed =>
      'आम्ही उपलब्धता तपासू शकलो नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get quickBadgeNotInArea => 'तुमच्या भागात नाही';

  @override
  String get quickCatalogueFallbackNotice =>
      'या पत्त्यावर क्विक डिलिव्हरी उपलब्ध नाही. तुम्ही तरीही हे प्रॉडक्ट पाहू शकता.';

  @override
  String multiOrderTitle(int count) {
    return 'तुमचे आयटम $count ऑर्डरमध्ये विभागले आहेत';
  }

  @override
  String get multiOrderSubtitle =>
      'प्रत्येक दुकान स्वतःची ऑर्डर स्वतः तयार करून पोहोचवते.';

  @override
  String checkoutSplitNotice(int count) {
    return 'तुमचे आयटम $count दुकानांचे आहेत, म्हणून $count वेगवेगळ्या ऑर्डर दिल्या जातील.';
  }

  @override
  String orderOfTotal(int index, int total) {
    return 'ऑर्डर $index / $total';
  }

  @override
  String get notificationPermissionTitle => 'नोटिफिकेशन सुरू करा';

  @override
  String get notificationPermissionMessage =>
      'Taksh कडून ऑर्डर अपडेट, पेमेंट कन्फर्मेशन आणि ऑफर मिळवण्यासाठी नोटिफिकेशनला परवानगी द्या. तुम्ही ते तुमच्या डिव्हाइसच्या सेटिंग्जमध्ये सुरू करू शकता.';

  @override
  String get homeDeliverTo => 'डिलिव्हरी येथे';

  @override
  String get homeSelectLocation => 'लोकेशन निवडा';

  @override
  String get homeSearchHintCommon => 'प्रॉडक्ट, सर्व्हिस आणि बरेच काही शोधा...';

  @override
  String get homeServicesTitle => 'सर्व्हिसेस';

  @override
  String get homeServicesBody => 'घरी विश्वासार्ह प्रोफेशनल बुक करा';

  @override
  String get homeShopTitle => 'शॉप्स';

  @override
  String get homeShopBody => 'किराणा, रोजच्या गरजा आणि बरेच काही उत्तम दरात';

  @override
  String get homeViewAll => 'सर्व पाहा';

  @override
  String get homeShopByCategory => 'कॅटेगरीनुसार खरेदी करा';

  @override
  String get homePopularServices => 'लोकप्रिय सर्व्हिसेस';

  @override
  String get homeRecommendedShops => 'शिफारस केलेली दुकाने';

  @override
  String homeShopDistance(String km) {
    return '$km km दूर';
  }

  @override
  String get homeQuickAvailable =>
      'तुमच्या लोकेशनवर क्विक डिलिव्हरी उपलब्ध आहे';

  @override
  String get homeQuickUnavailable =>
      'इथे अजून क्विक डिलिव्हरी उपलब्ध नाही. स्टँडर्ड डिलिव्हरीचे प्रॉडक्ट दाखवत आहोत.';

  @override
  String get homeSetLocationTitle => 'तुमचे डिलिव्हरी लोकेशन सेट करा';

  @override
  String get homeSetLocationBody =>
      'तुमच्या जवळ उपलब्ध प्रॉडक्ट पाहण्यासाठी पत्ता निवडा.';

  @override
  String get homeSetLocationAction => 'लोकेशन सेट करा';

  @override
  String get homeEmptyTitle => 'इथे अजून दाखवण्यासारखे काही नाही';

  @override
  String get homeEmptyBody =>
      'तुमच्या लोकेशनचे प्रॉडक्ट लवकरच इथे दिसतील. दुसरा पत्ता वापरून पाहा.';

  @override
  String get homeErrorTitle => 'होम लोड होऊ शकले नाही';

  @override
  String get homeOfflineBody =>
      'तुम्ही ऑफलाइन आहात. तुमचे कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String homeDiscountOff(int percent) {
    return '$percent% सूट';
  }

  @override
  String get homeSearchPrompt => 'प्रॉडक्ट आणि ब्रँड शोधा';

  @override
  String get homeAllInCategory => 'सर्व';

  @override
  String get homeAllProducts => 'सर्व प्रॉडक्ट';

  @override
  String get productShare => 'शेअर करा';

  @override
  String productShareText(String name, String url) {
    return 'Taksh All In One वर $name पाहा:\n$url';
  }

  @override
  String get imageSearch => 'फोटोने सर्च करा';

  @override
  String get imageSearchTakePhoto => 'फोटो काढा';

  @override
  String get imageSearchFromGallery => 'गॅलरीतून निवडा';

  @override
  String get imageSearchLooking => 'तुमच्या फोटोमध्ये प्रॉडक्ट शोधत आहोत…';

  @override
  String imageSearchResultsFor(String keyword) {
    return '\"$keyword\" साठी निकाल';
  }

  @override
  String get imageSearchNoProduct =>
      'या फोटोमध्ये आम्हाला कोणतेही प्रॉडक्ट सापडले नाही. प्रॉडक्टचा स्पष्ट फोटो घेऊन पाहा.';

  @override
  String get imageSearchPickFailed => 'कॅमेरा किंवा गॅलरी उघडता आली नाही.';

  @override
  String get homeProductNotHere => 'हे प्रॉडक्ट तुमच्या लोकेशनवर उपलब्ध नाही.';

  @override
  String get homeServicesPageTitle => 'सर्व्हिसेस';

  @override
  String get homePromoTitleLine1 => 'रोजच्या गरजा';

  @override
  String get homePromoTitleLine2 => 'सर्वोत्तम दरात!';

  @override
  String get homePromoOffers => 'भन्नाट ऑफर';

  @override
  String get homePromoDelivery => 'विश्वासार्ह डिलिव्हरी';

  @override
  String get homePromoQuality => 'दर्जेदार प्रॉडक्ट';

  @override
  String get joinVendorTitle => 'व्हेंडर म्हणून सामील व्हा';

  @override
  String get vendorLeadInfo => 'तुमच्या व्यवसायाचे तपशील शेअर करा. Taksh टीम तुम्हाला कॉल करेल आणि व्हेंडर पॅनलवर नोंदणी करण्यात मदत करेल.';

  @override
  String get deliveryLeadInfo => 'तुमचे तपशील शेअर करा. Taksh टीम तुम्हाला कॉल करेल आणि डिलिव्हरी पार्टनर म्हणून नोंदणी करण्यात मदत करेल.';

  @override
  String get businessNameLabel => 'दुकान / व्यवसायाचे नाव';

  @override
  String get businessNameRequired => 'दुकान / व्यवसायाचे नाव आवश्यक आहे';

  @override
  String get businessCategoryLabel => 'तुम्ही काय विकता?';

  @override
  String get businessCategoryHint => 'उदा. किराणा, फॅशन, इलेक्ट्रॉनिक्स';

  @override
  String get cityRequired => 'शहर आवश्यक आहे';

  @override
  String get vehicleTypeLabel => 'वाहन';

  @override
  String get vehicleMotorcycle => 'मोटरसायकल';

  @override
  String get vehicleScooter => 'स्कूटर';

  @override
  String get vehicleBicycle => 'सायकल';

  @override
  String get vehicleNone => 'वाहन नाही';

  @override
  String get joinRequestThankYou => 'धन्यवाद! तुमची विनंती मिळाली आहे. Taksh टीम लवकरच तुमच्याशी संपर्क साधेल.';

  @override
  String get rateReviewTaksh => 'Taksh ला रेटिंग आणि रिव्ह्यू द्या';

  @override
  String get appReviewHeading => 'तुम्हाला Taksh कसे वाटले?';

  @override
  String get appReviewSubheading => 'तुमचे रेटिंग Taksh सर्वांसाठी अधिक चांगले बनवण्यास मदत करते.';

  @override
  String get appReviewHint => 'तुम्हाला काय आवडले किंवा आम्ही काय सुधारू शकतो ते सांगा (पर्यायी)';

  @override
  String get appReviewOnceNote => 'तुम्ही Taksh ला फक्त एकदाच रेटिंग देऊ शकता.';

  @override
  String get appReviewSubmit => 'रिव्ह्यू सबमिट करा';

  @override
  String get appReviewSelectRating => 'कृपया स्टार रेटिंग निवडा';

  @override
  String get appReviewTapToRate => 'रेटिंग देण्यासाठी स्टारवर टॅप करा';

  @override
  String get appReviewRating1 => 'खराब';

  @override
  String get appReviewRating2 => 'ठीक';

  @override
  String get appReviewRating3 => 'चांगले';

  @override
  String get appReviewRating4 => 'खूप चांगले';

  @override
  String get appReviewRating5 => 'उत्कृष्ट';

  @override
  String get appReviewThanksTitle => 'तुमच्या रिव्ह्यूबद्दल धन्यवाद!';

  @override
  String get appReviewThanksBody => 'तुम्ही Taksh ला आधीच रेटिंग दिले आहे. तुम्ही आम्हाला हे सांगितले होते.';

  @override
  String get myWalletBannerTitle => 'माझे वॉलेट';

  @override
  String get myWalletBannerSubtitle => 'गिफ्ट कार्ड, कॅशबॅक आणि वॉलेट बॅलन्स';

  @override
  String get myWalletBannerCta => 'वॉलेट उघडा';

  @override
  String shopShareText(String name, String url) {
    return 'Taksh All In One वर $name दुकान पहा:\n$url';
  }

  @override
  String get deliveryBadgeQuick => '30 मिनिटे';

  @override
  String get deliveryBadgeStandard => '1-2 दिवस';

  @override
  String get serviceUnavailable => 'सध्या उपलब्ध नाही';

  @override
  String get myCouponsTitle => 'माझे कूपन';

  @override
  String get myCouponsSubtitle => 'तुमचे सर्व डिस्काउंट कोड एकाच ठिकाणी';

  @override
  String myCouponsActiveCount(String count) {
    return '$count वापरण्यास तयार';
  }

  @override
  String get couponSectionActive => 'वापरण्यास तयार';

  @override
  String get couponSectionUpcoming => 'लवकरच';

  @override
  String get couponSectionPast => 'वापरलेले आणि कालबाह्य';

  @override
  String get couponCopy => 'कॉपी';

  @override
  String get couponCopied => 'कोड कॉपी झाला';

  @override
  String get couponCopiedHint => 'सवलतीसाठी कार्टमध्ये लावा.';

  @override
  String get couponOff => 'सूट';

  @override
  String couponMinOrder(String amount) {
    return '₹$amount पेक्षा जास्त ऑर्डरवर';
  }

  @override
  String get couponNoMinOrder => 'कोणत्याही ऑर्डरवर';

  @override
  String couponUpTo(String amount) {
    return '₹$amount पर्यंत सूट';
  }

  @override
  String couponDefaultTitle(String discount) {
    return 'तुमच्या ऑर्डरवर $discount';
  }

  @override
  String couponValidTill(String date) {
    return '$date पर्यंत वैध';
  }

  @override
  String get couponExpiresToday => 'आज कालबाह्य होईल';

  @override
  String couponExpiresInDays(String days) {
    return '$days दिवसांत कालबाह्य';
  }

  @override
  String get couponNoExpiry => 'कालबाह्यता नाही';

  @override
  String couponStartsOn(String date) {
    return '$date पासून सुरू';
  }

  @override
  String couponExpiredOn(String date) {
    return '$date रोजी कालबाह्य';
  }

  @override
  String get couponUsedStamp => 'वापरले';

  @override
  String get couponExpiredStamp => 'कालबाह्य';

  @override
  String get couponForYou => 'फक्त तुमच्यासाठी';

  @override
  String get couponsEmptyTitle => 'अजून कूपन नाहीत';

  @override
  String get couponsEmptyBody => 'Taksh कडून मिळालेले कूपन येथे दिसतील.';

  @override
  String get couponsLoadError => 'तुमचे कूपन लोड झाले नाहीत.';

  @override
  String get couponsEntrySubtitle => 'प्रत्येक ऑर्डरवर अधिक बचत';

  @override
  String get referEarnTitle => 'रेफर करा आणि कमवा';

  @override
  String get referEntrySubtitle => 'मित्रांना बोलवा, बक्षीस मिळवा';

  @override
  String referHeroTitle(String reward) {
    return 'मित्राला बोलवा, $reward मिळवा';
  }

  @override
  String get referHeroGeneric => 'मित्रांना बोलवा आणि बक्षीस कमवा';

  @override
  String referFriendGets(String reward) {
    return 'तुमच्या मित्रालाही $reward मिळेल';
  }

  @override
  String get referYourCode => 'तुमचा रेफरल कोड';

  @override
  String get referShare => 'मित्रांसोबत शेअर करा';

  @override
  String get referCodeCopied => 'रेफरल कोड कॉपी झाला';

  @override
  String get referHowTitle => 'हे कसे काम करते';

  @override
  String get referStep1 => 'तुमचा कोड मित्रांसोबत शेअर करा';

  @override
  String get referStep2 => 'तुमचा मित्र पहिल्यांदा तुमच्या कोडने Taksh मध्ये लॉगिन करतो';

  @override
  String referStep3(String reward) {
    return 'तुम्हाला $reward मिळतो';
  }

  @override
  String get referStep3Generic => 'तुम्हाला बक्षीस मिळते';

  @override
  String get referStatInvited => 'आमंत्रित';

  @override
  String get referStatRewarded => 'बक्षीस मिळाले';

  @override
  String get referStatReview => 'तपासणीत';

  @override
  String get referMyReferrals => 'तुमचे रेफरल';

  @override
  String get referNoReferrals => 'अजून रेफरल नाहीत. कमावण्यासाठी तुमचा कोड शेअर करा!';

  @override
  String get referStatusRewarded => 'बक्षीस मिळाले';

  @override
  String get referStatusReview => 'तपासणीत';

  @override
  String get referStatusRejected => 'स्वीकारले नाही';

  @override
  String get referHaveCode => 'रेफरल कोड आहे?';

  @override
  String get referEnterCode => 'रेफरल कोड टाका';

  @override
  String get referApply => 'लागू करा';

  @override
  String get referApplyHint => 'मित्राकडून कोड मिळाला? पहिल्या ऑर्डरआधी टाका.';

  @override
  String get referNotActive => 'रेफर करा आणि कमवा सध्या सुरू नाही.';

  @override
  String get referLoadError => 'रेफर करा आणि कमवा लोड झाले नाही.';

  @override
  String get referFairUse => 'बक्षीस फक्त खऱ्या नवीन ग्राहकांसाठी आहे. बनावट किंवा पुन्हा केलेल्या खात्यांना बक्षीस मिळत नाही.';

  @override
  String get referLoginCodeHint => 'रेफरल कोड (पर्यायी)';

  @override
  String get referViewCoupons => 'माझे कूपन पहा';

  @override
  String get offerCodeCopied => 'कोड कॉपी झाला';

  @override
  String get offerTapToCopy => 'कॉपी करण्यासाठी टॅप करा';

  @override
  String get offerClose => 'बंद करा';

  @override
  String get profileTileWalletSub => 'बॅलन्स आणि गिफ्ट कार्ड';

  @override
  String get profileTileCouponsSub => 'तुमचे कूपन कोड';

  @override
  String profileTileCouponsReady(String count) {
    return '$count वापरण्यास तयार';
  }

  @override
  String get profileTileReferSub => 'आमंत्रित करा आणि कमवा';

  @override
  String get profileNudgeTitle => 'तुमची प्रोफाइल पूर्ण करा';

  @override
  String get profileNudgeBody => 'तुमचा ईमेल, वाढदिवस आणि इतर माहिती जोडा';
}
