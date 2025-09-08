#ifndef BASLER_CAMERA_H_
#define BASLER_CAMERA_H_

#ifndef NOMINMAX
#define NOMINMAX
#endif

#include <pylon/PylonIncludes.h>
#include <opencv2/opencv.hpp>
#include <QDebug>
#include <memory>

using namespace Pylon;
using namespace GenApi;

class BaslerCamera
{
public:
    BaslerCamera();
    ~BaslerCamera();

    bool openCamera();
    void closeCamera();
    bool startCapture();
    void stopCapture();
    bool getNextImage(cv::Mat& frame);
    
    bool isOpened() const { return camera && camera->IsOpen(); }
    bool isGrabbing() const { return camera && camera->IsGrabbing(); }
    
    int getWidth() const { return actualWidth; }
    int getHeight() const { return actualHeight; }
    
    // Public access to camera properties
    int actualWidth;
    int actualHeight;
    
    struct SensorInfo {
        int nMaxWidth;
        int nMaxHeight;
    } sensorInfo;
    
    // Camera parameter control methods
    void setGamma(double gamma);
    void setGain(double gain);
    void setHWGain(double hwGain);
    void setGainBoost();
    void setFlash();
    void setFrameRate(double frameRate);
    void setExposure(double exposure);
    void InitMemory();
    void setPixelclock();
    void brightenUpCapturing();
    void setAOI(int x, int y, int width, int height);
    void getSensorInformation();
    void activateInternalMemory();
    void getCameraInformation();
    void exit();
    
private:
    std::unique_ptr<CInstantCamera> camera;
    CPylonImage pylonImage;
    CImageFormatConverter formatConverter;
    CGrabResultPtr ptrGrabResult;
    
    bool initialized;
    
    void initializeCamera();
};

#endif // BASLER_CAMERA_H_