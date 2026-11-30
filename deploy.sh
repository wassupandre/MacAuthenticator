#!/bin/bash
# Publica uma nova versão do macAuthenticator no GitHub.
#
# Uso:
#   ./deploy.sh                 -> incrementa o patch (1.0.0 -> 1.0.1)
#   ./deploy.sh minor           -> 1.0.0 -> 1.1.0
#   ./deploy.sh major           -> 1.0.0 -> 2.0.0
#   ./deploy.sh 1.4.2           -> versão explícita
#   ./deploy.sh patch "Notas"   -> notas da release (padrão: geradas pelo GitHub)
#
# Requer o GitHub CLI autenticado:  brew install gh && gh auth login
set -e
cd "$(dirname "$0")"

SWIFT="MacAuthenticator.swift"
ZIP="MacAuthenticator.zip"
BUMP="${1:-patch}"
NOTES="$2"

command -v gh >/dev/null || { echo "Erro: GitHub CLI não encontrado. Instale com: brew install gh && gh auth login"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Erro: GitHub CLI não autenticado. Rode: gh auth login"; exit 1; }

BRANCH=$(git rev-parse --abbrev-ref HEAD)
[ "$BRANCH" = "main" ] || { echo "Erro: faça o deploy a partir da branch main (atual: $BRANCH)"; exit 1; }

CURRENT=$(sed -n 's/^ *static let version = "\(.*\)".*/\1/p' "$SWIFT" | head -1)
[ -n "$CURRENT" ] || { echo "Erro: AppInfo.version não encontrado em $SWIFT"; exit 1; }

IFS=. read -r MAJOR MINOR PATCH <<< "$CURRENT"
case "$BUMP" in
    patch) NEW="$MAJOR.$MINOR.$((PATCH + 1))" ;;
    minor) NEW="$MAJOR.$((MINOR + 1)).0" ;;
    major) NEW="$((MAJOR + 1)).0.0" ;;
    [0-9]*.[0-9]*.[0-9]*) NEW="$BUMP" ;;
    *) echo "Uso: ./deploy.sh [patch|minor|major|X.Y.Z] [\"notas\"]"; exit 1 ;;
esac
TAG="v$NEW"

git fetch --tags --quiet origin
if git rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
    echo "Erro: a tag $TAG já existe."; exit 1
fi

echo "Versão atual: $CURRENT"
echo "Nova versão:  $NEW ($TAG)"
read -r -p "Publicar $TAG no GitHub? [s/N] " CONFIRM
[[ "$CONFIRM" =~ ^[sSyY]$ ]] || { echo "Cancelado."; exit 0; }

echo "Atualizando AppInfo.version..."
sed -i '' "s/^\( *static let version = \"\).*\(\"\)/\1$NEW\2/" "$SWIFT"

./build.sh

echo "Criando commit e tag..."
git add -A
git commit -m "Release $TAG"
git tag -a "$TAG" -m "macAuthenticator $TAG"
git push origin main
git push origin "$TAG"

echo "Publicando release no GitHub..."
if [ -n "$NOTES" ]; then
    gh release create "$TAG" "$ZIP" --title "macAuthenticator $TAG" --notes "$NOTES"
else
    gh release create "$TAG" "$ZIP" --title "macAuthenticator $TAG" --generate-notes
fi

echo "Pronto: $TAG publicada com $ZIP"
