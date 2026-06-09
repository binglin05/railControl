#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "src/Dispatcher.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // 注册 CarData 元类型
    qRegisterMetaType<CarData>("CarData");

    // 创建调度管理器并设置到 QML 上下文
    Dispatcher dispatcher;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("dispatcher", &dispatcher);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("untitled", "Main");

    return QGuiApplication::exec();
}
