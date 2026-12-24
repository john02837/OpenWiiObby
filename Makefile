ifeq ($(strip $(DEVKITPPC)),)
$(error "Please set DEVKITPPC in your environment. export DEVKITPPC=<path to>/devkitPPC")
endif

include $(DEVKITPPC)/wii_rules

TARGET		:=	obby
BUILD		:=	build
SOURCES		:=	src
DATA		:=	data
INCLUDES	:=

ARCH		:=	-mrvl -mcpu=750 -meabi -mhard-float

CFLAGS		:=	-g -O2 -Wall $(ARCH) $(MACHDEP) -I$(CURDIR)/$(BUILD) -I$(DEVKITPRO)/libogc/include -DGEKKO -DHW_RVL
CXXFLAGS	:=	$(CFLAGS) -fno-rtti -fno-exceptions
LDFLAGS		:=	-g $(ARCH) $(MACHDEP) -L$(DEVKITPRO)/libogc/lib/wii -Wl,-Map,$(notdir $@).map
LIBS		:=	-lwpad -lasnd -lfat -logc -lm

export OUTPUT	:=	$(CURDIR)/$(TARGET)
export VPATH	:=	$(foreach dir,$(SOURCES),$(CURDIR)/$(dir)) $(foreach dir,$(DATA),$(CURDIR)/$(dir))
export BUILDDIR	:=	$(CURDIR)/$(BUILD)

CFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
BINFILES	:=	$(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.raw)))

export OFILES_BIN	:=	$(addsuffix .o,$(BINFILES))
export OFILES		:=	$(CFILES:.c=.o)
export INCLUDE		:=	-I$(CURDIR)/$(BUILD) -I$(DEVKITPRO)/libogc/include
export LIBPATHS		:=	-L$(DEVKITPRO)/libogc/lib/wii
export LD		:=	$(CC)

.PHONY: all clean

all: $(OUTPUT).dol

$(OUTPUT).dol: $(OUTPUT).elf
$(OUTPUT).elf: $(OFILES) $(OFILES_BIN)

clean:
	@rm -rf $(BUILD) $(OUTPUT).elf $(OUTPUT).dol $(OUTPUT).map

$(OFILES): $(OFILES_BIN)

%.raw.o: %.raw
	@mkdir -p $(BUILDDIR)
	@echo $(notdir $<)
	$(bin2o)
