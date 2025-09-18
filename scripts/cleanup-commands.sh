#!/bin/bash

# Git Cleanup 명령어들
# 대체 설치 방법 - 이 파일을 source하여 함수를 직접 사용
# 사용법: source scripts/cleanup-commands.sh

# 출력 색상 설정 (선택사항)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # 색상 없음

# 삭제될 브랜치를 미리보는 함수
git-cleanup-preview() {
    echo -e "${BLUE}🔍 Fetching remote information...${NC}"
    git fetch -p

    echo -e "${YELLOW}Branches to be deleted:${NC}"

    # 삭제할 브랜치 찾기
    BRANCHES=$(git branch -vv | awk '(!/\[/ || /: gone]/) && !/^\*? *(main|dev|develop|master|release\/dev) / {print $1}')

    if [ -z "$BRANCHES" ]; then
        echo -e "${GREEN}✅ No branches to delete${NC}"
    else
        echo "$BRANCHES" | sed 's/^/  - /'
    fi
}

# 실제로 불필요한 브랜치를 삭제하는 함수
git-cleanup() {
    echo -e "${BLUE}🧹 Starting branch cleanup...${NC}"
    git fetch -p

    # 삭제할 브랜치 찾기
    BRANCHES_TO_DELETE=$(git branch -vv | awk '(!/\[/ || /: gone]/) && !/^\*? *(main|dev|develop|master|release\/dev) / {print $1}')

    if [ -z "$BRANCHES_TO_DELETE" ]; then
        echo -e "${GREEN}✅ No branches to delete${NC}"
        return
    fi

    echo -e "${YELLOW}🗑️  Deleting branches:${NC}"
    echo "$BRANCHES_TO_DELETE" | sed 's/^/  - /'

    # 확인 요청
    echo ""
    read -p "Are you sure you want to delete these branches? (y/N): " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "$BRANCHES_TO_DELETE" | xargs -r git branch -D
        echo -e "${GREEN}✅ Cleanup completed!${NC}"
    else
        echo -e "${YELLOW}❌ Cleanup cancelled${NC}"
    fi
}

# 도움말을 보여주는 함수
git-cleanup-help() {
    echo "Git Cleanup Commands Help"
    echo ""
    echo "Available functions:"
    echo "  git-cleanup-preview  - Show branches that would be deleted"
    echo "  git-cleanup          - Delete unnecessary branches (with confirmation)"
    echo "  git-cleanup-help     - Show this help message"
    echo ""
    echo "Protected branches (never deleted):"
    echo "  - main, develop, dev, master, release/dev"
    echo "  - Currently checked out branch"
    echo ""
    echo "Branches that will be deleted:"
    echo "  - Local branches that were deleted on remote"
    echo "  - Local-only branches with no remote tracking"
    echo ""
    echo "Usage:"
    echo "  1. Source this file: source scripts/cleanup-commands.sh"
    echo "  2. Run git-cleanup-preview first to see what will be deleted"
    echo "  3. Run git-cleanup to actually delete the branches"
}

echo "Git Cleanup Commands loaded!"
echo "Run 'git-cleanup-help' for usage information."