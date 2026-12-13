import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/result_pattern.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/data/data.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/domain.dart';

import 'package:riverpod_with_clean_arch/src/common/services/storage_service.dart';
import 'package:riverpod_with_clean_arch/src/common/services/url_launcher_service.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/data/data_sources/setting_data_source.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/repositories/setting_repository.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/read_theme_use_case.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/open_url_use_case.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/update_theme_use_case.dart';

class MockStorageService extends Mock implements StorageService {}
class MockSettingDataSource extends Mock implements SettingDataSource {}
class MockSettingRepository extends Mock implements SettingRepository {}
class MockReadThemeUseCase extends Mock implements ReadThemeUseCase {}
class MockUpdateThemeUseCase extends Mock implements UpdateThemeUseCase {}
class MockOpenUrlUseCase extends Mock implements OpenUrlUseCase {}
class MockUrlLauncherService extends Mock implements UrlLauncherService {}



void main() {
  group('ReadThemeUseCaseImpl', () {
    late MockSettingRepository mockSettingRepository;
    late ReadThemeUseCaseImpl useCase;

    setUpAll(() {
      registerFallbackValue(
        SuccessResult<SettingModel, SettingException>(
          value: SettingModel(isDarkTheme: false),
        ),
      );
      registerFallbackValue(
        SuccessResult<void, SettingException>(value: null),
      );
    });

    setUp(() {
      mockSettingRepository = MockSettingRepository();
      useCase = ReadThemeUseCaseImpl(settingRepository: mockSettingRepository);
    });

    test('delegates call to repository', () async {
      final expected = SuccessResult<SettingModel, SettingException>(
        value: SettingModel(isDarkTheme: false),
      );
      when(() => mockSettingRepository.readTheme()).thenAnswer((_) async => expected);

      final result = await useCase.call();

      expect(result, expected);
      verify(() => mockSettingRepository.readTheme()).called(1);
    });
  });

  group('UpdateThemeUseCaseImpl', () {
    late MockSettingRepository mockSettingRepository;
    late UpdateThemeUseCaseImpl useCase;

    setUp(() {
      mockSettingRepository = MockSettingRepository();
      useCase = UpdateThemeUseCaseImpl(
        settingRepository: mockSettingRepository,
      );
    });

    test('delegates call to repository', () async {
      final expected = SuccessResult<void, SettingException>(value: null);
      when(
        () => mockSettingRepository.updateTheme(isDarkTheme: any(named: 'isDarkTheme')),
      ).thenAnswer((_) async => expected);

      final result = await useCase.call(isDarkTheme: true);

      expect(result, expected);
      verify(() => mockSettingRepository.updateTheme(isDarkTheme: true)).called(1);
    });
  });
}
