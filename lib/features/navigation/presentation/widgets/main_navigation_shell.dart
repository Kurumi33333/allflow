import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_speech_controller.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:allflow/shared/widgets/app_motion_indexed_stack.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:allflow/shared/widgets/actions/app_capture_fab.dart';
import 'package:allflow/shared/widgets/actions/app_action_style.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onTabSelected,
    required this.onCaptureTap,
    required this.onBackToHome,
    this.hideCaptureFab = false,
    this.hideBottomNav = false,
    this.showCaptureFirstUseHint = false,
    this.onCaptureFirstUseHintSeen,
    this.onQuickCapture,
    this.voiceState = CaptureVoiceState.idle,
    this.onVoiceToggle,
    this.onPhotoCapture,
    this.onGalleryCapture,
    this.quickCaptureController,
    this.onQuickCaptureInputChanged,
    this.captureExpandRequest = 0,
    this.onCaptureExpandedChanged,
    this.quickCaptureFooter,
    this.capturePanel,
    this.capturePanelVisible = false,
    this.capturePanelDismissEnabled = true,
    this.onCaptureDismiss,
    this.syncStatus,
    this.hasPendingSharedTasks,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCaptureTap;
  final VoidCallback onBackToHome;
  final bool hideCaptureFab;

  /// Lets a page show its own bottom bar (e.g. batch actions) in the nav's place.
  final bool hideBottomNav;
  final bool showCaptureFirstUseHint;
  final VoidCallback? onCaptureFirstUseHintSeen;
  final Future<bool> Function(String text)? onQuickCapture;
  final CaptureVoiceState voiceState;
  final VoidCallback? onVoiceToggle;
  final ValueChanged<String>? onPhotoCapture;
  final ValueChanged<String>? onGalleryCapture;
  final TextEditingController? quickCaptureController;
  final ValueChanged<String>? onQuickCaptureInputChanged;
  final int captureExpandRequest;
  final ValueChanged<bool>? onCaptureExpandedChanged;
  final Widget? quickCaptureFooter;
  final Widget? capturePanel;
  final bool capturePanelVisible;
  final bool capturePanelDismissEnabled;
  final VoidCallback? onCaptureDismiss;
  final SyncRuntimeStatus? syncStatus;
  final bool? hasPendingSharedTasks;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  static const _spacesIndex = 2;
  static const _profileIndex = 3;
  var _captureExpanded = false;
  var _captureFirstUseHintSeen = false;
  var _pendingCaptureExpandRequest = 0;
  var _captureExpandRequestClearScheduled = false;

  @override
  void didUpdateWidget(covariant MainNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.captureExpandRequest != widget.captureExpandRequest) {
      _pendingCaptureExpandRequest = widget.captureExpandRequest;
    }
    if ((widget.selectedIndex == _spacesIndex ||
            widget.selectedIndex == _profileIndex) &&
        _captureExpanded) {
      _captureExpanded = false;
    }
  }

  void _handleCaptureExpandedChanged(bool expanded) {
    if (_captureExpanded == expanded) return;
    setState(() {
      _captureExpanded = expanded;
    });
    widget.onCaptureExpandedChanged?.call(expanded);
  }

  void _markCaptureFirstUseHintSeen() {
    if (_captureFirstUseHintSeen) return;
    setState(() => _captureFirstUseHintSeen = true);
    widget.onCaptureFirstUseHintSeen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final contentInset = AppPageLayoutTokens.contentHorizontalInset(
      MediaQuery.sizeOf(context).width,
    );
    final captureFabRight = contentInset > AppSpacing.pageHorizontal
        ? contentInset
        : AppSpacing.pageHorizontal;
    final viewPaddingBottom = MediaQuery.viewPaddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOverlap = (keyboardInset - viewPaddingBottom)
        .clamp(0.0, double.infinity)
        .toDouble();
    final keyboardOpen = keyboardOverlap > 0;
    final navigationBarOffset =
        (72.0 - keyboardOverlap).clamp(0.0, 72.0).toDouble();
    final actionBottom = viewPaddingBottom +
        keyboardOverlap +
        navigationBarOffset +
        AppSpacing.sm;
    final l10n = AppLocalizations.of(context);
    final captureExpandRequest = _pendingCaptureExpandRequest;
    if (captureExpandRequest > 0 && !_captureExpandRequestClearScheduled) {
      _captureExpandRequestClearScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _captureExpandRequestClearScheduled = false;
        if (!mounted) return;
        setState(() => _pendingCaptureExpandRequest = 0);
      });
    }
    final captureLabel = l10n?.captureQuickAddTooltip ?? '快速添加任务';
    final captureFirstUseHint =
        l10n?.inboxQuickCaptureFirstUseHint ?? '点 + 快速记下任务';
    final quickCaptureHint = l10n?.captureQuickAddHint ?? '快速添加任务…';
    final quickCaptureExpandTooltip = l10n?.captureQuickAddExpand ?? '展开编辑';
    final quickCaptureEditorTitle =
        l10n?.captureQuickAddEditorTitle ?? '编辑识别内容';
    final quickCaptureEditorCloseTooltip =
        l10n?.captureQuickAddEditorClose ?? '完成编辑';
    final voiceCaptureLabel = l10n?.captureVoiceStartTooltip ?? '语音输入';
    final voiceCaptureCancelLabel = l10n?.captureVoiceCancelTooltip ?? '取消启动';
    final voiceCaptureStopLabel = l10n?.captureVoiceStopTooltip ?? '停止语音输入';
    final photoCaptureLabel = l10n?.capturePhoto ?? '拍照';
    final galleryCaptureLabel = l10n?.captureGallery ?? '相册';
    final showCaptureFab = widget.selectedIndex != _spacesIndex &&
        widget.selectedIndex != _profileIndex;
    final contentKeyboardInset = keyboardOpen && showCaptureFab
        ? keyboardInset +
            (_captureExpanded
                ? AppActionTokens.captureFabSize + AppSpacing.sm
                : 0.0)
        : 0.0;
    final captureFabCanShow = showCaptureFab &&
        (!keyboardOpen || _captureExpanded || captureExpandRequest > 0);
    final captureFabVisible = captureFabCanShow && !widget.hideCaptureFab;
    final captureFabHiddenForSelection =
        showCaptureFab && widget.hideCaptureFab;
    final captureFabMounted = captureFabVisible || captureFabHiddenForSelection;
    final showCaptureFirstUseHint = widget.showCaptureFirstUseHint &&
        !_captureFirstUseHintSeen &&
        widget.selectedIndex == 0 &&
        captureFabVisible &&
        !_captureExpanded &&
        captureExpandRequest == 0;
    return PopScope(
      canPop: !widget.capturePanelVisible && widget.selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.capturePanelVisible) {
          if (widget.capturePanelDismissEnabled) {
            widget.onCaptureDismiss?.call();
          }
          return;
        }
        if (widget.selectedIndex != 0) {
          widget.onBackToHome();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scaffold(
            // Matches the tab pages' canvas so the page-switch fade-in never
            // flashes a different backdrop through the incoming page.
            backgroundColor: AppColors.of(context).canvas,
            extendBody: true,
            resizeToAvoidBottomInset: false,
            body: Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: contentKeyboardInset),
                  child: AppMotionIndexedStack(
                    index: widget.selectedIndex,
                    children: widget.pages,
                  ),
                ),
                _SyncStatusOverlay(
                  statusOverride: widget.syncStatus,
                ),
                if (captureFabMounted)
                  Positioned(
                    right: captureFabRight,
                    bottom: actionBottom,
                    child: Visibility(
                      visible: captureFabVisible,
                      maintainState: true,
                      maintainAnimation: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (showCaptureFirstUseHint) ...[
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.sizeOf(context).width -
                                    AppSpacing.pageHorizontal * 2,
                              ),
                              child: _CaptureFirstUseHint(
                                message: captureFirstUseHint,
                                onDismiss: _markCaptureFirstUseHintSeen,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          AppCaptureFab(
                            buttonKey: const Key('bottom-tab-capture'),
                            onCaptureUsed: _markCaptureFirstUseHintSeen,
                            onPressed: () {
                              _markCaptureFirstUseHintSeen();
                              widget.onCaptureTap();
                            },
                            tooltip: captureLabel,
                            semanticLabel: captureLabel,
                            onQuickCapture: widget.onQuickCapture,
                            onExpandedChanged: _handleCaptureExpandedChanged,
                            expandRequest: captureExpandRequest,
                            onVoiceTap: widget.onVoiceToggle,
                            voiceIsStarting:
                                widget.voiceState == CaptureVoiceState.starting,
                            voiceIsListening: widget.voiceState ==
                                CaptureVoiceState.listening,
                            onPhotoCapture: widget.onPhotoCapture,
                            onGalleryCapture: widget.onGalleryCapture,
                            quickCaptureController:
                                widget.quickCaptureController,
                            onQuickCaptureInputChanged:
                                widget.onQuickCaptureInputChanged,
                            quickCaptureFooter: widget.quickCaptureFooter,
                            quickCaptureHint: quickCaptureHint,
                            quickCaptureSubmitTooltip: captureLabel,
                            quickCaptureExpandTooltip:
                                quickCaptureExpandTooltip,
                            quickCaptureEditorTitle: quickCaptureEditorTitle,
                            quickCaptureEditorCloseTooltip:
                                quickCaptureEditorCloseTooltip,
                            attachmentTooltip: '添加附件',
                            voiceCaptureTooltip: voiceCaptureLabel,
                            voiceCaptureCancelTooltip: voiceCaptureCancelLabel,
                            voiceCaptureStopTooltip: voiceCaptureStopLabel,
                            photoCaptureLabel: photoCaptureLabel,
                            galleryCaptureLabel: galleryCaptureLabel,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: IgnorePointer(
              ignoring: widget.hideBottomNav,
              child: AppMotionOpacity(
                visible: !widget.hideBottomNav,
                child: _NavigationBottomBar(
                  currentIndex: widget.selectedIndex,
                  hasPendingOverride: widget.hasPendingSharedTasks,
                  onTap: widget.onTabSelected,
                ),
              ),
            ),
          ),
          if (widget.capturePanel case final panel?)
            AppModalBottomPanel(
              visible: widget.capturePanelVisible,
              dismissEnabled: widget.capturePanelDismissEnabled,
              onDismiss: widget.onCaptureDismiss ?? _noop,
              child: panel,
            ),
        ],
      ),
    );
  }
}

