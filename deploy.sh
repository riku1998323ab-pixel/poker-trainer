#!/bin/bash
set -e
REPO="poker-trainer"
cd "$(dirname "$0")"

echo "▶ GitHubログイン状態を確認..."
if ! gh auth status >/dev/null 2>&1; then
  echo "  未ログインです。ブラウザでログインします（一度だけ）..."
  gh auth login --hostname github.com --git-protocol https --web
fi
USER=$(gh api user --jq .login)
echo "▶ ユーザー: $USER"

echo "▶ リポジトリ作成 & プッシュ..."
git init -q
git add index.html
git -c user.email="deploy@local" -c user.name="$USER" commit -q -m "poker trainer" || true
git branch -M main
gh repo create "$REPO" --public --source=. --push 2>/dev/null || (git remote add origin "https://github.com/$USER/$REPO.git" 2>/dev/null; git push -u origin main)

echo "▶ GitHub Pages を有効化..."
gh api -X POST "repos/$USER/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || \
gh api -X PUT "repos/$USER/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || true

echo ""
echo "✅ 完了！ 数十秒後にこのURLで誰でも開けます（ログイン不要）:"
echo "   https://$USER.github.io/$REPO/"
