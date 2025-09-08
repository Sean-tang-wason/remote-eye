// 简化的C++图像转换程序
// 使用现有项目的OpenCV配置

#include "stdafx.h"
#include <opencv2/opencv.hpp>
#include <iostream>
#include <string>
#include <direct.h>
#include <io.h>

using namespace cv;
using namespace std;

int main(int argc, char* argv[]) {
    // 检查命令行参数
    if (argc != 2) {
        cout << "使用方法: convert_image_cpp.exe <输入图片路径>" << endl;
        cout << "示例: convert_image_cpp.exe \"D:\\path\\to\\image.bmp\"" << endl;
        return -1;
    }

    string input_path = argv[1];
    
    // 检查输入文件是否存在
    if (_access(input_path.c_str(), 0) != 0) {
        cout << "错误: 输入文件不存在: " << input_path << endl;
        return -1;
    }

    // 读取图像
    Mat image = imread(input_path, IMREAD_COLOR);
    if (image.empty()) {
        cout << "错误: 无法读取图像文件: " << input_path << endl;
        return -1;
    }

    cout << "成功读取图像: " << input_path << endl;
    cout << "图像尺寸: " << image.cols << "x" << image.rows << endl;

    // 转换为灰度图像
    Mat gray_image;
    cvtColor(image, gray_image, COLOR_BGR2GRAY);

    // 生成输出文件路径
    string output_dir = "D:\\programme\\RemoteEye\\RemoteEye\\GoalkeeperAnalysis\\picture_convert\\converted";
    
    // 确保输出目录存在
    if (_access(output_dir.c_str(), 0) != 0) {
        if (_mkdir(output_dir.c_str()) != 0) {
            cout << "错误: 无法创建输出目录: " << output_dir << endl;
            return -1;
        }
    }

    // 提取文件名和扩展名
    size_t last_slash = input_path.find_last_of("\\");
    string filename = (last_slash != string::npos) ? input_path.substr(last_slash + 1) : input_path;
    
    size_t last_dot = filename.find_last_of(".");
    string base_name = (last_dot != string::npos) ? filename.substr(0, last_dot) : filename;
    string extension = (last_dot != string::npos) ? filename.substr(last_dot) : ".bmp";
    
    string output_path = output_dir + "\\" + base_name + "_gray" + extension;

    // 保存灰度图像
    if (!imwrite(output_path, gray_image)) {
        cout << "错误: 无法保存图像到: " << output_path << endl;
        return -1;
    }

    cout << "成功转换: " << input_path << " -> " << output_path << endl;
    cout << "图像转换完成！" << endl;

    return 0;
}