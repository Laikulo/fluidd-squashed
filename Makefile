FLUIDD_VERSION:=$(file < upstream-ref)
OUTPUT_BASE:=fluidd-$(FLUIDD_VERSION)

TYPES := stock prefix

SQUASHES = $(foreach s,$(TYPES),$(OUTPUT_BASE)-$s.sfs)

PODMAN=podman
MKSQUASHFS=mksquashfs
SQFS2TAR=sqfs2tar
GIT=git

ifneq ("$(wildcard /sys/fs/selinux)","")
	PODMAN_OUTVOL_MODE:=rw,z
else
	PODMAN_OUTVOL_MODE:=rw
endif

all: $(SQUASHES) $(OUTPUT_BASE).sfs

$(OUTPUT_BASE).sfs: dist/index.html src.timestamp
	$(MKSQUASHFS) dist $@ \
		-reproducible \
		-all-time $(file < src.timestamp) \
		-mkfs-time $(file < src.timestamp) \
		-all-root \
		-action 'chmod(ugo=rX)@true' \
		-noappend

$(OUTPUT_BASE)-%.sfs: $(OUTPUT_BASE).sfs
	ln -s $< $@


%.container: %.container.d/Containerfile
	$(PODMAN) build $*.container.d --iidfile=$@

htdocs.container: $(OUTPUT_BASE).sfs
	$(SQFS2TAR) $< | podman import - -m "Import fluidd $(FLUIDD_VERSION)" > $@

dist/index.html: workspace.container src/.git/HEAD src.timestamp
	[ -d dist ] || mkdir dist
	$(PODMAN) run --rm \
		-v $(CURDIR)/src:/mnt/src:O \
		-v $(CURDIR)/cache/pnpm-store:/mnt/pnpm-store:$(PODMAN_OUTVOL_MODE) -e PNPM_CONFIG_STORE_DIR=/mnt/pnpm-store \
		-v $(CURDIR)/dist:/mnt/dist:$(PODMAN_OUTVOL_MODE) -w /mnt/src \
		-u node --userns keep-id:uid=1000 \
		-e SOURCE_DATE_EPOCH=$(file < src.timestamp) \
		$(file < workspace.container) sh -c \
		'ln -sTf /mnt/dist /mnt/src/dist && pnpm ci && pnpm run build'

src.timestamp: src/.git/HEAD
	$(GIT) --git-dir src/.git --work-tree src show --no-patch --format=%ct HEAD > $@


src/.git/HEAD: upstream-ref
	test -d src/.git && rm -rf src/ || true
	$(GIT) clone --filter=blob:none https://github.com/fluidd-core/fluidd.git -b $(FLUIDD_VERSION) src

clean:
	rm -f $(SQUASHES) $(OUTPUT_BASE).sfs src.timestamp workspace.container
	rm -rf dist

distclean: clean
	rm -rf cache/pnpm-store/v*
