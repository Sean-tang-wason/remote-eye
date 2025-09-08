#include "BaslerPollingThread.h"
#include "../BaslerCamera.h"
#include <QDebug>
#include <thread>
#include <chrono>

BaslerPollingThread::BaslerPollingThread(BaslerCamera* camera, VideoCaptureSession::CallbackType callback) :
	camera(camera),
	callback(callback),
	stop_flag(false) { }

void BaslerPollingThread::operator()()
{
	if (!camera->isOpened())
	{
		if (!camera->openCamera())
		{
			qWarning() << "Failed to open Basler camera";
			return;
		}
	}
	
	if (!camera->startCapture())
	{
		qWarning() << "Couldn't start Basler camera capture.";
		return;
	}

	cv::Mat frame;

	while (!stop_flag)
	{
		if (camera->getNextImage(frame))
		{
			callback(frame);
		}
		else
		{
			// Small delay to prevent busy waiting if no image is available
			std::this_thread::sleep_for(std::chrono::milliseconds(1));
		}
	}

	camera->stopCapture();
}

void BaslerPollingThread::stop()
{
	stop_flag = true;
}