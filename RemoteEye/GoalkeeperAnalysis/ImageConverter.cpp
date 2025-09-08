#include "ImageConverter.h"
#include <opencv2/opencv.hpp>
#include <opencv2/imgproc.hpp>
#include <iostream>
#include <string>
#include <filesystem>
#include <algorithm>
#include <cctype>
#include "BaslerCamera.h"

class ImageConverter {
public:
    /**
     * 将彩色图像转换为灰度图像
     * @param inputPath 输入图像路径
     * @param outputPath 输出图像路径
     * @return 转换是否成功
     */
    static bool convertToGrayscale(const std::string& inputPath, const std::string& outputPath) {
        try {
            // 读取输入图像
            cv::Mat colorImage = cv::imread(inputPath, cv::IMREAD_COLOR);
            if (colorImage.empty()) {
                std::cerr << "错误：无法读取图像文件 " << inputPath << std::endl;
                return false;
            }

            // 转换为灰度图像
            cv::Mat grayImage;
            cv::cvtColor(colorImage, grayImage, cv::COLOR_BGR2GRAY);

            // 保存灰度图像
            bool success = cv::imwrite(outputPath, grayImage);
            if (!success) {
                std::cerr << "错误：无法保存图像文件 " << outputPath << std::endl;
                return false;
            }

            std::cout << "成功转换图像：" << inputPath << " -> " << outputPath << std::endl;
            return true;
        }
        catch (const cv::Exception& e) {
            std::cerr << "OpenCV错误：" << e.what() << std::endl;
            return false;
        }
        catch (const std::exception& e) {
            std::cerr << "标准错误：" << e.what() << std::endl;
            return false;
        }
    }

    /**
     * 批量转换目录中的所有图像为灰度图像
     * @param inputDir 输入目录路径
     * @param outputDir 输出目录路径
     * @param extensions 支持的文件扩展名
     * @return 成功转换的文件数量
     */
    static int batchConvertToGrayscale(const std::string& inputDir, const std::string& outputDir, 
                                      const std::vector<std::string>& extensions = {".jpg", ".jpeg", ".png", ".bmp", ".tiff"}) {
        try {
            // 创建输出目录（如果不存在）
            std::filesystem::create_directories(outputDir);

            int convertedCount = 0;
            
            // 遍历输入目录中的所有文件
            for (const auto& entry : std::filesystem::directory_iterator(inputDir)) {
                if (entry.is_regular_file()) {
                    std::string filePath = entry.path().string();
                    std::string extension = entry.path().extension().string();
                    
                    // 转换扩展名为小写
                    std::transform(extension.begin(), extension.end(), extension.begin(), ::tolower);
                    
                    // 检查文件扩展名是否支持
                    if (std::find(extensions.begin(), extensions.end(), extension) != extensions.end()) {
                        std::string filename = entry.path().stem().string();
                        std::string outputPath = outputDir + "/" + filename + "_gray" + extension;
                        
                        if (convertToGrayscale(filePath, outputPath)) {
                            convertedCount++;
                        }
                    }
                }
            }
            
            std::cout << "批量转换完成，共转换 " << convertedCount << " 个文件" << std::endl;
            return convertedCount;
        }
        catch (const std::exception& e) {
            std::cerr << "批量转换错误：" << e.what() << std::endl;
            return 0;
        }
    }

    /**
     * 直接转换OpenCV Mat对象为灰度图像
     * @param inputImage 输入的彩色图像
     * @param outputImage 输出的灰度图像
     * @return 转换是否成功
     */
    static bool convertMatToGrayscale(const cv::Mat& inputImage, cv::Mat& outputImage) {
        try {
            if (inputImage.empty()) {
                std::cerr << "错误：输入图像为空" << std::endl;
                return false;
            }

            // 如果已经是灰度图像，直接复制
            if (inputImage.channels() == 1) {
                inputImage.copyTo(outputImage);
                return true;
            }
            // 如果是彩色图像，转换为灰度
            else if (inputImage.channels() == 3) {
                cv::cvtColor(inputImage, outputImage, cv::COLOR_BGR2GRAY);
                return true;
            }
            // 如果是RGBA图像，先转换为BGR再转换为灰度
            else if (inputImage.channels() == 4) {
                cv::Mat bgrImage;
                cv::cvtColor(inputImage, bgrImage, cv::COLOR_BGRA2BGR);
                cv::cvtColor(bgrImage, outputImage, cv::COLOR_BGR2GRAY);
                return true;
            }
            else {
                std::cerr << "错误：不支持的图像格式（通道数：" << inputImage.channels() << "）" << std::endl;
                return false;
            }
        }
        catch (const cv::Exception& e) {
            std::cerr << "OpenCV错误：" << e.what() << std::endl;
            return false;
        }
        catch (const std::exception& e) {
            std::cerr << "转换错误：" << e.what() << std::endl;
            return false;
        }
    }

