#include <iostream>
#include <windows.h>

// 简化的相机测试程序，不依赖复杂的SDK
int main()
{
    std::cout << "=== 简化相机环境测试 ===" << std::endl;
    
    // 测试基本的C++编译环境
    std::cout << "1. C++编译环境: 正常" << std::endl;
    
    // 测试Windows API
    DWORD version = GetVersion();
    std::cout << "2. Windows API: 可用 (版本: " << (version & 0xFF) << "." << ((version >> 8) & 0xFF) << ")" << std::endl;
    
    // 检查Pylon库文件是否存在
    WIN32_FIND_DATAA findData;
    HANDLE hFind = FindFirstFileA("d:\\programme\\RemoteEye\\dependencies\\pylon\\lib\\x64\\*.lib", &findData);
    
    if (hFind != INVALID_HANDLE_VALUE) {
        std::cout << "3. Pylon库文件: 找到" << std::endl;
        std::cout << "   第一个库文件: " << findData.cFileName << std::endl;
        
        // 列出所有库文件
        int libCount = 1;
        while (FindNextFileA(hFind, &findData)) {
            libCount++;
        }
        std::cout << "   总共找到 " << libCount << " 个库文件" << std::endl;
        FindClose(hFind);
    } else {
        std::cout << "3. Pylon库文件: 未找到" << std::endl;
    }
    
    // 检查Pylon头文件是否存在
    hFind = FindFirstFileA("d:\\programme\\RemoteEye\\dependencies\\pylon\\include\\pylon\\*.h", &findData);
    
    if (hFind != INVALID_HANDLE_VALUE) {
        std::cout << "4. Pylon头文件: 找到" << std::endl;
        std::cout << "   第一个头文件: " << findData.cFileName << std::endl;
        FindClose(hFind);
    } else {
        std::cout << "4. Pylon头文件: 未找到" << std::endl;
    }
    
    std::cout << "\n=== 环境检查完成 ===" << std::endl;
    std::cout << "编译器环境配置成功！" << std::endl;
    std::cout << "下一步可以尝试编译完整的Pylon相机程序。" << std::endl;
    
    return 0;
}