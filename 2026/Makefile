.PHONY: run input day test lint watch

export DAY DAYS PART DEBUG

run:
	@bash scripts/run.sh

input:
	@bash scripts/get-input.sh "$$DAY"

day:
	@test -n "$$DAY" || { echo "Usage: make day DAY=4" >&2; exit 1; }
	@npx --yes hygen@6 day new --day "$$DAY"
	@gleam format src test

test:
	@gleam test
	@bash test/run_test.sh
	@bash test/get_input_test.sh

lint:
	@gleam format --check src test
	@gleam run -m glinter

watch:
	@watchexec --restart --watch src --watch test --watch scripts \
		--watch gleam.toml --watch manifest.toml --shell=none -- make test
