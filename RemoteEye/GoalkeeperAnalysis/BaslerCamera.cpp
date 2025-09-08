#ifndef NOMINMAX
#define NOMINMAX
#endif

#include "BaslerCamera.h"
#include <algorithm>

BaslerCamera::BaslerCamera() :
    actualWidth(0),
    actualHeight(0),
    initialized(false)
{
    // Initialize Pylon runtime before using any pylon methods
    PylonInitialize();
    
    try {
        // First, enumerate all devices to see what's available
        CTlFactory& tlFactory = CTlFactory::GetInstance();
        DeviceInfoList_t devices;
        if (tlFactory.EnumerateDevices(devices) == 0) {
            qWarning() << "No camera devices found during enumeration";
        } else {
            qDebug() << "Found" << devices.size() << "camera device(s):";
            for (size_t i = 0; i < devices.size(); ++i) {
                qDebug() << "Device" << i << ":" << devices[i].GetModelName().c_str() 
                         << "Serial:" << devices[i].GetSerialNumber().c_str();
            }
        }
        
        camera = std::make_unique<CInstantCamera>(tlFactory.CreateFirstDevice());
        qDebug() << "Basler camera device created successfully";
        qDebug() << "Camera Model:" << camera->GetDeviceInfo().GetModelName().c_str();
        qDebug() << "Camera Serial:" << camera->GetDeviceInfo().GetSerialNumber().c_str();
    }
    catch (const GenericException& e) {
        qWarning() << "Failed to create Basler camera device:" << e.GetDescription();
        qWarning() << "Error code:" << e.GetErrorCode();
        qWarning() << "Program will continue without camera functionality";
        // camera object will remain uninitialized
    }
    
    // Set up the format converter to convert to OpenCV BGR format
    formatConverter.OutputPixelFormat = PixelType_BGR8packed;
    formatConverter.OutputBitAlignment = OutputBitAlignment_MsbAligned;
}

BaslerCamera::~BaslerCamera()
{
    closeCamera();
    // Releases all pylon resources
    PylonTerminate();
}

bool BaslerCamera::openCamera()
{
    try
    {
        if (!camera)
        {
            qWarning() << "Camera object is null - camera was not created successfully";
            return false;
        }
        
        if (!camera->IsPylonDeviceAttached())
        {
            qWarning() << "No Basler camera device attached to camera object";
            qDebug() << "Attempting to re-enumerate devices...";
            
            // Try to re-enumerate devices
            CTlFactory& tlFactory = CTlFactory::GetInstance();
            DeviceInfoList_t devices;
            if (tlFactory.EnumerateDevices(devices) > 0) {
                qDebug() << "Found" << devices.size() << "device(s) during re-enumeration";
                // Try to recreate the camera with the first available device
                try {
                    camera = std::make_unique<CInstantCamera>(tlFactory.CreateFirstDevice());
                    qDebug() << "Camera recreated successfully";
                } catch (const GenericException& e2) {
                    qWarning() << "Failed to recreate camera:" << e2.GetDescription();
                    return false;
                }
            } else {
                qWarning() << "No devices found during re-enumeration";
                return false;
            }
        }
        
        if (!camera->IsOpen())
        {
            qDebug() << "Opening camera...";
            camera->Open();
            initializeCamera();
            qDebug() << "Basler camera opened successfully";
            return true;
        }
        qDebug() << "Camera was already open";
        return true;
    }
    catch (const GenericException& e)
    {
        qWarning() << "Failed to open Basler camera:" << e.GetDescription();
        qWarning() << "Error code:" << e.GetErrorCode();
        return false;
    }
}