class _CaptureFirstUseHint extends StatelessWidget {
  const _CaptureFirstUseHint({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surfaceRaised,
      elevation: 4,
      shape: AppShapes.smoothRect(
        AppRadius.card,
        side: BorderSide(color: colors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md3,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                message,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppIconButton(
              icon: AppIcons.close,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onDismiss,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              buttonSize: 32,
              iconSize: 16,
              iconColor: colors.textSecondary,
              shadowEnabled: false,
            ),
          ],
        ),
      ),
    );
  }
}

void _noop() {}

class _SyncStatusOverlay extends StatelessWidget {
  const _SyncStatusOverlay({this.statusOverride});

  final SyncRuntimeStatus? statusOverride;

  @override
  Widget build(BuildContext context) {
    if (statusOverride case final status?) {
      return _SyncStatusPositioned(status: status);
    }
    return Consumer(
      builder: (context, ref, _) {
        final status = ref.watch(syncStatusProvider).valueOrNull ??
            const SyncRuntimeStatus.idle();
        return _SyncStatusPositioned(status: status);
      },
    );
  }
}

class _SyncStatusPositioned extends StatefulWidget {
  const _SyncStatusPositioned({required this.status});

  final SyncRuntimeStatus status;

  @override
  State<_SyncStatusPositioned> createState() => _SyncStatusPositionedState();
}

