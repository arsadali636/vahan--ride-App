import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/outline_button.dart';
import '../../../../design_system/components/primary_button.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../messaging/domain/entities/conversation.dart';
import '../../../messaging/presentation/bloc/messaging_bloc.dart';
import '../../../messaging/presentation/pages/chat_page.dart';
import '../bloc/doctor_network_bloc.dart';
import '../bloc/doctor_network_event.dart';

/// Professional-network actions on a public doctor profile: Connect, Follow, and Message.
class DoctorNetworkActions extends StatelessWidget {
  final String doctorId;
  final String? userId;
  final String? doctorName;
  final String? headline;
  final String? photoUrl;

  const DoctorNetworkActions({
    super.key,
    required this.doctorId,
    this.userId,
    this.doctorName,
    this.headline,
    this.photoUrl,
  });

  void _notAvailable(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature is not available yet'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final connStatus = context.select<DoctorNetworkBloc, String>(
      (b) => b.state.connectionStatuses[doctorId] ?? 'NONE',
    );

    return Row(
      children: [
        Expanded(child: _buildConnectButton(context, connStatus)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlineButton(
            label: 'Follow',
            icon: Icons.person_outline_rounded,
            onPressed: () => _notAvailable(context, 'Following'),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlineButton(
            label: 'Message',
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () {
              if (userId != null && userId!.isNotEmpty) {
                final messagingBloc =
                    DependencyInjection.instance.isRegistered<MessagingBloc>()
                    ? DependencyInjection.instance<MessagingBloc>()
                    : null;
                if (messagingBloc != null) {
                  messagingBloc.add(
                    ConversationStarted(
                      participantUserId: userId!,
                      participantDoctorId: doctorId,
                      participantName: doctorName,
                      participantHeadline: headline,
                      participantAvatar: photoUrl,
                    ),
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => BlocProvider<MessagingBloc>.value(
                        value: messagingBloc,
                        child: ChatPage(
                          conversation: Conversation(
                            id: '',
                            participantUserId: userId,
                            participantDoctorId: doctorId,
                            participantName: doctorName,
                            participantHeadline: headline,
                            participantAvatar: photoUrl,
                          ),
                        ),
                      ),
                    ),
                  );
                  return;
                }
              }
              _notAvailable(context, 'Messaging');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildConnectButton(BuildContext context, String status) {
    if (status.toUpperCase() == 'ACCEPTED') {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 18,
              ),
              SizedBox(width: 6),
              Text(
                'Connected',
                style: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (status.toUpperCase() == 'PENDING') {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
        ),
        child: const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule_rounded, color: AppColors.warning, size: 18),
              SizedBox(width: 6),
              Text(
                'Pending',
                style: TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PrimaryButton(
      label: 'Connect',
      icon: Icons.person_add_alt_1_outlined,
      onPressed: () {
        context.read<DoctorNetworkBloc>().add(
          DoctorConnectionRequested(doctorId),
        );
      },
    );
  }
}
