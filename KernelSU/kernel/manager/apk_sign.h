#ifndef __KSU_H_APK_V2_SIGN
#define __KSU_H_APK_V2_SIGN

#include <linux/types.h>

bool is_manager_apk(char *path);
bool ksu_is_manager_package(const char *pkg);
int ksu_get_pkg_from_apk_path(char *pkg, const char *apk);
int get_pkg_from_apk_dir_path(char *pkg, const char *path);

#endif