class _SyncStatusPositionedState extends State<_SyncStatusPositioned> {
  /// Last syncing status, kept so the pill can spring away with its content.
  SyncRuntimeStatus? _shown;

  @override
  void initState() {
    super.initState();
    if (widget.status.isSyncing) _shown = widget.status;
  }

  @override
  void didUpdateWidget(covariant _SyncStatusPositioned oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status.isSyncing) _shown = widget.status;
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.status.isSyncing;
    final shown = _shown;
    return Positioned(
      left: 0,
      right: 0,
      top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
      child: Align(
        alignment: Alignment.topCenter,
        child: shown == null
            ? const SizedBox.shrink()
            : SingleMotionBuilder(
                motion: visible
                    ? AppMotion.noticeEnterMotion(context)
                    : AppMotion.noticeExitMotion(context),
                from: AppMotion.hiddenProgress,
                value: visible
                    ? AppMotion.visibleProgress
                    : AppMotion.hiddenProgress,
                builder: (context, progress, child) {
                  final clamped = progress
                      .clamp(
                          AppMotion.hiddenProgress, AppMotion.visibleProgress)
                      .toDouble();
                  if (clamped <= AppMotion.hiddenProgress && !visible) {
                    return const SizedBox.shrink();
                  }
                  return AppMotionOpacityValue(
                    value: clamped,
                    child: Transform.translate(
                      offset: Offset(0, -AppSpacing.md * (1 - progress)),
                      child: Transform.scale(
                        scale: AppMotion.feedbackSnackBarEnterScale +
                            (AppMotion.restScale -
                                    AppMotion.feedbackSnackBarEnterScale) *
                                progress,
                        child: child,
                      ),
                    ),
                  );
                },
                child: SyncStatusBanner(status: shown),
              ),
      ),
    );
  }
}

class _NavigationBottomBar extends StatelessWidget {
  const _NavigationBottomBar({
    required this.currentIndex,
    required this.hasPendingOverride,
    required this.onTap,
  });

  final int currentIndex;
  final bool? hasPendingOverride;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (hasPendingOverride case final hasPending?) {
      return _AppBottomNavView(
        currentIndex: currentIndex,
        hasPendingSharedTasks: hasPending,
        onTap: onTap,
      );
    }
    return Consumer(
      builder: (context, ref, _) {
        final hasPending = ref.watch(
          sharedTasksProvider.select(
            (value) => value.valueOrNull?.isNotEmpty ?? false,
          ),
        );
        return _AppBottomNavView(
          currentIndex: currentIndex,
          hasPendingSharedTasks: hasPending,
          onTap: onTap,
        );
      },
    );
  }
}

class _AppBottomNavView extends StatelessWidget {
  const _AppBottomNavView({
    required this.currentIndex,
    required this.hasPendingSharedTasks,
    required this.onTap,
  });

  final int currentIndex;
  final bool hasPendingSharedTasks;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      currentIndex: currentIndex,
      hasPendingSharedTasks: hasPendingSharedTasks,
      onTap: onTap,
    );
  }
}
