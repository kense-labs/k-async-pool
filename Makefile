.PHONY: verify
verify:
	k audit
	k check --offline --locked
	k test --build --offline --locked --require-tests tests/e2e.k
	python3 verification/check_overcommit.py
	k verify
