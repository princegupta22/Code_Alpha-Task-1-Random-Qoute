import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/quote_model.dart';
import '../../core/constants/app_constants.dart';

class QuotesService {
  Future<List<Quote>> loadQuotes() async {
    final jsonString = await rootBundle.loadString(AppConstants.quotesAssetPath);
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    final list = data['quotes'] as List<dynamic>;
    return list.map((e) => Quote.fromMap(e as Map<String, dynamic>)).toList();
  }
}
