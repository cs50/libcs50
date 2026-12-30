VERSION := 11.0.6
MAJOR_VERSION := $(shell echo $(VERSION) | cut -d'.' -f1)

# installation directory (/usr/local by default)
DESTDIR ?= /usr/local
MANDIR ?= share/man/man3

SRC := src/cs50.c
INCLUDE := src/cs50.h
MANS := $(patsubst docs/%,build/man/%.gz,$(wildcard docs/*.3))
TEST_SOURCES := $(wildcard tests/*.c)
TEST_PROGRAMS := $(patsubst tests/%.c,build/tests/%,$(TEST_SOURCES))

# Added to any CFLAGS in the environment
CFLAGS += -Wall -Wextra -pedantic -std=c11
BASENAME=libcs50
LIB_STATIC=$(BASENAME).a
LIB_OBJ=$(BASENAME).o

OS := $(shell uname)

# Linux
ifeq ($(OS),Linux)
	LIB_BASE := $(BASENAME).so
	LIB_MAJOR := $(BASENAME).so.$(MAJOR_VERSION)
	LIB_VERSION := $(BASENAME).so.$(VERSION)
	LINKER_FLAGS := -Wl,-soname,$(LIB_MAJOR)
# Mac
else ifeq ($(OS),Darwin)
	LIB_BASE := $(BASENAME).dylib
	LIB_MAJOR := $(BASENAME)-$(MAJOR_VERSION).dylib
	LIB_VERSION := $(BASENAME)-$(VERSION).dylib
	# Programs look for the library at this path when they start. The library must be
	# rebuilt if DESTDIR changes, and the shell expands any ~ as it does when installing.
	LINKER_FLAGS := -Wl,-install_name,"$(abspath $(shell echo $(DESTDIR)))/lib/$(LIB_VERSION)"
endif

LIBS := $(addprefix build/lib/, $(LIB_BASE) $(LIB_MAJOR) $(LIB_VERSION))

.PHONY: all
all: supported $(LIBS) $(MANS)

# Stop on other systems, where there would be no library to build
.PHONY: supported
supported:
ifndef LIB_VERSION
	$(error libcs50 can only be built on Linux and macOS, not $(or $(OS),this system). For Windows, see README.md)
endif

$(LIBS): $(SRC) $(INCLUDE) Makefile
	$(CC) $(CFLAGS) -fPIC -shared $(LINKER_FLAGS) $(LDFLAGS) -o $(LIB_VERSION) $(SRC)
	$(CC) $(CFLAGS) -c -o $(LIB_OBJ) $(SRC)
	ar rcs $(LIB_STATIC) $(LIB_OBJ)
	chmod 644 $(LIB_STATIC)
	rm -f $(LIB_OBJ)
	ln -sf $(LIB_VERSION) $(LIB_BASE)
	mkdir -p $(addprefix build/, include lib src)
	install -m 644 $(SRC) build/src
	install -m 644 $(INCLUDE) build/include
	mv $(LIB_VERSION) $(LIB_BASE) $(LIB_STATIC) build/lib

build/lib/$(LIB_BASE): build/lib/$(LIB_MAJOR)

build/lib/$(LIB_MAJOR): build/lib/$(LIB_VERSION)

# Don't keep a page that couldn't be compressed
.DELETE_ON_ERROR:

build/man/%.gz: docs/%
	mkdir -p build/man
	gzip -9 -n -c $< > $@

# Compile the interactive example programs in tests/.
.PHONY: test
test: $(TEST_PROGRAMS)

build/tests/%: tests/%.c $(SRC) $(INCLUDE) Makefile
	mkdir -p build/tests
	$(CC) $(CFLAGS) $(LDFLAGS) -Isrc -o $@ $< $(SRC)

# Check what the functions print and return, including when they ask again. On arm64, as on
# newer Macs, this can't tell if a va_list is used twice, so CI runs it on amd64 as well.
# The output is compared even after a crash, to show which function was running.
.PHONY: check
check: build/tests/check
	build/tests/check < tests/check.in > build/tests/check.out; status=$$?; \
	diff -u tests/check.out build/tests/check.out && exit $$status

.PHONY: install
install: all
	umask 022 && mkdir -p $(addprefix $(DESTDIR)/, src lib include $(MANDIR))
	install -m 644 build/$(SRC) $(DESTDIR)/src
	install -m 644 build/include/$(notdir $(INCLUDE)) $(DESTDIR)/include
	install -m 644 build/lib/$(LIB_STATIC) $(DESTDIR)/lib
	install -m 755 build/lib/$(LIB_VERSION) $(DESTDIR)/lib
	umask 022 && ln -sf $(LIB_VERSION) $(DESTDIR)/lib/$(LIB_BASE)
	install -m 644 $(MANS) $(DESTDIR)/$(MANDIR)

# ldconfig needs root, so also create the link that it would
ifeq ($(OS),Linux)
	ln -sf $(LIB_VERSION) $(DESTDIR)/lib/$(LIB_MAJOR)
	@PATH="$$PATH:/usr/sbin:/sbin" ldconfig $(DESTDIR)/lib || echo "Could not run ldconfig, which needs root. Set LD_LIBRARY_PATH instead, as README.md explains."
endif

.PHONY: clean
clean:
	rm -rf build

.PHONY: deb
deb: $(LIBS) $(MANS)
	rm -rf build/deb

	# temporary fpm source
	mkdir -p build/deb/$(BASENAME)/usr
	cp -r $(addprefix build/, include lib src) build/deb/$(BASENAME)/usr
	mkdir -p build/deb/$(BASENAME)/usr/share/man/man3
	chmod 755 build/deb/$(BASENAME)/usr/share/man/man3
	cp -r $(MANS) build/deb/$(BASENAME)/usr/share/man/man3
	chmod 644 build/deb/$(BASENAME)/usr/share/man/man3/*
	fpm \
	    --after-install postinst \
	    --after-remove postrm \
	    --category libs \
	    --chdir build/deb/$(BASENAME) \
	    --conflicts lib50-c \
	    --conflicts $(BASENAME) \
	    --conflicts library50-c \
		--deb-no-default-config-files \
	    --deb-priority optional \
	    --description "CS50 library for C" \
	    --input-type dir \
	    --license "GPL-3.0" \
	    --maintainer "CS50 <sysadmins@cs50.harvard.edu>" \
	    --name $(BASENAME) \
	    --output-type deb \
	    --package build/deb \
	    --provides lib50-c \
	    --provides $(BASENAME) \
	    --provides library50-c \
	    --replaces lib50-c \
	    --replaces $(BASENAME) \
	    --replaces library50-c \
	    --url https://github.com/cs50/libcs50 \
	    --vendor CS50 \
	    --version $(VERSION) \
	    .

	rm -rf build/deb/$(BASENAME)

rpm: $(LIBS) $(MANS)
	rm -rf build/rpm

	# Temporary fpm source
	mkdir -p build/rpm/$(BASENAME)/usr
	cp -r $(addprefix build/, include lib src) build/rpm/$(BASENAME)/usr
	mkdir -p build/rpm/$(BASENAME)/usr/share/man/man3
	cp -r $(MANS) build/rpm/$(BASENAME)/usr/share/man/man3
	fpm \
	    --after-install post \
	    --after-remove postun \
	    --category libs \
	    --chdir build/rpm/$(BASENAME) \
	    --description "CS50 library for C" \
	    --input-type dir \
	    --license "GPL-3.0" \
	    --maintainer "CS50 <sysadmins@cs50.harvard.edu>" \
	    --name $(BASENAME) \
	    --output-type rpm \
	    --package build/rpm \
	    --provides $(BASENAME) \
	    --url https://github.com/cs50/libcs50 \
	    --vendor CS50 \
	    --version $(VERSION) \
	    .

	rm -rf build/rpm/$(BASENAME)

# Used by .travis.yml
.PHONY: version
version:
	@echo $(VERSION)

.PHONY: uninstall
uninstall:
	rm -f $(DESTDIR)/include/cs50.h
	rm -rf $(DESTDIR)/src/cs50.c
	rm -f $(addprefix $(DESTDIR)/lib/, $(LIB_BASE) $(LIB_MAJOR) $(LIB_VERSION) $(LIB_STATIC))
	rm -f $(addprefix $(DESTDIR)/$(MANDIR)/, $(notdir $(MANS)))
