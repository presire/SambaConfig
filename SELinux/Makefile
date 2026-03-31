# SELinux policy module build for SambaConfig
#
# Usage:
#   make          - Build sambaconfig.pp (policy package)
#   make check    - Validate .te file syntax (compile check only)
#   make clean    - Remove generated files
#   make install  - Install policy module (requires root)
#
# Prerequisites:
#   checkmodule, semodule_package (selinux-policy-devel or policycoreutils-devel)

MODULE_NAME := sambaconfig
TE_FILE     := $(MODULE_NAME).te
FC_FILE     := $(MODULE_NAME).fc
IF_FILE     := $(MODULE_NAME).if
MOD_FILE    := $(MODULE_NAME).mod
PP_FILE     := $(MODULE_NAME).pp

CHECKMODULE     := checkmodule
SEMODULE_PKG    := semodule_package
SEMODULE        := semodule

# checkmodule flags
#   -M  : build as loadable module (not base)
#   -m  : MLS/MCS policy
CM_FLAGS := -M -m

.PHONY: all check clean install uninstall

all: $(PP_FILE)

# Build .mod (compiled module) from .te
$(MOD_FILE): $(TE_FILE)
	$(CHECKMODULE) $(CM_FLAGS) -o $@ $<

# Build .pp (policy package) from .mod and .fc
$(PP_FILE): $(MOD_FILE) $(FC_FILE)
	$(SEMODULE_PKG) -o $@ -m $(MOD_FILE) -f $(FC_FILE)

# Syntax check only - compile .te and discard output
check: $(TE_FILE)
	$(CHECKMODULE) $(CM_FLAGS) -o $(MOD_FILE) $<
	@$(RM) $(MOD_FILE)
	@echo "$(TE_FILE): syntax OK"

clean:
	$(RM) $(MOD_FILE) $(PP_FILE)

install: $(PP_FILE)
	$(SEMODULE) -i $(PP_FILE)

uninstall:
	$(SEMODULE) -r $(MODULE_NAME)
