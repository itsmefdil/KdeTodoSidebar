#!/usr/bin/env bash
# Unit tests for the data layer (TaskStore, Dates), run headless with qmltestrunner.
# Uses its own database ("KdeTodoSidebarTest"); your real tasks are never touched.
source "$(dirname "$0")/common.sh"
RUNNER="$(command -v qmltestrunner || echo /usr/lib/qt6/bin/qmltestrunner)"
QT_QPA_PLATFORM=offscreen exec "$RUNNER" -input "$PROJECT_DIR/tests" "$@"
