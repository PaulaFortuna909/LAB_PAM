import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_theme.dart';
import 'core/di/injection.dart';
import 'domain/usecases/get_appointment_details.dart';
import 'domain/usecases/get_home_feed.dart';
import 'presentation/cubits/home/home_cubit.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(ClinicApp(dependencies: AppDependencies.remote()));
}

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    // Use case-urile sunt disponibile în tot arborele de widget-uri.
    // HomeCubit e deasupra lui MaterialApp ca să fie accesibil
    // și din pagina de detalii (favorite sincronizate).
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<GetHomeFeed>.value(value: dependencies.getHomeFeed),
        RepositoryProvider<GetAppointmentDetails>.value(
          value: dependencies.getAppointmentDetails,
        ),
      ],
      child: BlocProvider(
        create: (context) => HomeCubit(context.read<GetHomeFeed>())..load(),
        child: MaterialApp(
          title: 'Lab 4 - REST API & Clean Architecture',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
