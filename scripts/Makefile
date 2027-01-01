.PHONY: sim formal ooc build ila single clean

ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)

sim:
	powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/scripts/run_sim.ps1"

formal:
	powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/scripts/run_formal.ps1"

ooc:
	powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/scripts/run_ooc.ps1"

build:
	powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/scripts/run_build.ps1"

ila:
	powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/scripts/run_build_ila.ps1"

single:
	python "$(ROOT)/scripts/make_clean.py"

clean:
	powershell -NoProfile -ExecutionPolicy Bypass -Command "Remove-Item -Recurse -Force '$(ROOT)/sim' -ErrorAction SilentlyContinue"
