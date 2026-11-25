import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const SettingsState(this.lang, this.baseUrl);

  final String lang, baseUrl;

  String get normalizedBaseUrl => baseUrl.trim().replaceAll(RegExp(r'/+$'), '');

  @override
  List<Object?> get props => [lang, baseUrl];
}
