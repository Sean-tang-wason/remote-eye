/*
 * 简化版图像转换示例程序
 * 演示如何使用OpenCV将彩色图像转换为灰度图像
 * 不依赖BaslerCamera类，可以独立编译运行
 */

#include <opencv2/opencv.hpp>
#include <iostream>
#include <string>
#include <vector>
#include <direct.h>
#include <io.h>
#ifdef _WIN32
#include <windows.h>
#endif

class SimpleImageConverter {
public:
    // 转换单个文件
    static bool convertFile(const std::string& inputPath, const std::string& outputPath) {
        try {
            // 读取图像
            cv::Mat colorImage = cv::imread(inputPath, cv::IMREAD_COLOR);
            if (colorImage.empty()) {
                std::cerr << "错误：无法读取图像文件 " << inputPath << std::endl;
                return false;
            }

            // 转换为灰度图像
            cv::Mat grayImage;
            cv::cvtColor(colorImage, grayImage, cv::COLOR_BGR2GRAY);

            // 保存灰度图像
            if (!cv::imwrite(outputPath, grayImage)) {
                std::cerr << "错误：无法保存图像文件 " << outputPath << std::endl;
                return false;
            }

            std::cout << "成功转换: " << inputPath << " -> " << outputPath << std::endl;
            return true;
        }
        catch (const std::exception& e) {
            std::cerr << "转换过程中发生错误: " << e.what() << std::endl;
            return false;
        }
    }

    // 批量转换目录中的图像
    static int convertDirectory(const std::string& inputDir, const std::string& outputDir) {
        // 检查输入目录是否存在
        if (_access(inputDir.c_str(), 0) != 0) {
            std::cerr << "错误：输入目录不存在 " << inputDir << std::endl;
            return 0;
        }

        // 创建输出目录
        if (_access(outputDir.c_str(), 0) != 0) {
            _mkdir(outputDir.c_str());
        }

        int convertedCount = 0;
        std::vector<std::string> supportedExtensions = {".jpg", ".jpeg", ".png", ".bmp", ".tiff", ".tif"};

        // 使用Windows API遍历目录
        std::string searchPath = inputDir + "\\*.*";
        WIN32_FIND_DATAA findData;
        HANDLE hFind = FindFirstFileA(searchPath.c_str(), &findData);
        
        if (hFind != INVALID_HANDLE_VALUE) {
            do {
                if (!(findData.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY)) {
                    std::string filename = findData.cFileName;
                    size_t dotPos = filename.find_last_of('.');
                    if (dotPos != std::string::npos) {
                        std::string extension = filename.substr(dotPos);
                        std::transform(extension.begin(), extension.end(), extension.begin(), ::tolower);

                        if (std::find(supportedExtensions.begin(), supportedExtensions.end(), extension) != supportedExtensions.end()) {
                            std::string inputPath = inputDir + "\\" + filename;
                            std::string baseName = filename.substr(0, dotPos);
                            std::string outputPath = outputDir + "\\" + baseName + "_gray" + extension;

                            if (convertFile(inputPath, outputPath)) {
                                convertedCount++;
                            }
                        }
                    }
                }
            } while (FindNextFileA(hFind, &findData));
            FindClose(hFind);
        }

        return convertedCount;
    }

    // 显示支持的格式
    static void showSupportedFormats() {
        std::cout << "支持的图像格式:" << std::endl;
        std::cout << "- JPEG (.jpg, .jpeg)" << std::endl;
        std::cout << "- PNG (.png)" << std::endl;
        std::cout << "- BMP (.bmp)" << std::endl;
        std::cout << "- TIFF (.tiff, .tif)" << std::endl;
    }
};

void showUsage() {
    std::cout << "\n=== 简化版图像转换工具 ===" << std::endl;
    std::cout << "使用方法:" << std::endl;
    std::cout << "1. 单个文件转换" << std::endl;
    std::cout << "2. 批量目录转换" << std::endl;
    std::cout << "3. 显示支持格式" << std::endl;
    std::cout << "4. 退出" << std::endl;
    std::cout << "请选择 (1-4): ";
}

int main() {
    std::cout << "简化版图像转换工具启动..." << std::endl;
    std::cout << "OpenCV版本: " << CV_VERSION << std::endl;
    std::cout << "========================================" << std::endl;

    int choice;
    std::string inputPath, outputPath;

    while (true) {
        showUsage();
        std::cin >> choice;

        switch (choice) {
        case 1: {
            std::cout << "请输入源图像路径: ";
            std::cin >> inputPath;
            std::cout << "请输入输出路径: ";
            std::cin >> outputPath;

            if (SimpleImageConverter::convertFile(inputPath, outputPath)) {
                std::cout << "转换成功!" << std::endl;
            } else {
                std::cout << "转换失败!" << std::endl;
            }
            break;
        }
        case 2: {
            std::cout << "请输入源目录路径: ";
            std::cin >> inputPath;
            std::cout << "请输入输出目录路径: ";
            std::cin >> outputPath;

            int count = SimpleImageConverter::convertDirectory(inputPath, outputPath);
            std::cout << "成功转换 " << count << " 个文件" << std::endl;
            break;
        }
        case 3:
            SimpleImageConverter::showSupportedFormats();
            break;
        case 4:
            std::cout << "程序退出" << std::endl;
            return 0;
        default:
            std::cout << "无效选择，请重新输入" << std::endl;
            break;
        }
        
        std::cout << "\n按回车键继续...";
        std::cin.ignore();
        std::cin.get();
    }

    return 0;
}