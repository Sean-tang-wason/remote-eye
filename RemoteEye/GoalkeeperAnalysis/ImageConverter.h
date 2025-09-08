#ifndef IMAGECONVERTER_H
#define IMAGECONVERTER_H

#include <opencv2/opencv.hpp>
#include <string>
#include <vector>

// 前向声明
class BaslerCamera;

/**
 * 图像转换工具类
 * 提供将Basler相机拍摄的图片转换为黑白图片的功能
 */
class ImageConverter {
public:
    /**
     * 将彩色图像转换为灰度图像
     * @param inputPath 输入图像路径
     * @param outputPath 输出图像路径
     * @return 转换是否成功
     */
    static bool convertToGrayscale(const std::string& inputPath, const std::string& outputPath);

    /**
     * 批量转换目录中的所有图像为灰度图像
     * @param inputDir 输入目录路径
     * @param outputDir 输出目录路径
     * @param extensions 支持的文件扩展名列表
     * @return 成功转换的文件数量
     */
    static int batchConvertToGrayscale(const std::string& inputDir, const std::string& outputDir, 
                                      const std::vector<std::string>& extensions = {".jpg", ".jpeg", ".png", ".bmp", ".tiff"});

    /**
     * 从Basler相机实时捕获并转换为灰度图像
     * @param camera Basler相机对象引用
     * @param outputPath 输出图像路径
     * @return 转换是否成功
     */
    static bool captureAndConvertFromBasler(BaslerCamera& camera, const std::string& outputPath);

    /**
     * 直接转换OpenCV Mat对象为灰度图像
     * @param inputImage 输入的彩色图像
     * @param outputImage 输出的灰度图像
     * @return 转换是否成功
     */
    static bool convertMatToGrayscale(const cv::Mat& inputImage, cv::Mat& outputImage);

    /**
     * 检查文件扩展名是否为支持的图像格式
     * @param filePath 文件路径
     * @param supportedExtensions 支持的扩展名列表
     * @return 是否为支持的格式
     */
    static bool isSupportedImageFormat(const std::string& filePath, 
                                      const std::vector<std::string>& supportedExtensions = {".jpg", ".jpeg", ".png", ".bmp", ".tiff"});

    /**
     * 获取默认支持的图像格式扩展名列表
     * @return 支持的扩展名向量
     */
    static std::vector<std::string> getDefaultSupportedFormats();

private:
    // 私有构造函数，防止实例化
    ImageConverter() = default;
    ~ImageConverter() = default;
    
    // 禁用拷贝构造和赋值操作
    ImageConverter(const ImageConverter&) = delete;
    ImageConverter& operator=(const ImageConverter&) = delete;
};

#endif // IMAGECONVERTER_H