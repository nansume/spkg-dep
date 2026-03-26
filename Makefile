BINDIR ?= $(PREFIX)/bin
SBINDIR ?= $(PREFIX)/sbin
CONFDIR ?= $(PREFIX)/etc

install:
	install -Dvm 755 *.sh -t $(DESTDIR)$(SBINDIR)/
	install -Dvm 755 scripts/check-pkg.sh -t $(DESTDIR)$(BINDIR)/
	install -Dvm 755 scripts/*.sh -t $(DESTDIR)$(SBINDIR)/
	ln -s pkg-is $(DESTDIR)$(SBINDIR)/pkg-pathname
	install -Dvm 755 spkg.rc $(DESTDIR)$(CONFDIR)/init.d/spkg
	#install -Dvm 644 spkg.confd $(DESTDIR)$(CONFDIR)/conf.d/spkg
	install -Dvm 644 config/pkgs.db $(DESTDIR)/var/db/pkgs.db
	install -Dvm 644 config/spkg.conf $(DESTDIR)/etc/lst.d/spkg_x32.lst
	install -Dvm 644 config/world.db $(DESTDIR)/var/db/spkg/world
