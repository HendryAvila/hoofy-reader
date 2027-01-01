#!/usr/bin/env sh
# Stages Blood 0.0.22's `pkg/ui` and its 7 subpackages into `vendor/ui*` and applies
# Hoofy Reader's small `Scene.scroll_id_by` extension idempotently (Linux & macOS).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
BLOOD_TAG="${HOOFY_BLOOD_TAG:-v0.0.22}"
UI_DIR="$ROOT/vendor/ui"

if [ -f "$UI_DIR/ui.blood" ] && [ -f "$ROOT/vendor/ui_app/runner.blood" ] && grep -q "Scene\.scroll_id_by" "$UI_DIR/step.blood" 2>/dev/null; then
    echo "vendor/ui* already staged at $ROOT/vendor"
    exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ARCHIVE="$TMP/blood-${BLOOD_TAG}.tar.gz"
URL="https://github.com/anomalyco/blood/archive/refs/tags/${BLOOD_TAG}.tar.gz"
echo "Fetching Blood UI snapshot (${BLOOD_TAG}) from $URL ..."
curl -fsSL "$URL" -o "$ARCHIVE"

SRC_TOP="$TMP/src"
mkdir -p "$SRC_TOP"
tar -xzf "$ARCHIVE" -C "$SRC_TOP" --strip-components=1 "blood-${BLOOD_TAG#v}/pkg/ui"

SRC_UI="$SRC_TOP/pkg/ui"
if [ ! -f "$SRC_UI/ui.blood" ]; then
    echo "error: expected pkg/ui/ui.blood inside $URL" >&2
    exit 1
fi

mkdir -p "$ROOT/vendor"

# Stage subpackages into vendor/ui_<name>
SUBPKGS="app authority doc handoff inbox render_plan tokens"
for sub in $SUBPKGS; do
    rm -rf "$ROOT/vendor/ui_${sub}"
    mkdir -p "$ROOT/vendor/ui_${sub}"
    cp -R "$SRC_UI/$sub/." "$ROOT/vendor/ui_${sub}/"
    # Remove test files from staged vendor subpackages
    find "$ROOT/vendor/ui_${sub}" -name '*_tests.blood' -delete 2>/dev/null || true
done

# Stage main vendor/ui without subpackages, tests, or unused platform targets
rm -rf "$UI_DIR"
mkdir -p "$UI_DIR"
cp -R "$SRC_UI/." "$UI_DIR/"
for rm_dir in app authority doc handoff inbox render_plan tokens android desktop examples terminal web; do
    rm -rf "$UI_DIR/$rm_dir"
done
find "$UI_DIR" -maxdepth 1 -name '*_tests.blood' -delete 2>/dev/null || true

# Write workspace-adapted package.blood manifests for vendor/ui_*
cat > "$ROOT/vendor/ui_app/package.blood" <<'EOF'
/// Desktop pull-yield application runner (`ui.app`) staged from Blood 0.0.22.
Package {
    name: "ui.app"
    caps: []
    deps: [
        Dep { name: "ui", allow_ffi: true },
        Dep { name: "ui.tokens" },
    ]
    batches: [
        Batch { name: "ui.app", include: ["vendor/ui_app/*.blood"] }
    ]
}
EOF

for sub in authority doc handoff inbox render_plan tokens; do
    cat > "$ROOT/vendor/ui_${sub}/package.blood" <<EOF
Package {
    name: "ui.${sub}"
    caps: []
    batches: [ Batch { name: "ui.${sub}", include: ["vendor/ui_${sub}/*.blood"] } ]
}
EOF
done

# Adapt vendor/ui/package.blood for workspace-vendored layout
python3 - "$UI_DIR/package.blood" "$UI_DIR/step.blood" <<'PY'
import sys

pkg_path, step_path = sys.argv[1], sys.argv[2]

with open(pkg_path, "r", encoding="utf-8") as fh:
    pkg = fh.read()

pkg = pkg.replace('Dep { name: "abi" },', 'Dep { name: "abi", source: .Blood },')
pkg = pkg.replace('    test_deps: [Dep { name: "verify" }]\n', '')
pkg = pkg.replace(
    '        Batch { name: "ui", include: ["pkg/ui/*.blood"], exclude: ["pkg/ui/*_tests.blood"] }\n'
    '        Batch { name: "tests", marks: [.Test, .Leaf], include: ["pkg/ui/*_tests.blood"] }',
    '        Batch { name: "ui", include: ["vendor/ui/*.blood"] }'
)

with open(pkg_path, "w", encoding="utf-8", newline="\n") as fh:
    fh.write(pkg)

with open(step_path, "r", encoding="utf-8") as fh:
    step = fh.read()

if "Scene.scroll_id_by" not in step:
    needle = "pub fn Scene.scroll_of<Msg>(w: ui.Scene<Msg>, id: ui.Id) -> f32 {\n    w.eph.scroll_of(id)\n}\n"
    insert = needle + """
/// Programmatically advance the scroll container `id` by `dy` logical points (positive scrolls
/// down), clamped to its scrollable range. Returns true when the offset moved.
@budget(max_heap_allocs: 0)
pub fn Scene.scroll_id_by<Msg>(mut w: Scene<Msg>, id: ui.Id, dy: f32) -> bool {
    if !std.f32.is_finite(dy) || dy == 0.0 { return false }
    let .Some(s) = w.scroll_range_for(id.bits) else { return false }
    if s.most <= 0.0 { return false }
    let moved = w.eph.scroll_by(id, dy, s.most, w.now_ns)
    if moved { w.scroll_moved = true }
    moved
}
"""
    if needle not in step:
        raise SystemExit("error: could not locate Scene.scroll_of anchor in vendor/ui/step.blood")
    step = step.replace(needle, insert, 1)
    with open(step_path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(step)
PY

echo "Staged vendor/ui* from Blood ${BLOOD_TAG} cleanly."
