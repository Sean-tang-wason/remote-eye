#include <iostream>
#include <opencv2/opencv.hpp>

// Pylon includes
#include <pylon/PylonIncludes.h>
#include <pylon/PylonGUI.h>

using namespace Pylon;
using namespace std;
using namespace cv;

int main()
{
    int exitCode = 0;
    
    // Initialize Pylon runtime
    PylonInitialize();
    
    try {
        // Get the transport layer factory
        CTlFactory& tlFactory = CTlFactory::GetInstance();
        
        // Get all attached devices
        DeviceInfoList_t devices;
        if (tlFactory.EnumerateDevices(devices) == 0) {
            cout << "No camera devices found." << endl;
            PylonTerminate();
            return 1;
        }
        
        cout << "Found " << devices.size() << " camera device(s):" << endl;
        for (size_t i = 0; i < devices.size(); ++i) {
            cout << "Device " << i << ": " << devices[i].GetModelName() << endl;
            cout << "  Serial Number: " << devices[i].GetSerialNumber() << endl;
            cout << "  Vendor: " << devices[i].GetVendorName() << endl;
        }
        
        // Create an instant camera object with the first found camera device
        CInstantCamera camera(tlFactory.CreateFirstDevice());
        
        // Print the model name of the camera
        cout << "Using device: " << camera.GetDeviceInfo().GetModelName() << endl;
        cout << "Serial Number: " << camera.GetDeviceInfo().GetSerialNumber() << endl;
        
        // Open the camera
        camera.Open();
        cout << "Camera opened successfully." << endl;
        
        // Set up image format converter
        CImageFormatConverter formatConverter;
        formatConverter.OutputPixelFormat = PixelType_BGR8packed;
        formatConverter.OutputBitAlignment = OutputBitAlignment_MsbAligned;
        
        CPylonImage pylonImage;
        
        // Start grabbing
        camera.StartGrabbing(GrabStrategy_LatestImageOnly);
        cout << "Started grabbing images..." << endl;
        
        // Grab a few images
        CGrabResultPtr ptrGrabResult;
        int imageCount = 0;
        
        while (camera.IsGrabbing() && imageCount < 5) {
            // Wait for an image and then retrieve it
            camera.RetrieveResult(5000, ptrGrabResult, TimeoutHandling_ThrowException);
            
            // Image grabbed successfully?
            if (ptrGrabResult->GrabSucceeded()) {
                cout << "Image " << ++imageCount << " grabbed successfully." << endl;
                cout << "  Size: " << ptrGrabResult->GetWidth() << " x " << ptrGrabResult->GetHeight() << endl;
                cout << "  Pixel format: " << ptrGrabResult->GetPixelType() << endl;
                
                // Convert the grabbed buffer to a pylon image
                formatConverter.Convert(pylonImage, ptrGrabResult);
                
                // Create OpenCV Mat from Pylon image
                Mat frame(ptrGrabResult->GetHeight(), ptrGrabResult->GetWidth(), CV_8UC3, (uint8_t*)pylonImage.GetBuffer());
                
                // Save the image
                string filename = "captured_image_" + to_string(imageCount) + ".jpg";
                if (imwrite(filename, frame)) {
                    cout << "  Image saved as: " << filename << endl;
                } else {
                    cout << "  Failed to save image: " << filename << endl;
                }
                
                // Optional: Display image (if you have display capability)
                // imshow("Captured Image", frame);
                // waitKey(1000); // Wait 1 second
            } else {
                cout << "Error: " << ptrGrabResult->GetErrorCode() << " " << ptrGrabResult->GetErrorDescription() << endl;
            }
        }
        
        // Stop grabbing
        camera.StopGrabbing();
        cout << "Stopped grabbing." << endl;
        
        // Close camera
        camera.Close();
        cout << "Camera closed." << endl;
        
    }
    catch (const GenericException& e) {
        // Error handling
        cerr << "An exception occurred: " << e.GetDescription() << endl;
        exitCode = 1;
    }
    
    // Releases all pylon resources
    PylonTerminate();
    
    cout << "Test completed. Exit code: " << exitCode << endl;
    return exitCode;
}