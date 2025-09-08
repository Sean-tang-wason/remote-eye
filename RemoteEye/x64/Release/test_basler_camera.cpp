#ifndef NOMINMAX
#define NOMINMAX
#endif

#include <pylon/PylonIncludes.h>
#include <iostream>
#include <memory>

using namespace Pylon;
using namespace std;

int main()
{
    cout << "Starting Basler Camera Test (based on GoalkeeperAnalysis)..." << endl;
    
    try {
        // Initialize Pylon runtime before using any pylon methods
        cout << "Initializing Pylon runtime..." << endl;
        PylonInitialize();
        
        // First, enumerate all devices to see what's available
        cout << "Getting transport layer factory..." << endl;
        CTlFactory& tlFactory = CTlFactory::GetInstance();
        
        cout << "Enumerating devices..." << endl;
        DeviceInfoList_t devices;
        size_t deviceCount = tlFactory.EnumerateDevices(devices);
        
        if (deviceCount == 0) {
            cout << "WARNING: No camera devices found during enumeration" << endl;
        } else {
            cout << "Found " << deviceCount << " camera device(s):" << endl;
            for (size_t i = 0; i < devices.size(); ++i) {
                cout << "Device " << i << ": " << devices[i].GetModelName().c_str() 
                     << " Serial: " << devices[i].GetSerialNumber().c_str() << endl;
            }
        }
        
        // Try to create camera with first device
        cout << "Creating camera instance..." << endl;
        unique_ptr<CInstantCamera> camera;
        
        try {
            camera = make_unique<CInstantCamera>(tlFactory.CreateFirstDevice());
            cout << "Basler camera device created successfully" << endl;
            cout << "Camera Model: " << camera->GetDeviceInfo().GetModelName().c_str() << endl;
            cout << "Camera Serial: " << camera->GetDeviceInfo().GetSerialNumber().c_str() << endl;
            
            // Check if device is attached
            if (!camera->IsPylonDeviceAttached()) {
                cout << "WARNING: No Basler camera device attached to camera object" << endl;
            } else {
                cout << "Camera device is properly attached" << endl;
                
                // Try to open the camera
                cout << "Opening camera..." << endl;
                camera->Open();
                cout << "Camera opened successfully" << endl;
                
                // Close the camera
                cout << "Closing camera..." << endl;
                camera->Close();
                cout << "Camera closed successfully" << endl;
            }
            
        } catch (const GenericException& e) {
            cout << "ERROR: Failed to create Basler camera device: " << e.GetDescription() << endl;
            cout << "Error code: " << e.GetErrorCode() << endl;
        }
        
        // Cleanup
        cout << "Terminating Pylon runtime..." << endl;
        PylonTerminate();
        
        cout << "Test completed successfully" << endl;
        return 0;
        
    } catch (const GenericException& e) {
        cout << "FATAL ERROR: " << e.GetDescription() << endl;
        cout << "Error code: " << e.GetErrorCode() << endl;
        PylonTerminate();
        return 1;
    } catch (const exception& e) {
        cout << "FATAL ERROR: " << e.what() << endl;
        PylonTerminate();
        return 1;
    }
}