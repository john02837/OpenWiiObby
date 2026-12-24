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

CFLAGS		:=	-g -O2 -Wall $(ARCH) $(MACHDEP) $(INCLUDE) -DGEKKO -DHW_RVL
CXXFLAGS	:=	$(CFLAGS) -fno-rtti -fno-exceptions
LDFLAGS		:=	-g $(ARCH) $(MACHDEP) -Wl,-Map,$(notdir $@).map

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
			-I$(LIBOGC_INC) \
			-I$(DEVKITPRO)/libogc/include

export LIBPATHS	:=	-L$(LIBOGC_LIB) -L$(DEVKITPRO)/libogc/lib/wii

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

%.raw.o: %.raw
	@echo $(notdir $<)
	$(bin2o)

-include $(DEPENDS)

endif
