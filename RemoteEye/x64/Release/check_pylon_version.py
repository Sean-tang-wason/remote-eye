#!/usr/bin/env python3
from pypylon import pylon

print("=== Pylon Version Information ===")

try:
    # Get transport layer factory
    tlFactory = pylon.TlFactory.GetInstance()
    print(f"TlFactory type: {type(tlFactory)}")
    
    # Enumerate devices
    devices = tlFactory.EnumerateDevices()
    print(f"Device count: {len(devices)}")
    
    if len(devices) > 0:
        device = devices[0]
        print(f"\nFirst device details:")
        print(f"  Friendly Name: {device.GetFriendlyName()}")
        print(f"  Serial Number: {device.GetSerialNumber()}")
        print(f"  Model Name: {device.GetModelName()}")
        print(f"  Device Class: {device.GetDeviceClass()}")
        print(f"  Vendor Name: {device.GetVendorName()}")
        
        # Try to create camera instance
        try:
            camera = pylon.InstantCamera(tlFactory.CreateDevice(device))
            print(f"  Camera instance created successfully")
            
            # Try to open camera
            camera.Open()
            print(f"  Camera opened successfully")
            print(f"  Camera is open: {camera.IsOpen()}")
            
            camera.Close()
            print(f"  Camera closed successfully")
            
        except Exception as e:
            print(f"  Error with camera operations: {e}")
    
    # Check transport layers
    print(f"\nTransport layers:")
    tls = tlFactory.EnumerateTls()
    for i, tl in enumerate(tls):
        print(f"  TL {i}: {tl.GetFriendlyName()}")
        
        # Check devices on this transport layer
        tl_devices = tlFactory.EnumerateDevices([tl])
        print(f"    Devices: {len(tl_devices)}")
        
except Exception as e:
    print(f"Error: {e}")
    import traceback
    traceback.print_exc()

print("\n=== End ===")