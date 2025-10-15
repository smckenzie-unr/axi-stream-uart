#include "AXI_FW_Version.h"


p_fw_version_t map_fw_version(const void* restrict base_address_ptr)
{
    p_fw_version_t ret_ptr = (p_fw_version_t)base_address_ptr;
    return ret_ptr;
}
XStatus copy_fw_version(const void* restrict base_address_ptr, p_fw_version_t* restrict fw_version_struct_ptr)
{
    XStatus ret_status = XST_SUCCESS;
    const uint32_t* src = (const uint32_t*)base_address_ptr;
    uint32_t* dst = 0,
              end = 0;

    do
    {
        if(!src)
        {
            ret_status = XST_FAILURE;
            continue;
        }
        else
        {
            
            end = src + sizeof(uint32_t);
        }

        if(!fw_version_struct_ptr)
        {
            ret_status = XST_FAILURE;
            continue;
        }
        else
        {
            dst = (uint32_t*)fw_version_struct_ptr;
        }

        while(src != end)
        {
            *(dst ++) = *(src ++);
        }
    }
    while(1 == 0);

    return ret_status;
}