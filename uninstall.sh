#!/bin/bash

# Git Cleanup 제거 스크립트
# git cleanup과 cleanup-preview 명령어를 제거합니다

set -e

echo "🗑️  Uninstalling Git Cleanup commands..."
echo ""

# cleanup-preview 명령어 제거
if git config --global --get alias.cleanup-preview > /dev/null 2>&1; then
    echo "📋 Removing cleanup-preview command..."
    git config --global --unset alias.cleanup-preview
    echo "✅ cleanup-preview removed"
else
    echo "📋 cleanup-preview command not found (already removed)"
fi

# cleanup 명령어 제거
if git config --global --get alias.cleanup > /dev/null 2>&1; then
    echo "🧹 Removing cleanup command..."
    git config --global --unset alias.cleanup
    echo "✅ cleanup removed"
else
    echo "🧹 cleanup command not found (already removed)"
fi

echo ""
echo "✅ Git Cleanup uninstallation completed!"
echo ""
echo "👋 Thank you for using Git Cleanup!"
echo "📝 If you have feedback or suggestions:"
echo "  https://github.com/YOUR_USERNAME/git-cleanup/issues"