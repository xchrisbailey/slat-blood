APP := target/release/Slat Blood.app
DEST := /Applications/Slat Blood.app

.PHONY: build install verify

build:
	SLAT_REBUILD_ENGINE=1 ./scripts/build-blood-app-bundle.sh --release

install: build
	@if pgrep -f '^/Applications/Slat Blood\.app/Contents/MacOS/slat-app' >/dev/null; then \
		echo "Quit Slat Blood before installing." >&2; exit 1; \
	fi
	codesign --verify --deep --strict "$(APP)"
	ditto "$(APP)" "$(DEST)"
	codesign --verify --deep --strict "$(DEST)"

verify: build
	./scripts/blood-verify.sh
	"$(APP)/Contents/MacOS/slat-app" --smoke
	python3 scripts/verify-packaged-engine.py "$(APP)"
