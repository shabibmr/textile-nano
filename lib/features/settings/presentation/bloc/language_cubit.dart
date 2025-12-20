import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';


part 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  final SharedPreferences _prefs;

  LanguageCubit(this._prefs) : super(const LanguageState(Locale('en'))) {
    _loadSavedLanguage();
  }

  void _loadSavedLanguage() {
    final saveLanguage = _prefs.getString('language_code');
    if (saveLanguage != null) {
      emit(LanguageState(Locale(saveLanguage)));
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    await _prefs.setString('language_code', languageCode);
    emit(LanguageState(Locale(languageCode)));
  }
}
