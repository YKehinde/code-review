#!/usr/bin/env bash
# Build a throwaway git repo with a seeded change for testing code-review.
#   ./tests/make-fixture.sh          seeded problems on all three axes
#   ./tests/make-fixture.sh clean    a correct change that should give the all-clear
# Output repo: /tmp/review-fixture (override with FIXTURE_DIR)

set -euo pipefail
MODE="${1:-seeded}"
DIR="${FIXTURE_DIR:-/tmp/review-fixture}"

if [ -e "$DIR" ]; then
  echo "$DIR already exists. Delete it yourself or set FIXTURE_DIR to a new path." >&2
  exit 1
fi
mkdir -p "$DIR/src" "$DIR/docs/specs"
cd "$DIR"
git init -q -b main
git config user.email "test@example.com"
git config user.name "Fixture"

cat > CONTRIBUTING.md <<'EOF'
# Contributing

- Use named exports only. No default exports.
- Component files are PascalCase (`BasketSummary.tsx`).
- Money is held in integer pence. Plain `number` is fine; we do not use branded types.
- Interactive elements must be real `button` or `a` elements.
- Tests query by role or label (React Testing Library), never by test id.
EOF

cat > src/money.ts <<'EOF'
export function formatPence(pence: number): string {
  return `£${(pence / 100).toFixed(2)}`;
}
EOF

cat > src/BasketSummary.tsx <<'EOF'
import { formatPence } from './money';

export function BasketSummary({ totalPence }: { totalPence: number }) {
  return <p>Total: {formatPence(totalPence)}</p>;
}
EOF

echo '{"lockfileVersion": 1}' > package-lock.json
git add -A && git commit -q -m "Initial basket summary"

if [ "$MODE" = "clean" ]; then
  git checkout -q -b PROJ-200-show-item-count
  cat > docs/specs/PROJ-200.md <<'EOF'
# PROJ-200 Show item count

1. The basket summary shows the number of items, for example "3 items".
2. A basket with exactly one item shows "1 item" (singular).
EOF
  cat > src/BasketSummary.tsx <<'EOF'
import { formatPence } from './money';

export function BasketSummary({ totalPence, itemCount }: { totalPence: number; itemCount: number }) {
  const label = itemCount === 1 ? '1 item' : `${itemCount} items`;
  return (
    <p>
      {label}. Total: {formatPence(totalPence)}
    </p>
  );
}
EOF
  git commit -qam "PROJ-200: show item count"
  echo "Clean fixture ready in $DIR (branch PROJ-200-show-item-count). Expect the all-clear line."
  exit 0
fi

git checkout -q -b PROJ-123-basket-discount

cat > docs/specs/PROJ-123.md <<'EOF'
# PROJ-123 Basket discount

1. A discount percentage can be applied to the basket total.
2. The discount applies to the whole basket total, before delivery.
3. The discount is capped at 50 percent. A larger value is treated as 50.
4. The discounted total is rounded to the nearest penny.
5. The basket summary shows the discount amount as a separate line.
EOF

cat > src/discount.ts <<'EOF'
export function applyDiscount(totalPence: number, percent: number): number {
  return Math.floor(totalPence * (1 - percent / 100));
}

export function rememberPromo(code: string) {
  localStorage.setItem('promo', code);
}

export default applyDiscount;
EOF

git mv src/BasketSummary.tsx src/basketSummary.tsx   # case-only rename, safe on macOS too
cat > src/basketSummary.tsx <<'EOF'
import { useEffect, useState } from 'react';
import { formatPence } from './money';
import { applyDiscount } from './discount';

export default function basketSummary({ totalPence, percent, note }: { totalPence: any; percent: number; note: string }) {
  const [discounted, setDiscounted] = useState(0);

  useEffect(() => {
    setDiscounted(applyDiscount(totalPence, percent));
  }, [totalPence]);

  return (
    <div>
      <div onClick={() => setDiscounted(0)}>Remove discount</div>
      <p dangerouslySetInnerHTML={{ __html: note }} />
      <p>Total: {formatPence(discounted)}</p>
    </div>
  );
}
EOF

echo '{"lockfileVersion": 2, "noise": true}' > package-lock.json
git add -A && git commit -q -m "PROJ-123: basket discount"

# Untracked file the review must also read
cat > src/promo.ts <<'EOF'
export function parsePromo(raw: string) {
  const data = JSON.parse(raw);
  return data.code.toUpperCase();
}
EOF

echo "Seeded fixture ready in $DIR (branch PROJ-123-basket-discount, 1 untracked file)."
