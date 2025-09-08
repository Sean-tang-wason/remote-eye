#include <opencv2/opencv.hpp>
#include <iostream>

int main() {
    try {
        std::cout << "Testing OpenCV display capabilities..." << std::endl;
        
        // Test if we can create a window
        cv::namedWindow("Test Window", cv::WINDOW_NORMAL);
        std::cout << "Window created successfully" << std::endl;
        
        // Test if we can create and display an image
        cv::Mat test_image = cv::Mat::zeros(100, 100, CV_8UC3);
        cv::imshow("Test Window", test_image);
        std::cout << "Image displayed successfully" << std::endl;
        
        cv::waitKey(1000); // Wait 1 second
        cv::destroyAllWindows();
        std::cout << "Test completed successfully" << std::endl;
        
    } catch (const std::exception& e) {
        std::cerr << "Exception: " << e.what() << std::endl;
        return 1;
    } catch (...) {
        std::cerr << "Unknown exception occurred" << std::endl;
        return 1;
    }
    
    return 0;
}