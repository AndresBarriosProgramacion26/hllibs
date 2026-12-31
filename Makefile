PACKAGES := hlev hlwin hlgpu hlgraphics hlgui hlshaders hltensor hl_zip hl_zbench hlflock \
            hl_crypto hl_cli hl_datetime hl_yaml hl_image hl_sqlite hl_ws hl_linalg \
            hl_pool hl_audio hl_ecs hl_gamepad hl_markdown hl_physics hl_wire hl_xml \
            hl_gltf hl_tui hl_web hl_redis hl_nogc_io hl_prism hlqlora \
            hl_math_big hl_diff hl_cron hl_glob hl_prop hl_metrics \
            hl_mime hl_svg hl_pdf hl_auth hl_dns hl_pg hl_interop hl_openssl

.PHONY: all test test-c clean

all: test

test:
	@total=0; \
	for pkg in $(PACKAGES); do \
		if [ -f "$$pkg/Makefile" ]; then total=$$((total + 1)); fi; \
	done; \
	idx=0; \
	suite_start=$$(date +%s); \
	for pkg in $(PACKAGES); do \
		if [ -f "$$pkg/Makefile" ]; then \
			idx=$$((idx + 1)); \
			done_n=$$((idx - 1)); \
			filled=$$((done_n * 20 / total)); \
			bar=""; b=0; \
			while [ "$$b" -lt 20 ]; do \
				if [ "$$b" -lt "$$filled" ]; then bar="$${bar}#"; else bar="$${bar}-"; fi; \
				b=$$((b + 1)); \
			done; \
			pct=$$((done_n * 100 / total)); \
			pkg_start=$$(date +%s); \
			printf '\n[%s] %d/%d (%d%%) Testing %s...\n' "$$bar" "$$idx" "$$total" "$$pct" "$$pkg"; \
			if $(MAKE) -C "$$pkg" test; then \
				elapsed=$$(( $$(date +%s) - pkg_start )); \
				filled=$$((idx * 20 / total)); \
				bar=""; b=0; \
				while [ "$$b" -lt 20 ]; do \
					if [ "$$b" -lt "$$filled" ]; then bar="$${bar}#"; else bar="$${bar}-"; fi; \
					b=$$((b + 1)); \
				done; \
				pct=$$((idx * 100 / total)); \
				printf '[%s] %d/%d (%d%%) OK %s (%ds)\n' "$$bar" "$$idx" "$$total" "$$pct" "$$pkg" "$$elapsed"; \
			else \
				elapsed=$$(( $$(date +%s) - pkg_start )); \
				printf '[%s] %d/%d FAILED %s (%ds)\n' "$$bar" "$$idx" "$$total" "$$pkg" "$$elapsed" >&2; \
				exit 1; \
			fi; \
		fi; \
	done; \
	suite_elapsed=$$(( $$(date +%s) - suite_start )); \
	printf '\n[####################] %d/%d (100%%) All %d packages passed (%ds).\n' "$$total" "$$total" "$$total" "$$suite_elapsed"

test-c:
	@printf 'Testing hlev C ABI...\n'
	$(MAKE) -C hlev test-c

clean:
	@total=0; \
	for pkg in $(PACKAGES); do \
		if [ -f "$$pkg/Makefile" ]; then total=$$((total + 1)); fi; \
	done; \
	idx=0; \
	for pkg in $(PACKAGES); do \
		if [ -f "$$pkg/Makefile" ]; then \
			idx=$$((idx + 1)); \
			printf '[%d/%d] Cleaning %s...\n' "$$idx" "$$total" "$$pkg"; \
			$(MAKE) -C "$$pkg" clean; \
		fi; \
	done

.PHONY: sig
sig:
	@mkdir -p build
	@printf '[1/2] Building gen_sig...\n'
	hlc tools/gen_sig.hln -o build/gen_sig
	@printf '[2/2] Generating hllibs.sig...\n'
	./build/gen_sig --root . --out hllibs.sig
