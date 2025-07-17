import 'package:intl/intl.dart';

class Validators {
  static String? birthDateValidatorSignup(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date of Birth is required';
    }

    List<String> dateParts;

    if (value.contains('-'))
      dateParts = value.split('-').map((part) => part.trim()).toList();
    else
      dateParts = value.split('|').map((part) => part.trim()).toList();

    if (dateParts.length != 3) {
      return 'Invalid Date of Birth format';
    }

    int? day = int.tryParse(dateParts[0]);
    int? month = int.tryParse(dateParts[1]);
    int? year = int.tryParse(dateParts[2]);

    if (day == null || month == null || year == null) {
      return 'Invalid Date of Birth format';
    }

    if (month > 12 || month < 1) {
      return 'Month is invalid';
    } else if (day > 31 || day < 1) {
      return 'Day is invalid';
    } else if (year > DateTime.now().year || year < 1920) {
      return 'Year is invalid';
    }

    DateTime birthDate = DateTime(year, month, day);
    DateTime today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }

    if (age < 18) {
      return 'You must be at least 18 years old';
    }

    return null;
  }

  static String? birthDateValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date of Birth is required';
    }

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy');
    final String formatted = formatter.format(now);
    String str1 = value;
    List<String> str2 = str1.split('|');
    if (str2.length != 3) {
      return 'Invalid Date of Birth format';
    }
    String month = str2[1].trim();
    String day = str2[0].trim();
    String year = str2[2].trim();
    if (int.tryParse(month) == null ||
        int.tryParse(day) == null ||
        int.tryParse(year) == null) {
      return 'Invalid Date of Birth format';
    }

    if (int.parse(month) > 12) {
      return 'Month is invalid';
    } else if (int.parse(day) > 31) {
      return 'Day is invalid';
    } else if ((int.parse(year) > int.parse(formatted))) {
      return 'Year is invalid';
    } else if ((int.parse(year) < 1920)) {
      return 'Year is invalid';
    }
    return null;
  }

  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    // String cleanedNumber = value.replaceAll(RegExp(r'\D'), '');
    // if (cleanedNumber.length != 10) {
    //   return 'Invalid phone number';
    // }
    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Invalid email format';
    }

    return null;
  }

  static String? pincodeValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pincode is required';
    }

    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(value)) {
      return 'Invalid pincode';
    }

    return null;
  }
}
