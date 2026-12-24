ifeq ($(strip $(DEVKITPPC)),)
$(error "Please set DEVKITPPC in your environment. export DEVKITPPC=<path to>/devkitPPC")
endif

include $(DEVKITPPC)/wii_rules

TARGET		:=	obby
BUILD		:=	build
SOURCES		:=	src
DATA		:=	data

ARCH		:=	-mrvl -mcpu=750 -meabi -mhard-float

LIBOGC_INC_FIXED := $(if $(LIBOGC_INC),$(LIBOGC_INC),$(DEVKITPRO)/libogc/include)
LIBOGC_LIB_FIXED := $(if $(LIBOGC_LIB),$(LIBOGC_LIB),$(DEVKITPRO)/libogc/lib/wii)

CFLAGS		:=	-g -O2 -Wall $(ARCH) $(MACHDEP) -I$(CURDIR)/$(BUILD) -I$(LIBOGC_INC_FIXED) -DGEKKO -DHW_RVL
CXXFLAGS	:=	$(CFLAGS) -fno-rtti -fno-exceptions
LDFLAGS		:=	-g $(ARCH) $(MACHDEP) -L$(LIBOGC_LIB_FIXED) -Wl,-Map,$(CURDIR)/$(TARGET).map
LIBS		:=	-lwiiuse -lbte -lasnd -lfat -logc -lm

OUTPUT		:=	$(CURDIR)/$(TARGET)
BUILDDIR	:=	$(CURDIR)/$(BUILD)

CFILES		:=	$(notdir $(wildcard $(SOURCES)/*.c))
BINFILES	:=	$(notdir $(wildcard $(DATA)/*.raw))

HEADERS_BIN	:=	$(patsubst %.raw,$(BUILDDIR)/%_raw.h,$(BINFILES))
OFILES_BIN	:=	$(patsubst %.raw,$(BUILDDIR)/%_raw.o,$(BINFILES))
OFILES		:=	$(patsubst %.c,$(BUILDDIR)/%.o,$(CFILES))

export INCLUDE	:=	-I$(BUILDDIR) -I$(LIBOGC_INC_FIXED)
export LIBPATHS	:=	-L$(LIBOGC_LIB_FIXED)
export LD		:=	$(CC)

.PHONY: all clean

all: $(OUTPUT).dol

$(OUTPUT).dol: $(OUTPUT).elf
	@elf2dol $< $@

$(OUTPUT).elf: $(OFILES) $(OFILES_BIN)
	@echo "Linking $@"
	@$(CC) $(OFILES) $(OFILES_BIN) $(LDFLAGS) $(LIBS) -o $@

$(BUILDDIR)/%.o: $(CURDIR)/$(SOURCES)/%.c $(HEADERS_BIN)
	@mkdir -p $(BUILDDIR)
	@echo "Compiling $(notdir $<)"
	@$(CC) $(CFLAGS) -c $< -o $@

$(BUILDDIR)/%_raw.h $(BUILDDIR)/%_raw.s: $(CURDIR)/$(DATA)/%.raw
	@mkdir -p $(BUILDDIR)
	@echo "Converting $(notdir $<)"
	@bin2s -a 32 -H $(BUILDDIR)/$*_raw.h $< > $(BUILDDIR)/$*_raw.s

$(BUILDDIR)/%_raw.o: $(BUILDDIR)/%_raw.s
	@echo "Assembling $(notdir $<)"
	@$(CC) $(ARCH) -c $< -o $@

clean:
	@rm -rf $(BUILDDIR) $(OUTPUT).elf $(OUTPUT).dol $(OUTPUT).map
