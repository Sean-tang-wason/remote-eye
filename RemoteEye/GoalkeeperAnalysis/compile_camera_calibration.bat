@echo off
call "D:\visual_studio\VC\Auxiliary\Build\vcvars64.bat"
cl /EHsc /I"D:\programme\RemoteEye\dependencies\opencv\build\include" /I"D:\programme\RemoteEye\dependencies\qt\5.9.2\msvc2017_64\include" /I"D:\programme\RemoteEye\dependencies\qt\5.9.2\msvc2017_64\include\QtCore" run_camera_calibration.cpp cameraCalibration.cpp /link /LIBPATH:"D:\programme\RemoteEye\dependencies\opencv\build\x64\vc14\lib" /LIBPATH:"D:\programme\RemoteEye\dependencies\qt\5.9.2\msvc2017_64\lib" opencv_world310.lib Qt5Core.lib /OUT:run_camera_calibration.exe
echo Compilation finished.
pause