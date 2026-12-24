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

LIBOGC_INC_FIXED := $(if $(LIBOGC_INC),$(LIBOGC_INC),$(DEVKITPRO)/libogc/include)
LIBOGC_LIB_FIXED := $(if $(LIBOGC_LIB),$(LIBOGC_LIB),$(DEVKITPRO)/libogc/lib/wii)

CFLAGS		:=	-g -O2 -Wall $(ARCH) $(MACHDEP) \
			-I$(CURDIR)/$(BUILD) \
			-I$(LIBOGC_INC_FIXED) \
			-DGEKKO -DHW_RVL
CXXFLAGS	:=	$(CFLAGS) -fno-rtti -fno-exceptions
LDFLAGS		:=	-g $(ARCH) $(MACHDEP) -L$(LIBOGC_LIB_FIXED) -Wl,-Map,$(notdir $@).map

LIBS		:=	-lwpad -lasnd -lfat -logc -lm

ifneq ($(BUILD),$(notdir $(CURDIR)))

export OUTPUT	:=	$(CURDIR)/$(TARGET)
export VPATH	:=	$(foreach dir,$(SOURCES),$(CURDIR)/$(dir)) \
			$(foreach dir,$(DATA),$(CURDIR)/$(dir))
export BUILDDIR	:=	$(CURDIR)/$(BUILD)

CFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
CPPFILES	:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
SFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.s)))
BINFILES	:=	$(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.*)))

export OFILES_BIN	:=	$(addsuffix .o,$(BINFILES))
export OFILES		:=	$(CPPFILES:.cpp=.o) $(CFILES:.c=.o) $(SFILES:.s=.o)

export INCLUDE	:=	$(foreach dir,$(INCLUDES),-I$(CURDIR)/$(dir)) \
			-I$(CURDIR)/$(BUILD) \
			-I$(LIBOGC_INC_FIXED)
export LIBPATHS	:=	-L$(LIBOGC_LIB_FIXED)

ifeq ($(strip $(CPPFILES)),)
	export LD	:=	$(CC)
else
	export LD	:=	$(CXX)
endif

export _VPATH_		:=	$(foreach dir,$(DATA),$(CURDIR)/$(dir))

.PHONY: all clean

all: $(OUTPUT).dol

$(OUTPUT).dol: $(OUTPUT).elf
$(OUTPUT).elf: $(OFILES) $(OFILES_BIN)

clean:
	@echo clean ...
	@rm -fr $(BUILD) $(OUTPUT).elf $(OUTPUT).dol $(OUTPUT).map

else

DEPENDS	:=	$(OFILES:.o=.d)

# Build data/*.raw -> build/*.raw.o using bin2o (or raw2c/bin2s)
$(BUILDDIR)/%.raw.o: $(CURDIR)/$(DATA)/%.raw
	@mkdir -p $(dir $@)
	@echo $(notdir $<)
	$(bin2o)

-include $(DEPENDS)

endif
