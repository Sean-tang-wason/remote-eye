#ifndef BASLER_POLLING_THREAD_H_
#define BASLER_POLLING_THREAD_H_

#include <atomic>
#include "VideoCaptureSession.h"
class BaslerCamera;

class BaslerPollingThread : public VideoPollingBackend
{
public:
	explicit BaslerPollingThread(BaslerCamera* camera, VideoCaptureSession::CallbackType callback);
	void operator()();

	void stop() override;

private:
	BaslerCamera* camera;
	VideoCaptureSession::CallbackType callback;
	std::atomic<bool> stop_flag;
};

#endif // BASLER_POLLING_THREAD_H_