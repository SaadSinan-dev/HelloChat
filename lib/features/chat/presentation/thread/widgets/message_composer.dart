import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';

/// The message input row.
///
/// Controller and focus node are owned by the page so that it can clear the
/// field after a send and focus it when a reply starts, without this widget
/// needing to expose imperative handles.
///
/// It carries only affordances that do something. The previous version showed
/// emoji, attachment, camera and microphone buttons, none of which were wired
/// to anything — controls that look enabled and then ignore the tap are worse
/// than absent ones.
class MessageComposer extends StatelessWidget {
  const MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Material(
      color: context.colors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: ConstrainedBox(
                  // A long draft scrolls inside the field rather than pushing
                  // the conversation off the screen.
                  constraints: const BoxConstraints(
                    maxHeight: AppSizes.composerMaxHeight,
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    minLines: 1,
                    maxLines: null,
                    // Hard cap matching the domain rule, so the limit is felt
                    // as a stop rather than reported as an error after sending.
                    maxLength: MessageDraft.maxLength,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    buildCounter: _noCounter,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: l10n.messageHint,
                      border: const OutlineInputBorder(
                        borderRadius: AppRadius.xlAll,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderRadius: AppRadius.xlAll,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Rebuilds only itself as the user types.
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final canSend = controller.text.trim().isNotEmpty;
                  return IconButton.filled(
                    onPressed: canSend ? onSend : null,
                    tooltip: l10n.actionSend,
                    icon: const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(AppSizes.minTouchTarget),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `maxLength` is used purely to enforce the cap; the "0/4096" counter it
  /// normally draws would be noise in a chat composer.
  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) =>
      null;
}
