import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moc_mobile/presentation/moc_video/bloc/moc_video_bloc.dart';
import 'package:moc_mobile/presentation/moc_video/widgets/moc_video_web_view.dart';
import 'package:moc_mobile/presentation/widgets/app_button.dart';

class MocVideoPage extends StatelessWidget {
  const MocVideoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Videos')),
      body: BlocBuilder<MocVideoBloc, MocVideoState>(
        builder: (context, state) {
          final url = state.handoffUrl?.trim();
          final hasUrl = url != null && url.isNotEmpty;

          if (state.status == MocVideoStatus.error && !hasUrl) {
            return _ErrorBody(
              message: state.errorMessage ?? 'No handoff data',
              onRetry: () => context
                  .read<MocVideoBloc>()
                  .add(const MocVideoSessionExpired()),
            );
          }

          if (!hasUrl) {
            if (state.status == MocVideoStatus.refreshing) {
              return const Center(child: CircularProgressIndicator());
            }
            return const Center(
              child: Text(
                'No handoff data',
                textAlign: TextAlign.center,
              ),
            );
          }

          return Stack(
            children: [
              MocVideoWebView(
                url: url,
                suppressLogin: state.status == MocVideoStatus.refreshing,
                onSessionExpired: () {
                  context
                      .read<MocVideoBloc>()
                      .add(const MocVideoSessionExpired());
                },
              ),
              if (state.status == MocVideoStatus.error &&
                  state.errorMessage != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          AppButton(
                            label: 'Retry',
                            onPressed: () {
                              context
                                  .read<MocVideoBloc>()
                                  .add(const MocVideoSessionExpired());
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              AppButton(label: 'Retry', onPressed: onRetry!),
            ],
          ],
        ),
      ),
    );
  }
}
