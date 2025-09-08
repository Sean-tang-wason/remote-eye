#include <iostream>
#include <opencv2/opencv.hpp>
#include <opencv2/calib3d.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/highgui.hpp>
#include <vector>
#include <string>
#include <fstream>

using namespace cv;
using namespace std;

int main()
{
    cout << "Starting camera calibration..." << endl;
    
    // 棋盘格参数
    Size boardSize(10, 7); // 内角点数量
    float squareSize = 225.0f; // 方格大小（像素）
    
    // 读取图像列表
    vector<string> imageList;
    for (int i = 1; i <= 25; i++) {
        string filename = "CameraCalibration/calibrationImages/basler (" + to_string(i) + ").bmp";
        imageList.push_back(filename);
    }
    
    vector<vector<Point2f>> imagePoints;
    vector<vector<Point3f>> objectPoints;
    
    // 生成3D点坐标
    vector<Point3f> corners;
    for (int i = 0; i < boardSize.height; i++) {
        for (int j = 0; j < boardSize.width; j++) {
            corners.push_back(Point3f(j * squareSize, i * squareSize, 0));
        }
    }
    
    Size imageSize;
    
    cout << "Processing images..." << endl;
    for (size_t i = 0; i < imageList.size(); i++) {
        Mat image = imread(imageList[i]);
        if (image.empty()) {
            cout << "Cannot read image: " << imageList[i] << endl;
            continue;
        }
        
        imageSize = image.size();
        
        vector<Point2f> corners2D;
        bool found = findChessboardCorners(image, boardSize, corners2D,
            CALIB_CB_ADAPTIVE_THRESH | CALIB_CB_FAST_CHECK | CALIB_CB_NORMALIZE_IMAGE);
        
        if (found) {
            Mat gray;
            cvtColor(image, gray, COLOR_BGR2GRAY);
            cornerSubPix(gray, corners2D, Size(11, 11), Size(-1, -1),
                TermCriteria(TermCriteria::EPS + TermCriteria::COUNT, 30, 0.1));
            
            imagePoints.push_back(corners2D);
            objectPoints.push_back(corners);
            cout << "Image " << i + 1 << ": Found corners" << endl;
        } else {
            cout << "Image " << i + 1 << ": No corners found" << endl;
        }
    }
    
    if (imagePoints.size() < 3) {
        cout << "Not enough valid images for calibration!" << endl;
        return -1;
    }
    
    cout << "Calibrating camera with " << imagePoints.size() << " images..." << endl;
    
    Mat cameraMatrix = Mat::eye(3, 3, CV_64F);
    Mat distCoeffs = Mat::zeros(8, 1, CV_64F);
    vector<Mat> rvecs, tvecs;
    
    double rms = calibrateCamera(objectPoints, imagePoints, imageSize,
        cameraMatrix, distCoeffs, rvecs, tvecs,
        CALIB_FIX_ASPECT_RATIO | CALIB_ZERO_TANGENT_DIST | CALIB_FIX_PRINCIPAL_POINT);
    
    cout << "\nCalibration completed!" << endl;
    cout << "RMS error: " << rms << endl;
    
    // 保存结果到XML文件
    FileStorage fs("out_camera_data.xml", FileStorage::WRITE);
    
    time_t rawtime;
    time(&rawtime);
    fs << "calibration_Time" << asctime(localtime(&rawtime));
    fs << "nrOfFrames" << (int)imagePoints.size();
    fs << "image_Width" << imageSize.width;
    fs << "image_Height" << imageSize.height;
    fs << "board_Width" << boardSize.width;
    fs << "board_Height" << boardSize.height;
    fs << "square_Size" << squareSize;
    fs << "Camera_Matrix" << cameraMatrix;
    fs << "Distortion_Coefficients" << distCoeffs;
    fs << "Avg_Reprojection_Error" << rms;
    
    fs.release();
    
    cout << "\nCamera Matrix:" << endl << cameraMatrix << endl;
    cout << "\nDistortion Coefficients:" << endl << distCoeffs << endl;
    cout << "\nResults saved to out_camera_data.xml" << endl;
    
    return 0;
}