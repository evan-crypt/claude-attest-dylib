TARGET := iphone:clang:latest:15.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := ClaudeLCFix
ClaudeLCFix_FILES := Tweak.m
ClaudeLCFix_CFLAGS := -fobjc-arc
ClaudeLCFix_FRAMEWORKS := Foundation

include $(THEOS)/makefiles/tweak.mk
