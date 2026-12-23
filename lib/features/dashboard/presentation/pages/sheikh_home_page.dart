import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class SheikhHomePage extends StatelessWidget {
  const SheikhHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final name = state is Authenticated ? state.user.fullName : '';
    final now = DateTime.now();
    final today = '${weekdayNames[now.weekday % 7]}، ${formatDate(now)}';

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            BrandHeader(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'السلام عليكم ورحمة الله',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: AppColors.gold100,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name.isEmpty ? 'مرحبًا' : name,
                          style: GoogleFonts.amiri(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ivory,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          today,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.ivory.withValues(alpha: 0.75),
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
            Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  QuickActionTile(
                    icon: Icons.people_alt_outlined,
                    label: 'الطلاب',
                    onTap: () => context.go('/sheikh/students'),
                  ),
                  QuickActionTile(
                    icon: Icons.groups_2_outlined,
                    label: 'المجموعات',
                    onTap: () => context.go('/sheikh/groups'),
                  ),
                  QuickActionTile(
                    icon: Icons.menu_book_outlined,
                    label: 'التسميع',
                    gold: true,
                    onTap: () => context.push('/sheikh/recite'),
                  ),
                  QuickActionTile(
                    icon: Icons.event_available_outlined,
                    label: 'الحضور',
                    onTap: () => context.push('/sheikh/attendance'),
                  ),
                  const QuickActionTile(
                    icon: Icons.payments_outlined,
                    label: 'الاشتراكات',
                    soon: true,
                    gold: true,
                  ),
                  const QuickActionTile(
                    icon: Icons.bar_chart_rounded,
                    label: 'التقارير',
                    soon: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}