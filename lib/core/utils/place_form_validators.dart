import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/i18n/tr.dart';

class PlaceFormValidators {
  PlaceFormValidators._();

  static String? latitude(String? value) {
    if (value == null || value.isEmpty) {
      return 'validateValue'.tr;
    }
    final numericValue = double.tryParse(value);
    if (numericValue == null || !numericValue.isFinite) {
      return 'validateNumber'.tr;
    }
    if (numericValue < AppConstants.minLatitude ||
        numericValue > AppConstants.maxLatitude) {
      return 'validate90'.tr;
    }
    return null;
  }

  static String? longitude(String? value) {
    if (value == null || value.isEmpty) {
      return 'validateValue'.tr;
    }
    final numericValue = double.tryParse(value);
    if (numericValue == null || !numericValue.isFinite) {
      return 'validateNumber'.tr;
    }
    if (numericValue < AppConstants.minLongitude ||
        numericValue > AppConstants.maxLongitude) {
      return 'validate180'.tr;
    }
    return null;
  }

  static String? city(String? value) {
    if (value == null || value.isEmpty) {
      return 'validateName'.tr;
    }
    return null;
  }

  static String? district(String? value) {
    if (value == null || value.isEmpty) {
      return 'validateName'.tr;
    }
    return null;
  }
}
