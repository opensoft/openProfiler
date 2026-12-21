# The NSIS compiler supplies the actual uninstaller before compressing it.
!uninstfinalize '"$%OP_NSIS_PWSH%" -NoLogo -NoProfile -NonInteractive -File "$%OP_NSIS_FINALIZER%" "%1"' = 0
