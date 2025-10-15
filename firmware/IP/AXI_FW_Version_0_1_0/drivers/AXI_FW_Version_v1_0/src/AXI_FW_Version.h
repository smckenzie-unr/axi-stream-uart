
#ifndef AXI_FW_VERSION_H
#define AXI_FW_VERSION_H

#include "xil_types.h"
#include "xstatus.h"

typedef struct __FW_VERSION_STRUCT__
{
    uint32_t major,
             minor,
             patch,
             build_date;
}fw_version_t, *p_fw_version_t;

p_fw_version_t map_fw_version(const void* restrict base_address_ptr);
XStatus copy_fw_version(const void* restrict base_address_ptr, p_fw_version_t* restrict fw_version_struct_ptr);

#endif // AXI_FW_VERSION_H
