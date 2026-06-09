cmake_minimum_required(VERSION 3.16)

project(TrainDispatch VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.10)

# C++ 源文件
set(SOURCES
    main.cpp
    src/TrackModel.cpp
    src/Dispatcher.cpp
)

set(HEADERS
    src/CarData.h
    src/TrackModel.h
    src/Dispatcher.h
)

qt_add_executable(appTrainDispatch
    ${SOURCES}
    ${HEADERS}
)

qt_add_qml_module(appTrainDispatch
    URI untitled
    VERSION 1.0
    QML_FILES
        Main.qml
)

set_target_properties(appTrainDispatch PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER com.train.dispatch
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appTrainDispatch
    PRIVATE Qt6::Quick
)

install(TARGETS appTrainDispatch
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
