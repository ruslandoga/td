ifeq ($(strip $(MIX_APP_PATH)),)
$(error MIX_APP_PATH is required. Run mix compile to build TD)
endif

KERNEL_NAME := $(shell uname -s)
PRIV := $(MIX_APP_PATH)/priv
BUILD := $(MIX_APP_PATH)/obj
LIB := $(PRIV)/td_nif.so
ARCHIVE := $(PRIV)/td_nif.a
OBJ := $(BUILD)/td_nif.o
STATIC_OBJ := $(BUILD)/td_nif_static.o

CPPFLAGS += -I"$(ERTS_INCLUDE_DIR)"
CFLAGS += -std=c11 -fPIC -Wall -Wextra -Wno-unused-parameter

ifneq ($(DEBUG),)
	CFLAGS += -g
else
	CFLAGS += -DNDEBUG -O2
endif

ifeq ($(KERNEL_NAME),Darwin)
ifndef TDLIB_PREFIX
	TDLIB_PREFIX := $(shell brew --prefix tdlib 2>/dev/null)
endif
	LDFLAGS += -dynamiclib -undefined dynamic_lookup
else
	CFLAGS += -fvisibility=hidden
	LDFLAGS += -shared
endif

ifneq ($(TDLIB_PREFIX),)
	CPPFLAGS += -I"$(TDLIB_PREFIX)/include"
	LDFLAGS += -L"$(TDLIB_PREFIX)/lib" -Wl,-rpath,"$(TDLIB_PREFIX)/lib"
endif

.PHONY: all clean
ifeq ($(STATIC_ERLANG_NIF),)
all: $(LIB)
else
all: $(ARCHIVE)
endif

$(STATIC_OBJ): CPPFLAGS += -DSTATIC_ERLANG_NIF_LIBNAME=td_nif
$(OBJ) $(STATIC_OBJ): c_src/td_nif.c Makefile | $(BUILD)
	@echo " CC $(notdir $@)"
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(LIB): $(OBJ) | $(PRIV)
	@echo " LD $(notdir $@)"
	$(CC) -o $@ $^ $(LDFLAGS) -ltdjson

$(ARCHIVE): $(STATIC_OBJ) | $(PRIV)
	@echo " AR $(notdir $@)"
	$(RM) $@
	$(AR) rcs $@ $^

$(PRIV) $(BUILD):
	mkdir -p $@

clean:
	$(RM) $(LIB) $(ARCHIVE) $(OBJ) $(STATIC_OBJ)

ifndef V
.SILENT:
endif
