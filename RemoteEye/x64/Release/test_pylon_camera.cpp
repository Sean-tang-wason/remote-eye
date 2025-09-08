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
        
        cout << "Step 3: Enumerating devices..." << endl;
        DeviceInfoList_t devices;
        tlFactory.EnumerateDevices(devices);
        cout << "Device enumeration completed. Found " << devices.size() << " device(s)." << endl;
        
        if (devices.empty()) {
            cout << "No devices found. Checking transport layers..." << endl;
            
            TlInfoList_t transportLayers;
            tlFactory.EnumerateTls(transportLayers);
            cout << "Found " << transportLayers.size() << " transport layer(s):" << endl;
            
            for (size_t i = 0; i < transportLayers.size(); ++i) {
                cout << "  TL " << i << ": " << transportLayers[i].GetFriendlyName() << endl;
                cout << "    Full Name: " << transportLayers[i].GetFullName() << endl;
                cout << "    Vendor Name: " << transportLayers[i].GetVendorName() << endl;
                
                // Try to enumerate devices on this specific transport layer
                DeviceInfoList_t tlDevices;
                tlFactory.EnumerateDevices(tlDevices, transportLayers[i].GetDeviceClass());
                cout << "    Devices on this TL: " << tlDevices.size() << endl;
            }
        } else {
            cout << "\nDevice details:" << endl;
            for (size_t i = 0; i < devices.size(); ++i) {
                cout << "Device " << i << ":" << endl;
                cout << "  Friendly Name: " << devices[i].GetFriendlyName() << endl;
                cout << "  Full Name: " << devices[i].GetFullName() << endl;
                cout << "  Serial Number: " << devices[i].GetSerialNumber() << endl;
                cout << "  Device Class: " << devices[i].GetDeviceClass() << endl;
                cout << "  Vendor Name: " << devices[i].GetVendorName() << endl;
                cout << "  Model Name: " << devices[i].GetModelName() << endl;
                
                // Try to create a camera instance
                try {
                    cout << "  Attempting to create camera instance..." << endl;
                    CInstantCamera camera(tlFactory.CreateDevice(devices[i]));
                    cout << "  Camera instance created successfully!" << endl;
                    
                    cout << "  Attempting to open camera..." << endl;
                    camera.Open();
                    cout << "  Camera opened successfully!" << endl;
                    
                    cout << "  Camera info:" << endl;
                    cout << "    Device Info: " << camera.GetDeviceInfo().GetFriendlyName() << endl;
                    cout << "    Is Open: " << (camera.IsOpen() ? "Yes" : "No") << endl;
                    
                    camera.Close();
                    cout << "  Camera closed successfully!" << endl;
                } catch (const GenericException& e) {
                    cout << "  Error creating/opening camera: " << e.GetDescription() << endl;
                }
            }
        }
        
        cout << "Step 4: Terminating Pylon runtime..." << endl;
        PylonTerminate();
        cout << "Pylon runtime terminated successfully!" << endl;
        
        cout << "Test completed successfully!" << endl;
        return 0;
        
    } catch (const GenericException& e) {
        cout << "Pylon error: " << e.GetDescription() << endl;
        cout << "Error code: " << e.GetErrorCode() << endl;
        return 1;
    } catch (const std::exception& e) {
        cout << "Standard exception: " << e.what() << endl;
        return 1;
    } catch (...) {
        cout << "Unknown exception occurred!" << endl;
        return 1;
    }
}