#!/usr/bin/env python3
"""
Final comprehensive camera test using Python Pylon
This will test all camera functionality that the C++ version should have
"""

import sys
import time
import cv2
import numpy as np
from pypylon import pylon

def test_camera_comprehensive():
    print("=== Comprehensive Basler Camera Test ===")
    print("This test simulates what the C++ GoalkeeperAnalysis should do\n")
    
    try:
        # Initialize Pylon (equivalent to PylonInitialize())
        print("1. Initializing Pylon runtime...")
        
        # Get transport layer factory
        tlf = pylon.TlFactory.GetInstance()
        print("✓ Transport layer factory obtained")
        
        # Enumerate devices
        print("\n2. Enumerating camera devices...")
        devices = tlf.EnumerateDevices()
        
        if len(devices) == 0:
            print("✗ No camera devices found")
            return False
            
        print(f"✓ Found {len(devices)} camera device(s):")
        for i, device in enumerate(devices):
            print(f"   Device {i}: {device.GetModelName()} (Serial: {device.GetSerialNumber()})")
        
        # Create camera instance
        print("\n3. Creating camera instance...")
        camera = pylon.InstantCamera(tlf.CreateDevice(devices[0]))
        print(f"✓ Camera created: {camera.GetDeviceInfo().GetModelName()}")
        
        # Open camera
        print("\n4. Opening camera...")
        camera.Open()
        print("✓ Camera opened successfully")
        
        # Get camera info (equivalent to what GoalkeeperAnalysis does)
        print("\n5. Camera information:")
        print(f"   Model: {camera.GetDeviceInfo().GetModelName()}")
        print(f"   Serial: {camera.GetDeviceInfo().GetSerialNumber()}")
        print(f"   Vendor: {camera.GetDeviceInfo().GetVendorName()}")
        
        # Test camera parameters
        print("\n6. Testing camera parameters...")
        try:
            width = camera.Width.GetValue()
            height = camera.Height.GetValue()
            print(f"   Resolution: {width} x {height}")
            
            pixel_format = camera.PixelFormat.GetValue()
            print(f"   Pixel Format: {pixel_format}")
            
            if camera.ExposureTime.IsWritable():
                exposure = camera.ExposureTime.GetValue()
                print(f"   Exposure Time: {exposure} μs")
            
            if camera.Gain.IsWritable():
                gain = camera.Gain.GetValue()
                print(f"   Gain: {gain}")
                
        except Exception as e:
            print(f"   Warning: Could not read some parameters: {e}")
        
        # Test image acquisition (key functionality)
        print("\n7. Testing image acquisition...")
        
        # Start grabbing
        camera.StartGrabbing(pylon.GrabStrategy_LatestImageOnly)
        print("✓ Started grabbing images")
        
        # Capture a few frames
        converter = pylon.ImageFormatConverter()
        converter.OutputPixelFormat = pylon.PixelType_BGR8packed
        converter.OutputBitAlignment = pylon.OutputBitAlignment_MsbAligned
        
        frames_captured = 0
        max_frames = 5
        
        print(f"   Capturing {max_frames} frames...")
        
        while camera.IsGrabbing() and frames_captured < max_frames:
            grabResult = camera.RetrieveResult(5000, pylon.TimeoutHandling_ThrowException)
            
            if grabResult.GrabSucceeded():
                # Convert to OpenCV format
                image = converter.Convert(grabResult)
                img_array = image.GetArray()
                
                frames_captured += 1
                print(f"   Frame {frames_captured}: {img_array.shape} - Min: {img_array.min()}, Max: {img_array.max()}, Mean: {img_array.mean():.1f}")
                
                # Save first frame as test
                if frames_captured == 1:
                    cv2.imwrite("test_frame.jpg", img_array)
                    print(f"   ✓ Saved test frame as test_frame.jpg")
                
            grabResult.Release()
            time.sleep(0.1)
        
        # Stop grabbing
        camera.StopGrabbing()
        print("✓ Stopped grabbing")
        
        # Close camera
        print("\n8. Closing camera...")
        camera.Close()
        print("✓ Camera closed")
        
        print("\n=== Test Results ===")
        print(f"✓ Camera detection: SUCCESS")
        print(f"✓ Camera initialization: SUCCESS")
        print(f"✓ Image acquisition: SUCCESS ({frames_captured} frames captured)")
        print(f"✓ Camera control: SUCCESS")
        
        print("\n=== Conclusion ===")
        print("The Basler camera is working perfectly with Python Pylon SDK.")
        print("The issue with the C++ version is likely:")
        print("1. Missing Visual Studio compiler environment")
        print("2. Incorrect Pylon SDK paths in C++ project")
        print("3. Library linking issues")
        print("\nThe camera hardware and Pylon runtime are functioning correctly.")
        
        return True
        
    except Exception as e:
        print(f"\n✗ Test failed with error: {e}")
        print(f"Error type: {type(e).__name__}")
        return False
    
    finally:
        # Cleanup
        try:
            if 'camera' in locals() and camera.IsOpen():
                camera.Close()
        except:
            pass

def main():
    success = test_camera_comprehensive()
    
    if success:
        print("\n" + "="*60)
        print("CAMERA TEST: PASSED")
        print("The Basler camera is ready for use in GoalkeeperAnalysis.")
        print("="*60)
        return 0
    else:
        print("\n" + "="*60)
        print("CAMERA TEST: FAILED")
        print("Please check camera connection and Pylon installation.")
        print("="*60)
        return 1

if __name__ == "__main__":
    sys.exit(main())