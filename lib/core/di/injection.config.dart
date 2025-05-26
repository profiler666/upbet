// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/auth/services/auth_service.dart' as _i1042;
import '../../features/browse/services/browse_service.dart' as _i1064;
import '../../features/create/services/bet_creation_service.dart' as _i809;
import '../../features/join/services/join_service.dart' as _i133;
import '../../features/settings/services/settings_service.dart' as _i647;
import '../config/app_config.dart' as _i650;
import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.singleton<_i650.AppConfig>(() => _i650.AppConfig());
    gh.singleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.singleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.singleton<_i116.GoogleSignIn>(() => registerModule.googleSignIn);
    gh.factory<_i647.SettingsService>(
        () => _i647.SettingsService(gh<_i460.SharedPreferences>()));
    gh.factory<_i1042.AuthService>(() => _i1042.AuthService(
          gh<_i59.FirebaseAuth>(),
          gh<_i974.FirebaseFirestore>(),
          gh<_i116.GoogleSignIn>(),
        ));
    gh.factory<_i1064.BrowseService>(() => _i1064.BrowseService(
          gh<_i974.FirebaseFirestore>(),
          gh<_i59.FirebaseAuth>(),
        ));
    gh.factory<_i809.BetCreationService>(() => _i809.BetCreationService(
          gh<_i974.FirebaseFirestore>(),
          gh<_i59.FirebaseAuth>(),
        ));
    gh.factory<_i133.JoinService>(() => _i133.JoinService(
          gh<_i974.FirebaseFirestore>(),
          gh<_i59.FirebaseAuth>(),
        ));
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