    /**
     * 检查文件扩展名是否为支持的图像格式
     * @param filePath 文件路径
     * @param supportedExtensions 支持的扩展名列表
     * @return 是否为支持的格式
     */
    static bool isSupportedImageFormat(const std::string& filePath, 
                                      const std::vector<std::string>& supportedExtensions) {
        std::filesystem::path path(filePath);
        std::string extension = path.extension().string();
        
        // 转换为小写
        std::transform(extension.begin(), extension.end(), extension.begin(), ::tolower);
        
        return std::find(supportedExtensions.begin(), supportedExtensions.end(), extension) != supportedExtensions.end();
    }

    /**
     * 获取默认支持的图像格式扩展名列表
     * @return 支持的扩展名向量
     */
    static std::vector<std::string> getDefaultSupportedFormats() {
        return {".jpg", ".jpeg", ".png", ".bmp", ".tiff", ".tif"};
    }

    /**
     * 从Basler相机实时捕获并转换为灰度图像
     * @param camera Basler相机对象
     * @param outputPath 输出图像路径
     * @return 转换是否成功
     */
    static bool captureAndConvertFromBasler(BaslerCamera& camera, const std::string& outputPath) {
        try {
            // 确保相机已连接
            if (!camera.isConnected()) {
                std::cerr << "错误：Basler相机未连接" << std::endl;
                return false;
            }

            // 捕获图像
            cv::Mat capturedImage;
            if (!camera.captureImage(capturedImage)) {
                std::cerr << "错误：无法从Basler相机捕获图像" << std::endl;
                return false;
            }

            // 如果捕获的图像已经是灰度图像，直接保存
            if (capturedImage.channels() == 1) {
                bool success = cv::imwrite(outputPath, capturedImage);
                if (success) {
                    std::cout << "成功保存灰度图像：" << outputPath << std::endl;
                }
                return success;
            }
            // 如果是彩色图像，转换为灰度
            else if (capturedImage.channels() == 3) {
                cv::Mat grayImage;
                cv::cvtColor(capturedImage, grayImage, cv::COLOR_BGR2GRAY);
                
                bool success = cv::imwrite(outputPath, grayImage);
                if (success) {
                    std::cout << "成功转换并保存灰度图像：" << outputPath << std::endl;
                }
                return success;
            }
            else {
                std::cerr << "错误：不支持的图像格式（通道数：" << capturedImage.channels() << "）" << std::endl;
                return false;
            }
        }
        catch (const std::exception& e) {
            std::cerr << "Basler相机捕获错误：" << e.what() << std::endl;
            return false;
        }
    }
};

// 主函数示例
int main(int argc, char* argv[]) {
    std::cout << "Basler相机图像转换工具" << std::endl;
    std::cout << "========================" << std::endl;

    if (argc < 2) {
        std::cout << "使用方法：" << std::endl;
        std::cout << "1. 单个文件转换：" << argv[0] << " convert <输入文件> <输出文件>" << std::endl;
        std::cout << "2. 批量转换：" << argv[0] << " batch <输入目录> <输出目录>" << std::endl;
        std::cout << "3. 相机实时捕获：" << argv[0] << " capture <输出文件>" << std::endl;
        return 1;
    }

    std::string mode = argv[1];

    if (mode == "convert" && argc >= 4) {
        // 单个文件转换模式
        std::string inputPath = argv[2];
        std::string outputPath = argv[3];
        
        if (ImageConverter::convertToGrayscale(inputPath, outputPath)) {
            std::cout << "转换成功！" << std::endl;
            return 0;
        } else {
            std::cout << "转换失败！" << std::endl;
            return 1;
        }
    }
    else if (mode == "batch" && argc >= 4) {
        // 批量转换模式
        std::string inputDir = argv[2];
        std::string outputDir = argv[3];
        
        int convertedCount = ImageConverter::batchConvertToGrayscale(inputDir, outputDir);
        if (convertedCount > 0) {
            std::cout << "批量转换成功！" << std::endl;
            return 0;
        } else {
            std::cout << "批量转换失败！" << std::endl;
            return 1;
        }
    }
    else if (mode == "capture" && argc >= 3) {
        // 相机实时捕获模式
        std::string outputPath = argv[2];
        
        try {
            BaslerCamera camera;
            if (camera.connect()) {
                std::cout << "Basler相机连接成功" << std::endl;
                
                if (ImageConverter::captureAndConvertFromBasler(camera, outputPath)) {
                    std::cout << "相机捕获转换成功！" << std::endl;
                    return 0;
                } else {
                    std::cout << "相机捕获转换失败！" << std::endl;
                    return 1;
                }
            } else {
                std::cout << "无法连接到Basler相机" << std::endl;
                return 1;
            }
        }
        catch (const std::exception& e) {
            std::cerr << "相机操作错误：" << e.what() << std::endl;
            return 1;
        }
    }
    else {
        std::cout << "无效的参数！请查看使用方法。" << std::endl;
        return 1;
    }

    return 0;
}