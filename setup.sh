#!/usr/bin/env bash
# setup.sh — one-time environment setup for the "flowly" project.
#
# Usage:
#   chmod +x setup.sh
#   ./setup.sh
#
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "==> flowly :: setting up project in $PROJECT_DIR"

# ---------------------------------------------------------------------------
# 1. Prerequisite checks
# ---------------------------------------------------------------------------
if ! command -v node >/dev/null 2>&1; then
    echo "ERROR: Node.js is required but was not found on PATH." >&2
    echo "       Install it from https://nodejs.org (LTS recommended) and re-run." >&2
    exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
    echo "ERROR: npm is required but was not found on PATH." >&2
    exit 1
fi

echo "==> Using node $(node --version) / npm $(npm --version)"

# ---------------------------------------------------------------------------
# 2. Install JavaScript dependencies (@supabase/supabase-js, framer-motion, …)
# ---------------------------------------------------------------------------
echo "==> Installing npm dependencies"
if [ -f package-lock.json ]; then
    npm ci --no-audit --no-fund || npm install --no-audit --no-fund
else
    npm install --no-audit --no-fund
fi

# ---------------------------------------------------------------------------
# 3. Supabase CLI (optional — used for local dev / storage / migrations).
#    We do NOT fail the setup if it cannot be installed.
# ---------------------------------------------------------------------------
if command -v supabase >/dev/null 2>&1; then
    echo "==> Supabase CLI already installed: $(supabase --version 2>/dev/null || echo 'unknown')"
else
    echo "==> Supabase CLI not found – attempting install via npm (optional)"
    if npm install --no-save --no-audit --no-fund supabase@latest >/dev/null 2>&1 \
        && [ -x node_modules/.bin/supabase ]; then
        echo "==> Installed Supabase CLI locally: $(./node_modules/.bin/supabase --version 2>/dev/null || echo 'unknown')"
    else
        echo "WARN: Could not install the Supabase CLI automatically." >&2
        echo "      Install it manually: https://supabase.com/docs/guides/cli" >&2
    fi
fi

# ---------------------------------------------------------------------------
# 4. Environment variables (.env.local)
# ---------------------------------------------------------------------------
if [ ! -f .env.local ] && [ ! -f .env ]; then
    echo "==> Creating .env.local with placeholder values"
    cat > .env.local <<'EOF'
# flowly – Supabase configuration
# Get these from https://supabase.com/dashboard → your project → Settings → API
NEXT_PUBLIC_SUPABASE_URL=https://YOUR-PROJECT-REF.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR-ANON-PUBLIC-KEY
SUPABASE_SERVICE_ROLE_KEY=YOUR-SERVICE-ROLE-KEY
EOF
else
    echo "==> Environment file already exists – leaving it untouched"
fi

# ---------------------------------------------------------------------------
# 5. Expected project structure (src/app/record, src/app/view/[id],
#    src/app/api/upload, src/components, src/lib)
# ---------------------------------------------------------------------------
echo "==> Ensuring expected source directories exist"
mkdir -p src/app/record "src/app/view/[id]" src/app/api/upload src/components src/lib

echo ""
echo "==> Setup complete!"
echo "    Next steps:"
echo "      1. Edit .env.local and fill in your Supabase URL + anon key."
echo "      2. Add a framework (e.g. 'npx create-next-app@latest .' or add"
echo "         next/react to package.json) if you have not scaffolded one yet."
echo "      3. Start hacking in src/app/record (upload flow) and"
echo "         src/app/view/[id] (playback flow)."
