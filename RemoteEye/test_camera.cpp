#include <iostream>
#include <pylon/PylonIncludes.h>

using namespace Pylon;
using namespace std;

int main()
{
    cout << "Starting Pylon camera test..." << endl;
    
    try {
        cout << "Step 1: Initializing Pylon runtime..." << endl;
        PylonInitialize();
        cout << "Pylon runtime initialized successfully!" << endl;
        
        cout << "Step 2: Getting transport layer factory..." << endl;
        CTlFactory& tlFactory = CTlFactory::GetInstance();
        cout << "Transport layer factory obtained successfully!" << endl;
        
        cout << "Step 3: Checking transport layers first..." << endl;
        TlInfoList_t transportLayers;
        tlFactory.EnumerateTls(transportLayers);
        cout << "Found " << transportLayers.size() << " transport layer(s):" << endl;
        
        for (size_t i = 0; i < transportLayers.size(); ++i) {
            cout << "  TL " << i << ": " << transportLayers[i].GetFriendlyName() << endl;
            cout << "    Full Name: " << transportLayers[i].GetFullName() << endl;
            cout << "    Vendor Name: " << transportLayers[i].GetVendorName() << endl;
            cout << "    Device Class: " << transportLayers[i].GetDeviceClass() << endl;
        }
        
        cout << "\nStep 4: Enumerating all devices..." << endl;
        DeviceInfoList_t devices;
        size_t deviceCount = tlFactory.EnumerateDevices(devices);
        cout << "Device enumeration completed. Found " << deviceCount << " device(s)." << endl;
        
        // Try enumerating devices on each transport layer specifically
        cout << "\nStep 5: Enumerating devices on each transport layer..." << endl;
        for (size_t i = 0; i < transportLayers.size(); ++i) {
            cout << "Checking TL " << i << " (" << transportLayers[i].GetFriendlyName() << ")..." << endl;
            DeviceInfoList_t tlDevices;
            try {
                tlFactory.EnumerateDevices(tlDevices, transportLayers[i].GetDeviceClass());
                cout << "  Found " << tlDevices.size() << " device(s) on this transport layer" << endl;
                
                for (size_t j = 0; j < tlDevices.size(); ++j) {
                    cout << "    Device " << j << ": " << tlDevices[j].GetFriendlyName() << endl;
                }
            } catch (const GenericException& e) {
                cout << "  Error enumerating devices on this TL: " << e.GetDescription() << endl;
            }
        }
        
        if (deviceCount == 0) {
            cout << "No Basler camera devices found." << endl;
            
            // Try to get more information about available transport layers
            cout << "\nChecking available transport layers..." << endl;
            TlInfoList_t transportLayers;
            if (tlFactory.EnumerateTls(transportLayers) > 0) {
                cout << "Available transport layers:" << endl;
                for (size_t i = 0; i < transportLayers.size(); ++i) {
                    cout << "  TL " << i << ": " << transportLayers[i].GetFriendlyName() << endl;
                    cout << "    Full Name: " << transportLayers[i].GetFullName() << endl;
                    cout << "    Vendor: " << transportLayers[i].GetVendorName() << endl;
                }
            } else {
                cout << "No transport layers found!" << endl;
            }
            
            PylonTerminate();
            return 1;
        }
        
        cout << "Found " << devices.size() << " Basler camera device(s):" << endl;
        
        // Print detailed information about each device
        for (size_t i = 0; i < devices.size(); ++i) {
            cout << "\nDevice " << i << ":" << endl;
            cout << "  Model Name: " << devices[i].GetModelName() << endl;
            cout << "  Serial Number: " << devices[i].GetSerialNumber() << endl;
            cout << "  Device Class: " << devices[i].GetDeviceClass() << endl;
            cout << "  Interface: " << devices[i].GetInterfaceID() << endl;
            cout << "  Full Name: " << devices[i].GetFullName() << endl;
            cout << "  Friendly Name: " << devices[i].GetFriendlyName() << endl;
            cout << "  Vendor Name: " << devices[i].GetVendorName() << endl;
        }
        
        // Try to create the first camera
        cout << "\nCreating camera instance..." << endl;
        CInstantCamera camera;
        try {
            camera.Attach(tlFactory.CreateFirstDevice());
            cout << "Camera instance created successfully." << endl;
        } catch (const GenericException& e) {
            cout << "Failed to create camera instance: " << e.GetDescription() << endl;
            cout << "Error code: " << e.GetErrorCode() << endl;
            PylonTerminate();
            return 1;
        }
        
        cout << "\nTesting camera connection..." << endl;
        
        try {
            camera.Open();
            cout << "Camera opened successfully!" << endl;
            
            // Get camera information
            cout << "\nCamera Information:" << endl;
            cout << "  Model: " << camera.GetDeviceInfo().GetModelName() << endl;
            cout << "  Serial: " << camera.GetDeviceInfo().GetSerialNumber() << endl;
            cout << "  Vendor: " << camera.GetDeviceInfo().GetVendorName() << endl;
            
            // Test basic camera functionality
            cout << "\nTesting image acquisition..." << endl;
            camera.StartGrabbing(1); // Grab one image
            CGrabResultPtr ptrGrabResult;
            
            if (camera.RetrieveResult(5000, ptrGrabResult, TimeoutHandling_ThrowException)) {
                if (ptrGrabResult->GrabSucceeded()) {
                    cout << "Successfully grabbed test image!" << endl;
                    cout << "  Image size: " << ptrGrabResult->GetWidth() << " x " << ptrGrabResult->GetHeight() << endl;
                    cout << "  Pixel format: " << ptrGrabResult->GetPixelType() << endl;
                } else {
                    cout << "Failed to grab image: " << ptrGrabResult->GetErrorDescription() << endl;
                    cout << "Error code: " << ptrGrabResult->GetErrorCode() << endl;
                }
            } else {
                cout << "Timeout waiting for image." << endl;
            }
            
            camera.Close();
            cout << "Camera closed successfully." << endl;
            
        } catch (const GenericException& e) {
            cout << "Camera operation failed: " << e.GetDescription() << endl;
            cout << "Error code: " << e.GetErrorCode() << endl;
        }
        
    } catch (const GenericException& e) {
        cout << "General Pylon error: " << e.GetDescription() << endl;
        cout << "Error code: " << e.GetErrorCode() << endl;
        PylonTerminate();
        return 1;
    }
    
    cout << "\nTerminating Pylon runtime..." << endl;
    PylonTerminate();
    cout << "Camera debug test completed." << endl;
    return 0;
}