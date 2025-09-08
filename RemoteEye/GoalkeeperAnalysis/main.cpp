#include "src/GoalkeeperAnalysis.h"

#ifdef _MSC_VER
#pragma warning(push, 0)
#endif
#include <QtWidgets/QApplication>
#ifdef _MSC_VER
#pragma warning(pop)
#endif


int main(int argc, char* argv[])
{
	qDebug() << "Starting application...";
	QApplication a(argc, argv);
	qDebug() << "QApplication created";
	
	try {
		GoalkeeperAnalysis w;
		qDebug() << "GoalkeeperAnalysis created";
		w.show();
		qDebug() << "Window shown, starting event loop";
		return a.exec();
	}
	catch (const std::exception& e) {
		qDebug() << "Exception in main:" << e.what();
		return -1;
	}
	catch (...) {
		qDebug() << "Unknown exception in main";
		return -1;
	}
}