void BaslerCamera::closeCamera()
{
    try
    {
        if (camera && camera->IsGrabbing())
        {
            camera->StopGrabbing();
        }
        
        if (camera && camera->IsOpen())
        {
            camera->Close();
            qDebug() << "Basler camera closed";
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error closing Basler camera:" << e.GetDescription();
    }
}

bool BaslerCamera::startCapture()
{
    try
    {
        if (!camera || !camera->IsOpen())
        {
            if (!openCamera())
            {
                return false;
            }
        }
        
        camera->StartGrabbing(GrabStrategy_LatestImageOnly);
        qDebug() << "Basler camera capture started";
        return true;
    }
    catch (const GenericException& e)
    {
        qWarning() << "Failed to start Basler camera capture:" << e.GetDescription();
        return false;
    }
}

void BaslerCamera::stopCapture()
{
    try
    {
        if (camera && camera->IsGrabbing())
        {
            camera->StopGrabbing();
            qDebug() << "Basler camera capture stopped";
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error stopping Basler camera capture:" << e.GetDescription();
    }
}

bool BaslerCamera::getNextImage(cv::Mat& frame)
{
    try
    {
        if (!camera)
        {
            qWarning() << "Camera not initialized";
            return false;
        }
        
        // Wait for an image and then retrieve it. A timeout of 5000 ms is used.
        camera->RetrieveResult(5000, ptrGrabResult, TimeoutHandling_ThrowException);
        
        // Image grabbed successfully?
        if (ptrGrabResult->GrabSucceeded())
        {
            // Convert the grabbed buffer to an OpenCV Mat
            formatConverter.Convert(pylonImage, ptrGrabResult);
            
            // Create OpenCV Mat from Pylon image
            frame = cv::Mat(ptrGrabResult->GetHeight(), ptrGrabResult->GetWidth(), CV_8UC3, (uint8_t*)pylonImage.GetBuffer());
            
            // Clone the image to ensure data persistence
            frame = frame.clone();
            
            return true;
        }
        else
        {
            qWarning() << "Error:" << ptrGrabResult->GetErrorCode() << ptrGrabResult->GetErrorDescription();
            return false;
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "An exception occurred in getNextImage():" << e.GetDescription();
        return false;
    }
}

void BaslerCamera::initializeCamera()
{
    try
    {
        if (!camera)
        {
            qWarning() << "Camera not available for initialization";
            return;
        }
        
        // Get camera information
        INodeMap& nodeMap = camera->GetNodeMap();
        CIntegerPtr widthNode(nodeMap.GetNode("Width"));
        CIntegerPtr heightNode(nodeMap.GetNode("Height"));
        actualWidth = widthNode->GetValue();
        actualHeight = heightNode->GetValue();
        
        qDebug() << "Camera resolution:" << actualWidth << "x" << actualHeight;
        
        // Set pixel format to RGB if available
        CEnumerationPtr pixelFormat(nodeMap.GetNode("PixelFormat"));
        if (IsAvailable(pixelFormat))
        {
            pixelFormat->FromString("RGB8");
        }
        
        initialized = true;
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error initializing camera:" << e.GetDescription();
    }
}

void BaslerCamera::setGamma(double gamma)
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CFloatPtr gammaNode(nodeMap.GetNode("Gamma"));
            if (IsAvailable(gammaNode) && IsWritable(gammaNode))
            {
                gammaNode->SetValue(gamma);
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting gamma:" << e.GetDescription();
    }
}

void BaslerCamera::setGain(double gain)
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CFloatPtr gainNode(nodeMap.GetNode("Gain"));
            if (IsAvailable(gainNode) && IsWritable(gainNode))
            {
                gainNode->SetValue(gain);
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting gain:" << e.GetDescription();
    }
}

void BaslerCamera::setHWGain(double hwGain)
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CFloatPtr gainNode(nodeMap.GetNode("Gain"));
            if (IsAvailable(gainNode) && IsWritable(gainNode))
            {
                gainNode->SetValue(hwGain);
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting HW gain:" << e.GetDescription();
    }
}

void BaslerCamera::setGainBoost()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CBooleanPtr gainBoostNode(nodeMap.GetNode("GainBoost"));
            if (IsAvailable(gainBoostNode) && IsWritable(gainBoostNode))
            {
                gainBoostNode->SetValue(true);
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting gain boost:" << e.GetDescription();
    }
}

void BaslerCamera::setFlash()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            // Flash configuration - this might vary by camera model
            CEnumerationPtr flashModeNode(nodeMap.GetNode("LineSelector"));
            if (IsAvailable(flashModeNode) && IsWritable(flashModeNode))
            {
                flashModeNode->FromString("Line2");
                CEnumerationPtr lineModeNode(nodeMap.GetNode("LineMode"));
                if (IsAvailable(lineModeNode) && IsWritable(lineModeNode))
                {
                    lineModeNode->FromString("Output");
                }
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting flash:" << e.GetDescription();
    }
}

void BaslerCamera::setFrameRate(double frameRate)
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CFloatPtr frameRateNode(nodeMap.GetNode("AcquisitionFrameRate"));
            if (IsAvailable(frameRateNode) && IsWritable(frameRateNode))
            {
                frameRateNode->SetValue(frameRate);
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting frame rate:" << e.GetDescription();
    }
}

