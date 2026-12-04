cmake_minimum_required(VERSION 3.16)

project(ev_simulator VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_PREFIX_PATH "/home/d701/Qt/6.12.0/gcc_64")
find_package(Qt6 REQUIRED COMPONENTS
    Quick
    Quick3D
    Positioning
    Location
    Multimedia
    ShaderTools
)

qt_standard_project_setup(REQUIRES 6.12)

if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

qt_add_executable(appev_simulator
    main.cpp
)

set_source_files_properties(qml/Main.qml PROPERTIES
    QT_RESOURCE_ALIAS "Main.qml"
)

qt_add_qml_module(appev_simulator
    URI ev_simulator
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/SpeedCard.qml
        qml/BatteryCard.qml
        qml/CenterScreen.qml
        qml/VolumeSlider.qml
        qml/Temperature.qml
        qml/Seats.qml
        qml/Mode.qml
        qml/CenterScreenMAP.qml
        qml/CenterScreenCAR.qml
        qml/CenterScreenMEDIA.qml
        qml/CenterButtons.qml
        assets/car/TeslaModelS.qml
    SOURCES
        src/vehiclesimulator.h
        src/vehiclesimulator.cpp
    RESOURCES
        assets/music/audioknap-industrial-516087.mp3
        assets/music/mondamusic-synthwave-572999.mp3
        assets/music/monume-cyberpunk-519219.mp3
        assets/music/psychronic-interstellar-dance-520116.mp3
        assets/music/turtlebeats-dark-synthwave-black-neon-251690.mp3
        assets/music/turtlebeats-dark-synthwave-spectral-251688.mp3
        assets/images/car-seat-svgrepo-com.svg
        assets/car/meshes/plane_002_mesh.mesh
        assets/car/meshes/plane_003_mesh.mesh
        assets/car/meshes/plane_009_mesh.mesh
        assets/car/meshes/plane_011_mesh.mesh
        assets/car/meshes/plane_012_mesh.mesh
        assets/car/meshes/plane_016_mesh.mesh
        assets/car/meshes/plane_040_mesh.mesh
        assets/car/meshes/tesla_002_mesh.mesh
        assets/car/meshes/tesla_003_mesh.mesh
        assets/car/meshes/tesla_004_mesh.mesh
        assets/car/meshes/tesla_005_mesh.mesh
        assets/car/meshes/tesla_007_mesh.mesh
        assets/car/meshes/tesla_009_mesh.mesh
        assets/car/meshes/tesla_010_mesh.mesh
        assets/car/meshes/tesla_011_mesh.mesh
        assets/car/meshes/tesla_012_mesh.mesh
        assets/car/meshes/tesla_013_mesh.mesh
        assets/car/meshes/tyres_mesh.mesh
)

qt_add_shaders(appev_simulator map_shaders
    PREFIX "/shaders"
    BASE shaders
    FILES
        shaders/dark_map.frag
)

set_target_properties(appev_simulator PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_include_directories(appev_simulator PRIVATE src)

target_link_libraries(appev_simulator
    PRIVATE Qt6::Quick
    Qt6::Quick3D
    Qt6::Positioning
    Qt6::Location
    Qt6::Multimedia
)

install(TARGETS appev_simulator
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
