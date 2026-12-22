DEBUG = 0
FINALPACKAGE = 1

ARCHS = arm64 arm64e

# Share the SDK and deployment targets with the PreferenceBundle.
include TKFiveGLogoBuild.mk
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TKFiveGLogo
TKFiveGLogo_FILES = $(wildcard Hooks/*.xm Sources/*.m)
TKFiveGLogo_CFLAGS = -fobjc-arc -I./Headers -I./Sources
TKFiveGLogo_FRAMEWORKS = UIKit Foundation CoreFoundation
TKFiveGLogo_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk


