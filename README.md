# Git Cleanup

> 로컬 Git 브랜치 자동 정리 도구

## 개요

Git 작업 중 원격에서 삭제된 브랜치나 추적하지 않는 로컬 브랜치가 계속 쌓이는 문제를 해결하기 위해 만든 자동화 스크립트입니다.

**문제상황:**
- 원격에서 삭제된 브랜치가 로컬에 남아있음 (`[origin/branch: gone]`)
- 실험용 로컬 브랜치들이 계속 누적됨
- `git branch -a` 결과가 지저분해짐

**해결:**
- `git cleanup-preview`: 삭제 대상 브랜치 확인
- `git cleanup`: 실제 브랜치 삭제

## 설치

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/git-cleanup/main/install.sh | bash
```

수동 설치:
```bash
# 미리보기 명령어
git config --global alias.cleanup-preview '!f() { \
    echo "Branches to be deleted:"; \
    git fetch -p; \
    git branch -vv | awk "(!/\\\[/ || /: gone]/) && !/^\\*? *(main|dev|develop|master|release\\/dev) / {print \"  - \" \\$1}"; \
}; f'

# 삭제 명령어
git config --global alias.cleanup '!f() { \
    echo "🧹 Starting branch cleanup..."; \
    git fetch -p; \
    BRANCHES=$(git branch -vv | awk "(!/\\\[/ || /: gone]/) && !/^\\*? *(main|dev|develop|master|release\\/dev) / {print \\$1}"); \
    if [ -z "$BRANCHES" ]; then \
        echo "✅ No branches to delete"; \
    else \
        echo "🗑️  Deleting branches:"; \
        echo "$BRANCHES" | sed "s/^/  - /"; \
        echo "$BRANCHES" | xargs -r git branch -D; \
        echo "✅ Cleanup completed!"; \
    fi; \
}; f'
```

## 사용법

```bash
# 1. 삭제 대상 확인
$ git cleanup-preview
Branches to be deleted:
  - feature/old-feature
  - experiment/test

# 2. 실제 삭제
$ git cleanup
🧹 Starting branch cleanup...
🗑️  Deleting branches:
  - feature/old-feature
  - experiment/test
Deleted branch feature/old-feature (was abc1234).
Deleted branch experiment/test (was def5678).
✅ Cleanup completed!
```

## 삭제 규칙

**보호 브랜치 (삭제 안됨):**
- `main`, `develop`, `dev`, `master`, `release/dev`
- 현재 체크아웃된 브랜치

**삭제 대상:**
- 원격에서 삭제된 브랜치 (`git branch -vv`에서 `[origin/branch: gone]`)
- 원격 추적 정보가 없는 로컬 브랜치

## 제거

```bash
# 자동 제거
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/git-cleanup/main/uninstall.sh | bash

# 수동 제거
git config --global --unset alias.cleanup
git config --global --unset alias.cleanup-preview
```

## 커스터마이징

보호 브랜치 추가:
```bash
# awk 패턴에서 브랜치명 추가
# 기존: *(main|dev|develop|master|release\\/dev)
# 수정: *(main|dev|develop|master|release\\/dev|staging|qa)
```

직접 함수 사용:
```bash
source scripts/cleanup-commands.sh
git-cleanup-preview
git-cleanup
```