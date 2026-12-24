.PHONY: check
check:
	nix fmt -- --ci
	python3 scripts/lint.py
	python3 scripts/gen_holidays.py --check
	python3 scripts/gen_read_as.py --check
	lake build --wfail Ritsuryo Experiments ritsuryo tax-cliffs tests basis-report
	leankeel --output text source check-source --config leankeel.toml --paths Ritsuryo Ritsuryo.lean BasisReport.lean Main.lean TaxCliffs.lean Tests TestMain.lean
	lake test
	python3 scripts/test_cli.py .lake/build/bin/ritsuryo
	python3 scripts/test_tax_cliffs.py .lake/build/bin/tax-cliffs
	lake exe basis-report --check
	lake exe basis-report | diff -u docs/basis.md -

.PHONY: audit
audit:
	lake -d audit build

.PHONY: fmt
fmt:
	nix fmt

.PHONY: basis
basis:
	lake build basis-report
	lake exe basis-report > docs/basis.md

.PHONY: holidays
holidays:
	python3 scripts/gen_holidays.py

.PHONY: fetch-holidays
fetch-holidays:
	python3 scripts/gen_holidays.py --fetch

.PHONY: build
build:
	lake build ritsuryo