void BaslerCamera::setExposure(double exposure)
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CFloatPtr exposureNode(nodeMap.GetNode("ExposureTime"));
            if (IsAvailable(exposureNode) && IsWritable(exposureNode))
            {
                exposureNode->SetValue(exposure * 1000); // Convert to microseconds
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting exposure:" << e.GetDescription();
    }
}

void BaslerCamera::InitMemory()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            // Initialize camera memory - this might be camera model specific
            qDebug() << "Camera memory initialization requested";
            // For Basler cameras, memory is typically managed automatically
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error initializing memory:" << e.GetDescription();
    }
}

void BaslerCamera::setPixelclock()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CFloatPtr pixelClockNode(nodeMap.GetNode("PixelClock"));
            if (IsAvailable(pixelClockNode) && IsWritable(pixelClockNode))
            {
                // Set to maximum pixel clock for best performance
                pixelClockNode->SetValue(pixelClockNode->GetMax());
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting pixel clock:" << e.GetDescription();
    }
}

void BaslerCamera::brightenUpCapturing()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            // Brighten up capturing - typically involves adjusting gain or exposure
            CFloatPtr gainNode(nodeMap.GetNode("Gain"));
            if (IsAvailable(gainNode) && IsWritable(gainNode))
            {
                double currentGain = gainNode->GetValue();
                double maxGain = gainNode->GetMax();
                double newGain = std::min(currentGain * 1.2, maxGain); // Increase by 20%
                gainNode->SetValue(newGain);
                qDebug() << "Brightened up capturing - gain increased to:" << newGain;
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error brightening up capturing:" << e.GetDescription();
    }
}

void BaslerCamera::setAOI(int x, int y, int width, int height)
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CIntegerPtr offsetXNode(nodeMap.GetNode("OffsetX"));
            CIntegerPtr offsetYNode(nodeMap.GetNode("OffsetY"));
            CIntegerPtr widthNode(nodeMap.GetNode("Width"));
            CIntegerPtr heightNode(nodeMap.GetNode("Height"));
            
            if (IsAvailable(offsetXNode) && IsWritable(offsetXNode))
                offsetXNode->SetValue(x);
            if (IsAvailable(offsetYNode) && IsWritable(offsetYNode))
                offsetYNode->SetValue(y);
            if (IsAvailable(widthNode) && IsWritable(widthNode))
                widthNode->SetValue(width);
            if (IsAvailable(heightNode) && IsWritable(heightNode))
                heightNode->SetValue(height);
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error setting AOI:" << e.GetDescription();
    }
}

void BaslerCamera::getSensorInformation()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CStringPtr modelNode(nodeMap.GetNode("DeviceModelName"));
            if (IsAvailable(modelNode))
            {
                qDebug() << "Camera model:" << modelNode->GetValue().c_str();
            }
            
            // Get sensor maximum dimensions
            CIntegerPtr widthMaxNode(nodeMap.GetNode("WidthMax"));
            CIntegerPtr heightMaxNode(nodeMap.GetNode("HeightMax"));
            
            if (IsAvailable(widthMaxNode) && IsAvailable(heightMaxNode))
            {
                sensorInfo.nMaxWidth = static_cast<int>(widthMaxNode->GetValue());
                sensorInfo.nMaxHeight = static_cast<int>(heightMaxNode->GetValue());
                qDebug() << "Sensor max size:" << sensorInfo.nMaxWidth << "x" << sensorInfo.nMaxHeight;
            }
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error getting sensor information:" << e.GetDescription();
    }
}

void BaslerCamera::activateInternalMemory()
{
    // This method might be specific to certain camera models
    // For now, we'll just log that it was called
    qDebug() << "Internal memory activation requested";
}

void BaslerCamera::getCameraInformation()
{
    try
    {
        if (camera && camera->IsOpen())
        {
            INodeMap& nodeMap = camera->GetNodeMap();
            CStringPtr serialNode(nodeMap.GetNode("DeviceSerialNumber"));
            CStringPtr versionNode(nodeMap.GetNode("DeviceFirmwareVersion"));
            
            if (IsAvailable(serialNode))
                qDebug() << "Camera serial:" << serialNode->GetValue().c_str();
            if (IsAvailable(versionNode))
                qDebug() << "Firmware version:" << versionNode->GetValue().c_str();
        }
    }
    catch (const GenericException& e)
    {
        qWarning() << "Error getting camera information:" << e.GetDescription();
    }
}

void BaslerCamera::exit()
{
    stopCapture();
    closeCamera();
}