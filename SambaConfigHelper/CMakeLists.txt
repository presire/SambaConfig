cmake_minimum_required(VERSION 3.21)

project(SambaConfigHelper VERSION 0.1.0 LANGUAGES CXX)

# Build only Linux distribution
if(NOT (UNIX AND NOT APPLE) OR ANDROID OR IOS)
    message(FATAL_ERROR "ERROR! Only Linux can build this software.")
else()
    set(LINUX TRUE)
endif()

set(CMAKE_INCLUDE_CURRENT_DIR ON)

set(CMAKE_AUTOMOC ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)


# Required Qt 6.2 at least.
set(QT_MINIMUM_VERSION 6.2)


# "Enable C++ Exceptions" - "Yes (/EHsc)" => "Yes with SEH Exceptions (/EHa)"
string(REPLACE "/EHsc" "/EHa" CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS}")


# Used to create CMake config files
include(CMakePackageConfigHelpers)


# Used to generate export headers
include(GenerateExportHeader)


# Used to set installation paths
include(GNUInstallDirs)


include(FeatureSummary)


# Set build type
if(CMAKE_BUILD_TYPE STREQUAL "")
    set(CMAKE_BUILD_TYPE "Release")
endif()


# Show message, Debug or Release.
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    message("")
    message("SambaConfigHelper : Debug Build.")
    message("")
elseif(CMAKE_BUILD_TYPE STREQUAL "Release")
    message("")
    message("SambaConfigHelper : Release Build.")
    message("")
endif()


# Set Default Install Directory
if(CMAKE_INSTALL_PREFIX STREQUAL "")
    set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Installation directory")
endif()


# Use pkg-config
find_package(PkgConfig REQUIRED)


# Set Qt
find_package(QT NAMES Qt6 REQUIRED COMPONENTS Core DBus Xml LinguistTools)
find_package(Qt6 REQUIRED COMPONENTS Core DBus Xml LinguistTools)


# Check Qt Package Config files
pkg_check_modules(QT_CORE Qt6Core REQUIRED IMPORTED_TARGET)
pkg_check_modules(QT_DBUS Qt6DBus REQUIRED IMPORTED_TARGET)
pkg_check_modules(QT_XML  Qt6Xml REQUIRED IMPORTED_TARGET)


# Check if Qt version is greater than or equal to 6.5
if(QT_VERSION VERSION_LESS 6.2)
    message(FATAL_ERROR "Qt version must be greater than or equal to 6.2")
endif()


# Find Library and Include: polkit-qt-core-1, polkit-qt-agent-1
if(WITH_POLQT_DIR)
   # With "-DWITH_POLQT_DIR" Option
   message("\nManually specified PolKit-Qt6-1 Directory : ${WITH_POLQT_DIR}\n")

   find_library(POLKIT_QT_CORE_LIB  NAMES polkit-qt6-core-1  HINTS ${WITH_POLQT_DIR}/lib64 ${WITH_POLQT_DIR}/lib)
   find_library(POLKIT_QT_AGENT_LIB NAMES polkit-qt6-agent-1 HINTS ${WITH_POLQT_DIR}/lib64 ${WITH_POLQT_DIR}/lib)

   if(NOT POLKIT_QT_CORE_LIB OR NOT POLKIT_QT_AGENT_LIB)
      message(FATAL_ERROR "ERROR! Not found polkit-qt6-core-1, polkit-qt6-agent-1.")
   endif()

   message("found : ${POLKIT_QT_CORE_LIB}")
   message("found : ${POLKIT_QT_AGENT_LIB}\n")

   set(POLKIT_QT_INCLUDE ${WITH_POLQT_DIR}/include/polkit-qt6-1)
else()
   # Using pkg-config: polkit-qt-core-1, polkit-qt-agent-1
   pkg_check_modules(POLKIT_QT       polkit-qt6-1       REQUIRED IMPORTED_TARGET)
   pkg_check_modules(POLKIT_QT_CORE  polkit-qt6-core-1  REQUIRED IMPORTED_TARGET)
   pkg_check_modules(POLKIT_QT_AGENT polkit-qt6-agent-1 REQUIRED IMPORTED_TARGET)

   find_package(PolkitQt6-1 PATHS ${POLKIT_QT_LIBDIR}/cmake REQUIRED COMPONENTS Core Agent)
   if(${PolkitQt6-1_FOUND} EQUAL 0)
      message(FATAL_ERROR "ERROR! Not found polkit-qt6-core-1, polkit-qt6-agent-1.")
   endif()
endif(WITH_POLQT_DIR)


# Find Library and Include: smbclient
if(WITH_SMB_DIR)
   # With "-DWITH_SMB_DIR" Option
   message("\nManually specified smbclient Directory : ${WITH_SMB_DIR}\n")

   find_library(SMBCLIENT_LIB NAMES smbclient HINTS ${WITH_SMB_DIR}/lib64 ${WITH_SMB_DIR}/lib)

   if(${SMBCLIENT_LIB})
      message(FATAL_ERROR "ERROR! Not found smblient library.")
   endif()

   message("found : ${SMBCLIENT_LIB}")

   set(SMBCLIENT_INCLUDE ${WITH_SMB_DIR}/include)
