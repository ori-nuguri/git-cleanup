#!/bin/bash

# Git Cleanup 설치 스크립트
# git cleanup과 cleanup-preview 명령어를 자동으로 설치합니다

set -e

echo "🧹 Installing Git Cleanup commands..."
echo ""

# Git이 설치되어 있는지 확인
if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed. Please install Git first."
    exit 1
fi

# cleanup-preview 명령어 설치
echo "📋 Adding cleanup-preview command..."
git config --global alias.cleanup-preview '!f() { \
    echo "Branches to be deleted:"; \
    git fetch -p; \
    git branch -vv | awk "(!/\\\[/ || /: gone]/) && !/^\\*? *(main|dev|develop|master|release\\/dev) / {print \"  - \" \\$1}"; \
}; f'

# cleanup 명령어 설치
echo "🗑️  Adding cleanup command..."
git config --global alias.cleanup '!f() { \
    echo "🧹 Starting branch cleanup..."; \
    git fetch -p; \
    BRANCHES_TO_DELETE=$(git branch -vv | awk "(!/\\\[/ || /: gone]/) && !/^\\*? *(main|dev|develop|master|release\\/dev) / {print \\$1}"); \
    if [ -z "$BRANCHES_TO_DELETE" ]; then \
        echo "✅ No branches to delete"; \
    else \
        echo "🗑️  Deleting branches:"; \
        echo "$BRANCHES_TO_DELETE" | sed "s/^/  - /"; \
        echo "$BRANCHES_TO_DELETE" | xargs -r git branch -D; \
        echo "✅ Cleanup completed!"; \
    fi; \
}; f'

echo ""
echo "✅ Git Cleanup installation completed!"
echo ""
echo "🚀 Usage:"
echo "  git cleanup-preview  # Preview branches to be deleted"
echo "  git cleanup          # Actually delete unnecessary branches"
echo ""
echo "📚 More information:"
echo "  https://github.com/YOUR_USERNAME/git-cleanup"
echo ""
echo "⚠️  Safety note:"
echo "  Always run 'git cleanup-preview' first to see what will be deleted!"
echo ""
echo "🙏 If you find this helpful, please star the repository!"