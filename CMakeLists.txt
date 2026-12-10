cmake_minimum_required(VERSION 3.22)
project(plasma-classic-session VERSION 0.1.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs6)
include(KDECMakeSettings)
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Widgets Quick)
find_package(KF6 6.0 REQUIRED COMPONENTS CoreAddons Config)
find_package(Plasma 6.0 REQUIRED)
plasma_add_applet(org.local.plasma.classicsession
    QML_SOURCES qml/main.qml qml/MenuDelegate.qml qml/config.qml qml/configGeneral.qml
    CPP_SOURCES src/sessionapplet.cpp src/sessionapplet.h
    RESOURCES main.xml
    QML_ARGS DEPENDENCIES QtCore org.kde.plasma.core
)
target_link_libraries(org.local.plasma.classicsession PRIVATE
    Qt6::Core Qt6::Widgets Qt6::Quick Plasma::Plasma KF6::CoreAddons)