else()
    # Using pkg-config: smbclient
    pkg_check_modules(SMBCLIENT smbclient REQUIRED IMPORTED_TARGET)

    if(${SMBCLIENT_FOUND} EQUAL 0)
        message(FATAL_ERROR "ERROR! Not found smbclient.")
    else()
        message("found : ${SMBCLIENT_LIBRARIES}")
    endif()

    #link_directories(${SMBCLIENT_LIBRARY_DIRS})
endif(WITH_SMB_DIR)


# Translate File
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/SambaConfigHelper_ja_JP.ts")
    # If exist ts file.
    set(TS_FILES
        "${CMAKE_CURRENT_SOURCE_DIR}/SambaConfigHelper_ja_JP.ts"
    )

    set_source_files_properties(${TS_FILES} PROPERTIES
        OUTPUT_LOCATION "${CMAKE_CURRENT_SOURCE_DIR}/i18n"
    )
else()
    # If not exist ts file.
    set(TS_FILES
        ""
    )

    message("\nNot Translation\n")
endif()


# Source Files
set(SOURCES
    main.cpp
    SambaConfigHelper.cpp
    SambaConfigHelper.qrc
)


# Header Files
set(HEADERS
    SambaConfigHelper.h
)


# Samba files.
#file(GLOB_RECURSE SMB_SOURCES "${CMAKE_CURRENT_SOURCE_DIR}/SMB/*.c")
#file(GLOB_RECURSE SMB_HEADERS "${CMAKE_CURRENT_SOURCE_DIR}/SMB/*.h")

# Translation file.
qt_create_translation(QM_FILES
    ${CMAKE_SOURCE_DIR}/SambaConfigHelper
    ${TS_FILES}
)

qt_add_executable(SambaConfigHelper MANUAL_FINALIZATION
    ${SOURCES}
    ${HEADERS}
    ${SambaConfigAdaptor_SRC}
    AuthCallback.h
    AuthCallback.cpp
)


# Create Helper Execute Adaptor Files
qt_add_dbus_adaptor(SambaConfigAdaptor_SRC
    org.presire.sambaconfig.xml
    SambaConfigHelper.h
    SambaConfigHelper
    SambaConfigAdaptor
    SambaConfigAdaptor
)

## Add D-BUS source to target
target_sources(SambaConfigHelper PRIVATE
    ${SambaConfigAdaptor_SRC}
)


# Link Qt Libraries
target_link_libraries(SambaConfigHelper PRIVATE
    Qt6::Core
    Qt6::DBus
    Qt6::Xml
)


# Link PolKit-Qt-1 Libraries
if(WITH_POLQT_DIR)
    target_link_libraries(SambaConfigHelper PRIVATE
        ${POLKIT_QT_CORE_LIB}
        ${POLKIT_QT_AGENT_LIB}
    )
else()
    target_link_libraries(SambaConfigHelper PRIVATE
        PolkitQt6-1::Core
        PolkitQt6-1::Agent
    )
endif(WITH_POLQT_DIR)


# Link Samba Libraries

if(WITH_SMB_DIR)
    target_link_libraries(SambaConfigHelper PRIVATE
        ${SMBCLIENT_LIB}
    )
else()
    # ライブラリを検索
    target_link_directories(SambaConfigHelper PRIVATE
        ${SMBCLIENT_LIBRARY_DIRS}
    )

    target_link_libraries(SambaConfigHelper PRIVATE
        ${SMBCLIENT_LIBRARIES}
    )
endif(WITH_SMB_DIR)


# Include PolKit-Qt-1 Header files
if(WITH_POLQT_DIR)
    target_include_directories(SambaConfigHelper PRIVATE
        ${POLKIT_QT_INCLUDE}
    )
endif(WITH_POLQT_DIR)


# Include samba client Header files
if(WITH_SMB_DIR)
    target_include_directories(SambaConfigHelper PRIVATE
        ${SMBCLIENT_INCLUDE}
    )
else()
    target_include_directories(SambaConfigHelper PRIVATE
        ${SMBCLIENT_INCLUDE_DIRS}
    )
endif(WITH_SMB_DIR)


# Pre-Processor
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    target_compile_definitions(SambaConfigHelper PRIVATE _DEBUG)
endif()

target_compile_definitions(SambaConfigHelper PRIVATE VER="0.1.0")


# Compile option
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    target_compile_options(SambaConfigHelper PRIVATE
        ${POLKIT_QT_CFLAGS}
        -O3
    )
else()
    target_compile_options(SambaConfigHelper PRIVATE
        ${POLKIT_QT_CFLAGS}
    )
endif()


# Install
install(TARGETS SambaConfigHelper
    RUNTIME DESTINATION ${CMAKE_INSTALL_LIBEXECDIR}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)


# Install D-Bus Interface file
configure_file(${CMAKE_CURRENT_SOURCE_DIR}/dbus/org.presire.sambaconfig.xml.in
               ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.xml
)

string(TOUPPER "${DBUSIF}" DBUSIF)
if("${DBUSIF}" STREQUAL "YES")
    install(FILES
        ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.xml
        DESTINATION "/usr/share/dbus-1/interfaces"
    )
endif()


if(QT_VERSION_MAJOR EQUAL 6)
    qt_finalize_executable(SambaConfigHelper)
endif()
