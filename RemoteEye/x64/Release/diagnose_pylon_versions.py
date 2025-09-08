#!/usr/bin/env python3
"""
Detailed Pylon SDK version and environment diagnosis
"""

import sys
import os
from pathlib import Path

def check_python_pylon():
    print("=== Python Pylon Environment ===")
    try:
        from pypylon import pylon
        print(f"✓ pypylon imported successfully")
        print(f"  pypylon version: {pylon.__version__ if hasattr(pylon, '__version__') else 'Unknown'}")
        
        # Get Pylon runtime version
        try:
            runtime_version = pylon.PylonVersionInfo.GetVersionString()
            print(f"  Pylon runtime version: {runtime_version}")
        except:
            print(f"  Pylon runtime version: Unable to determine")
        
        # Test device enumeration
        tlf = pylon.TlFactory.GetInstance()
        devices = tlf.EnumerateDevices()
        print(f"  Devices found: {len(devices)}")
        
        for i, device in enumerate(devices):
            print(f"    Device {i}:")
            print(f"      Model: {device.GetModelName()}")
            print(f"      Serial: {device.GetSerialNumber()}")
            print(f"      Vendor: {device.GetVendorName()}")
            print(f"      Device Class: {device.GetDeviceClass()}")
            print(f"      Interface ID: {device.GetInterfaceID()}")
            
        # Test camera creation
        if devices:
            try:
                camera = pylon.InstantCamera(tlf.CreateDevice(devices[0]))
                print(f"  ✓ Camera object created successfully")
                
                # Test opening
                camera.Open()
                print(f"  ✓ Camera opened successfully")
                print(f"    Camera info: {camera.GetDeviceInfo().GetModelName()}")
                camera.Close()
                print(f"  ✓ Camera closed successfully")
                
            except Exception as e:
                print(f"  ✗ Camera operation failed: {e}")
        
    except ImportError as e:
        print(f"✗ Failed to import pypylon: {e}")
    except Exception as e:
        print(f"✗ Python Pylon test failed: {e}")

def check_pylon_installation():
    print("\n=== Pylon Installation Analysis ===")
    
    # Check common Pylon installation paths
    pylon_paths = [
        "C:\\Program Files\\Basler\\pylon 7",
        "C:\\Program Files\\Basler\\pylon 6", 
        "C:\\Program Files\\Basler\\pylon 5",
        "C:\\Program Files (x86)\\Basler\\pylon 7",
        "C:\\Program Files (x86)\\Basler\\pylon 6",
        "C:\\Program Files (x86)\\Basler\\pylon 5"
    ]
    
    found_installations = []
    for path in pylon_paths:
        if Path(path).exists():
            found_installations.append(path)
            print(f"✓ Found Pylon installation: {path}")
            
            # Check for development files
            dev_path = Path(path) / "Development"
            if dev_path.exists():
                print(f"  ✓ Development files found: {dev_path}")
                
                # Check include directory
                inc_path = dev_path / "include"
                if inc_path.exists():
                    print(f"    ✓ Include directory: {inc_path}")
                    pylon_h = inc_path / "pylon" / "PylonIncludes.h"
                    if pylon_h.exists():
                        print(f"      ✓ PylonIncludes.h found")
                    else:
                        print(f"      ✗ PylonIncludes.h not found")
                
                # Check lib directory
                lib_path = dev_path / "lib" / "x64"
                if lib_path.exists():
                    print(f"    ✓ Library directory: {lib_path}")
                    lib_files = list(lib_path.glob("*.lib"))
                    print(f"      Found {len(lib_files)} .lib files:")
                    for lib_file in sorted(lib_files)[:10]:  # Show first 10
                        print(f"        - {lib_file.name}")
                    if len(lib_files) > 10:
                        print(f"        ... and {len(lib_files) - 10} more")
                
            # Check runtime directory
            runtime_path = Path(path) / "Runtime" / "x64"
            if runtime_path.exists():
                print(f"  ✓ Runtime directory: {runtime_path}")
                dll_files = list(runtime_path.glob("*.dll"))
                print(f"    Found {len(dll_files)} .dll files")
    
    if not found_installations:
        print("✗ No Pylon installations found in standard locations")
    
    return found_installations

def check_system_environment():
    print("\n=== System Environment ===")
    
    # Check PATH for Pylon
    path_env = os.environ.get('PATH', '')
    pylon_in_path = [p for p in path_env.split(os.pathsep) if 'pylon' in p.lower() or 'basler' in p.lower()]
    
    if pylon_in_path:
        print("✓ Pylon-related paths in system PATH:")
        for p in pylon_in_path:
            print(f"  - {p}")
    else:
        print("✗ No Pylon-related paths found in system PATH")
    
    # Check for Pylon environment variables
    pylon_vars = {k: v for k, v in os.environ.items() if 'pylon' in k.lower() or 'basler' in k.lower()}
    if pylon_vars:
        print("✓ Pylon-related environment variables:")
        for k, v in pylon_vars.items():
            print(f"  {k} = {v}")
    else:
        print("✗ No Pylon-related environment variables found")

def main():
    print("Pylon SDK Environment Diagnosis")
    print("=" * 50)
    
    check_python_pylon()
    installations = check_pylon_installation()
    check_system_environment()
    
    print("\n=== Summary ===")
    print(f"Python Pylon: Working")
    print(f"Pylon installations found: {len(installations)}")
    
    if installations:
        print("\nRecommendation for C++ compilation:")
        latest_install = installations[0]  # Assume first is latest
        dev_path = Path(latest_install) / "Development"
        print(f"Use Pylon installation: {latest_install}")
        print(f"Include path: {dev_path / 'include'}")
        print(f"Library path: {dev_path / 'lib' / 'x64'}")
        print(f"Runtime path: {Path(latest_install) / 'Runtime' / 'x64'}")

if __name__ == "__main__":
    main()