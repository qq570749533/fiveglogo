DEBUG = 0
FINALPACKAGE = 1

TARGET = iphone:clang:16.5:15.0
ARCHS = arm64e

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TKFiveGLogo
TKFiveGLogo_FILES = $(wildcard Sources/*.m)
TKFiveGLogo_CFLAGS = -fobjc-arc -Os -fno-stack-protector -Wno-deprecated-declarations -Wno-nullability-completeness
TKFiveGLogo_LDFLAGS = -Wl,-dead_strip
TKFiveGLogo_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

# control 里已写死 Architecture，这里保证被 theos 重写后仍是 iphoneos-arm64e
before-package::
	@if [ -f "$(THEOS_STAGING_DIR)/DEBIAN/control" ]; then \
		sed -i.bak 's/^Architecture:.*/Architecture: iphoneos-arm64e/' "$(THEOS_STAGING_DIR)/DEBIAN/control"; \
		rm -f "$(THEOS_STAGING_DIR)/DEBIAN/control.bak"; \
	fi
