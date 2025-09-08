#include "GoalkeeperAnalysis/cameraCalibration.h"

int main()
{
    std::cout << "Starting camera calibration..." << std::endl;
    
    CameraCalibration calibration;
    calibration.start();
    
    std::cout << "Camera calibration completed." << std::endl;
    
    return 0;
}