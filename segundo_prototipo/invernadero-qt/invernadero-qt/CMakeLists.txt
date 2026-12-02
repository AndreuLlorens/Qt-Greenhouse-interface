cmake_minimum_required(VERSION 3.21)
project(Invernadero LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 REQUIRED COMPONENTS Quick)
qt_add_executable(invernadero main.cpp Simulator.h)
qt_add_qml_module(invernadero URI Invernadero VERSION 1.0 RESOURCE_PREFIX /
  QML_FILES Main.qml GreenhouseCard.qml Tile.qml AlarmPopup.qml
    Supervision.qml Control.qml Avisos.qml Historial.qml Cultivos.qml)
target_link_libraries(invernadero PRIVATE Qt6::Quick)
