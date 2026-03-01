HACKRFSDR ?= no
PLUTOSDR ?= no
PKG_CONFIG ?= pkg-config
UNAME_S := $(shell uname -s)
LDFLAGS ?=

DIALECT = -std=c11
CFLAGS += $(DIALECT) -Og -g -W -Wall -D_GNU_SOURCE
CPPFLAGS += $(shell $(PKG_CONFIG) --cflags libcurl zlib 2>/dev/null)
LIBS = -lm -lpthread
LIBS += $(shell $(PKG_CONFIG) --libs libcurl zlib 2>/dev/null || echo "-lcurl -lz")

ifeq ($(UNAME_S),Darwin)
    CPPFLAGS += $(shell $(PKG_CONFIG) --cflags ncursesw 2>/dev/null)
    LIBS += $(shell $(PKG_CONFIG) --libs panelw ncursesw 2>/dev/null || echo "-lpanel -lncurses")

    ARGP_PREFIX ?= $(shell brew --prefix argp-standalone 2>/dev/null)
    ifneq ($(ARGP_PREFIX),)
        CPPFLAGS += -I$(ARGP_PREFIX)/include
        LDFLAGS += -L$(ARGP_PREFIX)/lib
    endif
    LIBS += -largp
else
    LIBS += -lpanel -lncurses
endif

SDR_OBJ = sdr_iqfile.o

ifeq ($(HACKRFSDR), yes)
    SDR_OBJ += sdr_hackrf.o
    CPPFLAGS += -DENABLE_HACKRFSDR
    CFLAGS += $(shell $(PKG_CONFIG) --cflags libhackrf)
    LIBS_SDR += $(shell $(PKG_CONFIG) --libs libhackrf)
endif

ifeq ($(PLUTOSDR), yes)
    SDR_OBJ += sdr_pluto.o
    CPPFLAGS += -DENABLE_PLUTOSDR
    CFLAGS += $(shell $(PKG_CONFIG) --cflags libiio libad9361)
    LIBS_SDR += $(shell $(PKG_CONFIG) --libs libiio libad9361)
endif

all: gps-sim
	
%.o: %.c *.h
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

gps-sim: fifo.o almanac.o gps.o gui.o sdr.o gps-sim.o $(SDR_OBJ) $(COMPAT)
	$(CC) -g -o $@ $^ $(LDFLAGS) $(LIBS) $(LIBS_SDR)

clean:
	rm -f *.o  gps-sim
