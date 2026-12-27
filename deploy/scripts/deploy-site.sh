#!/usr/bin/env bash
# Deploy the static SwarRelay commercial website (site/) via Cloudflare Pages or Vercel CLI.
# Account rule: Enforces interactive identity verification so ONLY RTX or Punyansh accounts are used.
# Usage:
#   bash deploy/scripts/deploy-site.sh cloudflare
#   bash deploy/scripts/deploy-site.sh vercel
set -euo pipefail

TARGET="${1:-cloudflare}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SITE_DIR="$REPO_ROOT/site"

case "$TARGET" in
  cloudflare)
    echo "==> Checking active Cloudflare Wrangler account..."
    npx wrangler whoami || { echo "Run 'npx wrangler login' with your RTX or Punyansh account first."; exit 1; }
    read -r -p "Confirm this is an RTX or Punyansh Cloudflare account? [y/N] " CONFIRM
    [[ "$CONFIRM" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
    npx wrangler pages deploy "$SITE_DIR" --project-name swarrelay-site
    ;;
  vercel)
    echo "==> Checking active Vercel CLI account..."
    npx vercel whoami || { echo "Run 'npx vercel login' with your RTX or Punyansh account first."; exit 1; }
    read -r -p "Confirm this is an RTX or Punyansh Vercel account? [y/N] " CONFIRM
    [[ "$CONFIRM" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
    npx vercel --cwd "$SITE_DIR" --prod --local-config "$REPO_ROOT/deploy/site-hosting/vercel.json"
    ;;
  *)
    echo "Usage: $0 [cloudflare|vercel]"
    exit 1
    ;;
esac
