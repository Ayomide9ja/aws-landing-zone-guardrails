# Author: Ayomide Olaniran Timothy (@Ayomide9ja)
.PHONY: fmt validate lint policies test check

fmt:
	terraform fmt -recursive

validate:
	terraform init -backend=false
	terraform validate

lint:
	tflint --recursive

policies:
	python3 scripts/validate_policies.py modules/scps/policies

test:
	python3 -m pytest tests -q

check: fmt validate policies test
