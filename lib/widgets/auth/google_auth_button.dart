import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';

class GoogleAuthButton extends ConsumerWidget {
  final String label;
  final VoidCallback? onSuccess;
  final VoidCallback? onError;

  const GoogleAuthButton({
    super.key,
    required this.label,
    this.onSuccess,
    this.onError,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final googleAuthState = ref.watch(googleAuthProvider);
    final googleAuthNotifier = ref.read(googleAuthProvider.notifier);

    final isDisabled = googleAuthState.isLoading || googleAuthState.isRetrying;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
            ),
            onPressed:
                isDisabled
                    ? null
                    : () async {
                      try {
                        final success =
                            await googleAuthNotifier.signInWithGoogle();
                        if (success) {
                          // OAuth flow initiated - user will be redirected to Google
                          // Success callback will be handled by OAuth callback processor
                          if (onSuccess != null) {
                            onSuccess!();
                          }
                        } else if (onError != null) {
                          onError!();
                        }
                      } catch (e) {
                        // Handle any unexpected errors
                        if (onError != null) {
                          onError!();
                        }
                      }
                    },
            child: _buildButtonContent(googleAuthState),
          ),
        ),
        if (googleAuthState.error != null)
          _buildErrorSection(googleAuthState, googleAuthNotifier),
      ],
    );
  }

  Widget _buildButtonContent(GoogleAuthState state) {
    if (state.isLoading) {
      return const SizedBox(
        height: 24,
        width: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
      );
    }

    if (state.isRetrying) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Retrying... (${state.retryCount}/3)',
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.orange,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/google-logo.png',
          height: 24,
          width: 24,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to icon if image not found
            return const Icon(
              Icons.g_mobiledata,
              size: 24,
              color: Colors.black87,
            );
          },
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorSection(
    GoogleAuthState state,
    GoogleAuthNotifier notifier,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Text(
            state.error!,
            style: GoogleFonts.roboto(color: Colors.redAccent, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          if (state.canRetry && !state.isRetrying) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                await notifier.retrySignIn();
              },
              child: Text(
                'Try Again',
                style: GoogleFonts.roboto(
                  color: Colors.blue,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'Check browser console (F12) for detailed error information.\nIf popup is blocked, please allow popups for this site.',
            style: GoogleFonts.roboto(
              color: Colors.grey[600],
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
