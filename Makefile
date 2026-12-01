ifneq ($(KBUILD_EXTMOD),)
obj-m += saa7134.o
saa7134-y := saa7134-cards.o saa7134-core.o saa7134-i2c.o saa7134-ts.o \
             saa7134-tvaudio.o saa7134-vbi.o saa7134-video.o saa7134-input.o
ccflags-y += -I$(KBUILD_EXTMOD)/inc/tuners -I$(KBUILD_EXTMOD)/inc/dvb-frontends -I$(KBUILD_EXTMOD)/inc/i2c
else
KVER ?= $(shell uname -r)
all:
	$(MAKE) -C /lib/modules/$(KVER)/build M=$(CURDIR) modules
clean:
	$(MAKE) -C /lib/modules/$(KVER)/build M=$(CURDIR) clean
endif