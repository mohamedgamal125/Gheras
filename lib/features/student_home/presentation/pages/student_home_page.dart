import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final name = state is Authenticated ? state.user.fullName : '';

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            BrandHeader(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'السلام عليكم',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: AppColors.gold100,
                          ),
                        ),
                        Text(
                          name.isEmpty ? 'مرحبًا' : name,
                          style: GoogleFonts.amiri(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ivory,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'تسجيل الخروج',
                    icon: const Icon(Icons.logout, color: AppColors.ivory),
                    onPressed: () => context.read<AuthCubit>().signOut(),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: SectionCard(
                title: 'الحفظ المطلوب',
                child: SizedBox(
                  height: 220,
                  child: EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'لا يوجد تكليف حاليًا',
                    subtitle: 'سيظهر هنا حفظك القادم بعد أول تسميع',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}