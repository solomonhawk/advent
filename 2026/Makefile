.PHONY: run input test watch

export DAY DAYS PART

run:
	@bash scripts/run.sh

input:
	@bash scripts/get-input.sh "$$DAY"

test:
	@gleam test
	@bash test/run_test.sh
	@bash test/get_input_test.sh

watch:
	@watchexec --restart --watch src --watch test --watch scripts \
		--watch gleam.toml --watch manifest.toml --shell=none -- make test
