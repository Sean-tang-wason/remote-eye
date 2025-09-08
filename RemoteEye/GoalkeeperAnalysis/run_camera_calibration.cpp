#include "cameraCalibration.h"
#include <iostream>
#include <opencv2/opencv.hpp>

using namespace std;
using namespace cv;

int main()
{
    cout << "Starting camera intrinsic parameters calibration..." << endl;
    
    // Check if config file exists
    const string configFile = "CameraCalibration/calibrationConfig.xml";
    FileStorage fs(configFile, FileStorage::READ);
    if (!fs.isOpened())
    {
        cout << "ERROR: Could not open configuration file: " << configFile << endl;
        return -1;
    }
    fs.release();
    cout << "Configuration file found: " << configFile << endl;
    
    try {
        CameraCalibration calibration;
        cout << "CameraCalibration object created successfully." << endl;
        
        calibration.start();
        
        cout << "Camera calibration completed. Check for out_camera_data.xml file." << endl;
    }
    catch (const exception& e) {
        cout << "Exception caught: " << e.what() << endl;
        return -1;
    }
    catch (...) {
        cout << "Unknown exception caught during calibration." << endl;
        return -1;
    }
    
    return 0;
}