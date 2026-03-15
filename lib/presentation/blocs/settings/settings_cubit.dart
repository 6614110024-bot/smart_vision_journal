// lib/presentation/blocs/settings/settings_cubit.dart
import 'package:bloc/bloc.dart';
import '../../../data/datasources/local/settings_datasource.dart';

class SettingsCubit extends Cubit<bool> {
  final SettingsDataSource _dataSource;

  SettingsCubit(this._dataSource) : super(false) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final isDark = await _dataSource.isDarkMode();
    emit(isDark);
  }

  Future<void> toggleTheme() async {
    final newValue = !state;
    await _dataSource.setDarkMode(newValue);
    emit(newValue);
  }
}
