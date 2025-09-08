#!/usr/bin/env python3
# Simple Python test for Pylon SDK

import sys
import os

# Add Pylon Python path
pylon_path = r'd:\programme\RemoteEye\dependencies\pylon\lib\x64'
if pylon_path not in sys.path:
    sys.path.insert(0, pylon_path)

try:
    print("Attempting to import pypylon...")
    from pypylon import pylon
    print("pypylon imported successfully!")
    
    print("\nCreating transport layer factory...")
    tlFactory = pylon.TlFactory.GetInstance()
    print("Transport layer factory created successfully!")
    
    print("\nEnumerating devices...")
    devices = tlFactory.EnumerateDevices()
    print(f"Found {len(devices)} device(s)")
    
    if len(devices) == 0:
        print("\nNo devices found. Checking available methods...")
        print(f"Available pylon methods: {[method for method in dir(pylon) if not method.startswith('_')]}")
        
        # Try alternative device enumeration
        try:
            print("\nTrying InstantCameraArray approach...")
            camera_array = pylon.InstantCameraArray(1)
            print("InstantCameraArray created successfully")
        except Exception as e:
            print(f"InstantCameraArray failed: {e}")
            
        try:
            print("\nTrying InstantCamera approach...")
            camera = pylon.InstantCamera()
            print("InstantCamera created successfully")
            if camera.IsOpen():
                print("Camera is open")
            else:
                print("Camera is not open")
        except Exception as e:
            print(f"InstantCamera failed: {e}")
    else:
        for i, device in enumerate(devices):
            print(f"\nDevice {i}:")
            try:
                print(f"  Device Info: {device.GetDeviceInfo()}")
            except:
                print(f"  Device: {device}")
    
    print("Test completed successfully!")
    
except ImportError as e:
    print(f"Failed to import pypylon: {e}")
    print("\nChecking if Pylon Python bindings are available...")
    pylon_python_path = r'd:\programme\RemoteEye\dependencies\pylon\lib\x64\python'
    if os.path.exists(pylon_python_path):
        print(f"Pylon Python path exists: {pylon_python_path}")
        files = os.listdir(pylon_python_path)
        print(f"Files in Pylon Python directory: {files}")
    else:
        print(f"Pylon Python path does not exist: {pylon_python_path}")
        
except Exception as e:
    print(f"Error during Pylon test: {e}")
    import traceback
    traceback.print_exc()

print("\nPress Enter to exit...")
input()