#! /bin/make -f

# GNUmakefile for MacOS, Wx 3.2

.PHONY :: chordpro wxchordpro

ROOT   := ../..
COMMON := ../common
BASE   := ../linux
SCRIPT := ${ROOT}/script
DEST   := build
VERSION := $(shell perl ../../lib/ChordPro/Version.pm)
TARGET := wxchordpro
PP     := perl ./pp.pl
# Check if we build on Intel or ARM
ARCH   := $(shell uname -m)
WEBP   := 0

default : dmg

# PAR Packer.

chordpro : chordpro.pp ${COMMON}/chordpro.pp ChordPro_Bundle.pm
	${PP} --output=chordpro @chordpro.pp ${SCRIPT}/chordpro.pl

ChordPro_Bundle.pm : ${COMMON}/make_bundle.pl
	perl $< --output $@

wxchordpro : chordpro.pp ${COMMON}/chordpro.pp ${COMMON}/wxchordpro.pp ChordPro_Bundle.pm
ifeq (${WEBP},0)
	perl libtool.pl --pp=wxchordpro.pp
else
	perl libtool.pl --needwebp --pp=wxchordpro.pp
endif
	${PP} --output=wxchordpro @wxchordpro.pp ${SCRIPT}/wxchordpro.pl

clean ::
	rm -f *.pp.deps *~ chordpro wxchordpro

# Portable Perl Launcher

PERLLIB := $(shell perl -MConfig -E 'say $$Config{archlib}')
PERLSO  := $(shell perl -MConfig -E 'say $$Config{libperl}')

.PHONY :: ppl
ppl :: clean ${TARGET} unpack copy_coredll loaders

.PHONY :: unpack
unpack :
	perl ../pp2ppl.pl --dest=${DEST} ${TARGET} --quiet
	cp -p "${ROOT}/script/chordpro.pl" "${DEST}/script/chordpro.pl" 
	cp -p "${ROOT}/lib/ChordPro/Config.pm" "${DEST}/lib/ChordPro/Config.pm" 
	mv "${DEST}/res" "${DEST}/lib/ChordPro/"
	rm -f "${DEST}/script/main.pl"

# Copy core DLLs.
# We assume that the target system has the primary ddls like -ldl, -lc, ...
copy_coredll :
	cp -pL ${PERLLIB}/CORE/libperl.dylib ${DEST}/${PERLSO}
	install_name_tool -id  @executable_path/${PERLSO} ${DEST}/${PERLSO}

PREFIX := '"script/"'
CCOPTS := $(shell perl -MExtUtils::Embed -e ccopts) -DSCRIPTPREFIX=${PREFIX}
LDOPTS := ${DEST}/${PERLSO} -lpthread
# ? LDOPTS := ${DEST}/${PERLSO} -lpthread -Xlinker -rpath -Xlinker .

ifeq (${TARGET},wxchordpro)
WXCLIB := $(shell perl -MAlien::wxWidgets -E 'say Alien::wxWidgets->prefix')
WXCNFG := ${WXCLIB}/bin/wx-config
endif

LOADERS := "${DEST}/chordpro"
ifeq (${TARGET},wxchordpro)
LOADERS += "${DEST}/wxchordpro" "${DEST}/dndhandler"
endif

.PHONY :: loaders
loaders : ${LOADERS}

# For testing...
.PHONY :: _loaders
_loaders : "${DEST}/chordpro"
	cp "${DEST}/chordpro" "${DEST}/perl"

"${DEST}/dndhandler" : dndhandler.swift
	swiftc dndhandler.swift -target ${ARCH}-apple-macos10.15 -o "${DEST}/dndhandler"

"${DEST}/wxchordpro" : ${BASE}/ppl.c
	${CC} -DMACOS ${CCOPTS} -o "${DEST}/wxchordpro" -L${DEST} ${LDOPTS} ${BASE}/ppl.c

"${DEST}/chordpro" : ${BASE}/ppl.c
	${CC} -DMACOS ${CCOPTS} -o "${DEST}/chordpro" -L${DEST} ${LDOPTS} ${BASE}/ppl.c

clean ::
	rm -fr ${DEST}

APPDIR := ChordPro.app

# http://www.mactipsandtricks.com/website/articles/Wiley_HT_appBundles2.lasso

app : ppl app1

app1 :
	rm -fr ${APPDIR} || rm -fr ${APPDIR}
	cp -a "${DEST}/" "${APPDIR}/"
	mkdir -p "${APPDIR}/Contents/MacOS"
	mkdir -p "${APPDIR}/Contents/Resources/cli"
	cp PkgInfo Info.plist "${APPDIR}/Contents"
	perl vfix.pl "${APPDIR}/Contents/Info.plist"
	cp *.icns "${APPDIR}/Contents/Resources"
	cd "${APPDIR}"; mv script lib Contents/MacOS
	cd "${APPDIR}"; mv lib*.dylib Contents/MacOS
	cd "${APPDIR}"; rm -f MANIFEST META.yml
	cd "${APPDIR}"; mv chordpro Contents/MacOS
ifeq (${TARGET},wxchordpro)
	cd "${APPDIR}"; mv wxchordpro dndhandler Contents/MacOS
	perl ./reloc.pl ${APPDIR}/Contents/MacOS/lib*.dylib
	perl ./reloc.pl ${APPDIR}/Contents/MacOS/lib/auto/Wx/*.bundle
	perl ./reloc.pl ${APPDIR}/Contents/MacOS/lib/auto/Wx/*/*.bundle
	cd "${APPDIR}"; ln -s ../../MacOS/chordpro Contents/Resources/cli/chordpro
ifeq (${ARCH},arm64)
	find  "${APPDIR}/Contents/" -name '*.dylib' -type f | while read bundle; do codesign --force -s - "$$bundle"; done
	find  "${APPDIR}/Contents/" -name '*.bundle' -type f | while read bundle; do codesign --force -s - "$$bundle"; done
	codesign --force --deep -s - ${APPDIR}
endif
else
	cd "${APPDIR}"; cp chordpro dndhandler
	cd "${APPDIR}"; mv chordpro dndhandler Contents/MacOS
endif

dmg : app dmg1

ifeq (${TARGET},wxchordpro)
VOLTYPE := 
VOLPFX  := 
else
VOLPFX  := -CLI
VOLTYPE := -${VOLPFX}
endif

ifeq (${ARCH},x86_64)
ARCHTYPE := Intel
DMGNAME := ChordPro${VOLTYPE}-${VERSION}-macOS-INTEL.dmg
else
ARCHTYPE := Apple Silicon
DMGNAME := ChordPro${VOLTYPE}-${VERSION}-macOS-ARM.dmg
endif

dmg1 :
	rm -f ${DMGNAME}
	bash ./create-dmg.sh \
		--volname "ChordPro ${VOLPFX} (${ARCHTYPE})" \
		--volicon chordpro-dmg.icns \
		--window-pos 200 120 \
		--window-size 680 440 \
		--icon-size 64 \
		--icon "${APPDIR}" 540 125 \
		--hide-extension "${APPDIR}" \
		--add-file "READ ME FIRST.html" README.html  540 250 \
		--hide-extension "READ ME FIRST.html" \
		--background "${ROOT}/lib/ChordPro/res/icons/chordpro-bg.png" \
		--no-internet-enable \
		"${DMGNAME}" "${APPDIR}"

clean ::
	rm -fr ${APPDIR}

realclean :: clean
	rm -f "${DMGNAME}"
