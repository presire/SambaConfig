cmake_minimum_required(VERSION 3.21)


# Project Name
project(SambaConfig VERSION 0.1.0 LANGUAGES CXX)


# Build only Linux distribution
if(NOT (UNIX AND NOT APPLE) OR ANDROID OR IOS)
    message(FATAL_ERROR "ERROR! Only Linux can build this software.")
else()
    set(LINUX TRUE)
endif()

set(CMAKE_INCLUDE_CURRENT_DIR ON)


set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)


set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)


# "Enable C++ Exceptions" - "Yes (/EHsc)" => "Yes with SEH Exceptions (/EHa)"
string(REPLACE "/EHsc" "/EHa" CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS}")


# Used to create CMake config files
include(CMakePackageConfigHelpers)

# Used to generate export headers
include(GenerateExportHeader)

# Easily manage export / import declarations of symbols needed when creating dynamic libraries.
include(FeatureSummary)


# Build type.
set(CMAKE_BUILD_TYPE "Release" CACHE STRING "")

## Show build type.
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    message("")
    message("SambaConfig : Debug Build.")
    message("")
elseif(CMAKE_BUILD_TYPE STREQUAL "Release")
    message("")
    message("SambaConfig : Release Build.")
    message("")
endif()


# Set Default Install Directory
if(CMAKE_INSTALL_PREFIX STREQUAL "")
    set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Installation directory")
endif()


# Use pkg-config
find_package(PkgConfig REQUIRED)


# Required Qt 6.2 at least.
set(QT_MINIMUM_VERSION "6.2")


# Load PkgConfig modules.
find_package(Qt6 ${QT_MINIMUM_VERSION} COMPONENTS
    Core
    DBus
    Gui
    Widgets
    Quick
    QuickControls2
    Concurrent
    LinguistTools
    REQUIRED
)


# Check if Qt version is greater than or equal to 6.2
if(Qt6_VERSION VERSION_LESS 6.2)
    message(FATAL_ERROR "Qt version must be greater than or equal to 6.2")
endif()

if(QT_VERSION_MAJOR LESS 6 OR (QT_VERSION_MAJOR EQUAL 6 AND QT_VERSION_MINOR LESS 2))
    message(FATAL_ERROR "Qt version must be greater than or equal to 6.2")
endif()


qt6_add_executable(SambaConfig
    SambaConfig.qrc
    Application.qrc
    Image.qrc
    Source/main.cpp
    Source/SambaConfigReader.cpp Source/SambaConfigReader.h
    Source/SambaConfigWriter.cpp Source/SambaConfigWriter.h
    Source/ApplicationState.cpp  Source/ApplicationState.h
    Source/SambaService.cpp      Source/SambaService.h
    Source/Testparm.cpp          Source/Testparm.h
    Source/FirewalldManager.cpp  Source/FirewalldManager.h
    Source/FileSelectDialog.cpp  Source/FileSelectDialog.h
    Source/ValidUserManager.h
    Source/SambaModel.h
    Source/SambaUserManager.cpp   Source/SambaUserManager.h
    ${TS_FILES}
)


# Add Resource files
## Add image files
file(GLOB IMAGE_FILES_ABSOLUTE "${CMAKE_CURRENT_SOURCE_DIR}/Image/*.*")
foreach(FILE ${IMAGE_FILES_ABSOLUTE})
    get_filename_component(FILENAME ${FILE} NAME)
    list(APPEND IMAGE_FILES "Image/${FILENAME}")
endforeach()

## Add image files to qrc file
qt6_add_resources(SambaConfig "images"
    PREFIX "/"
    BASE "${CMAKE_CURRENT_SOURCE_DIR}"
    FILES
        ${IMAGE_FILES}
)


# Add JavaScript files.
#file(GLOB JS_FILES "${CMAKE_CURRENT_SOURCE_DIR}/JavaScript/*.js")
#foreach(FILE ${JS_FILES_ABSOLUTE})
#    get_filename_component(FILENAME ${FILE} NAME)
#    list(APPEND JS_FILES "JavaScript/${FILENAME}")
#endforeach()

#qt6_add_resources(SambaConfig "javascript"
#    PREFIX "/js"
#    BASE "${CMAKE_CURRENT_SOURCE_DIR}/JavaScript"
#    FILES
#        ${JS_FILES}
#)


# Add QML files.
set(CUSTOM_QML_FILES
    CustomQML/CompletePopup.qml
    CustomQML/ErrorDialog.qml
    CustomQML/ErrorPopup.qml
    CustomQML/FileSelectDialog.qml
    CustomQML/FolderSelectDialog.qml
    CustomQML/PasswordDialog.qml
    CustomQML/QuitDialog.qml
    CustomQML/RestartDialog.qml
    CustomQML/SaveDialog.qml
    CustomQML/SSHOptionListView.qml
    CustomQML/WarningDialog.qml
    CustomQML/AddUserDialog.qml
    CustomQML/DeleteUserDialog.qml
    CustomQML/ChangePasswordDialog.qml
)

qt6_add_qml_module(SambaConfig
    URI Main
    VERSION 1.0
    RESOURCE_PREFIX "/qt/qml"
    QML_FILES
        ScreenQML/AboutQt.qml
        ScreenQML/EditShareWindow.qml
        ScreenQML/EditShareTabAccess.qml
        ScreenQML/EditShareTabBasic.qml
        ScreenQML/EditShareTabGlobal.qml
        ScreenQML/EditShareTabAdvanced.qml
        ScreenQML/Firewalld.qml
        ScreenQML/Main.qml
        ScreenQML/ModeSettings.qml
        ScreenQML/SambaConfig.qml
        ScreenQML/SambaTest.qml
        ScreenQML/SambaUserSettings.qml
        ScreenQML/WelcomeSambaConfig.qml
        ${CUSTOM_QML_FILES}
)

### Specify all qml files in CustomQML directory.
#file(GLOB CUSTOM_QML_FILES_ABSOLUTE "${CMAKE_CURRENT_SOURCE_DIR}/CustomQML/*.qml")
#foreach(FILE ${CUSTOM_QML_FILES_ABSOLUTE})
#    file(RELATIVE_PATH REL_FILE ${CMAKE_CURRENT_SOURCE_DIR} ${FILE})
#    list(APPEND CUSTOM_QML_FILES ${REL_FILE})
#endforeach()

### Add QML files in CustomQML directory
#qt6_add_qml_module(SambaConfigCustom
#    URI CustomQML
#    VERSION 1.0
#    RESOURCE_PREFIX "/qt/customqml"
#    QML_FILES
#        ${CUSTOM_QML_FILES}
#    OUTPUT_DIRECTORY
#        "${CMAKE_CURRENT_BINARY_DIR}/CustomQML"
#)


# Translate File
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/i18n/SambaConfig_ja_JP.ts")
    ## If exist ts file.
    set(TS_FILES ${CMAKE_CURRENT_SOURCE_DIR}/i18n/SambaConfig_ja_JP.ts)

    ## Generate .qm file
    qt6_add_translations(SambaConfig
        TS_FILES ${TS_FILES}
        QM_FILES_OUTPUT_VARIABLE QM_FILES
    )

    ## Set output directory for generated .qm file
    set(TRANSLATIONS_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/i18n")

    set_source_files_properties(${QM_FILES} PROPERTIES
        OUTPUT_LOCATION "${TRANSLATIONS_OUTPUT_DIRECTORY}"
    )

    ## Ensure output directory is created
    add_custom_target(translation_app ALL
        COMMAND ${CMAKE_COMMAND} -E make_directory "${TRANSLATIONS_OUTPUT_DIRECTORY}"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different ${QM_FILES} "${TRANSLATIONS_OUTPUT_DIRECTORY}"
        COMMAND ${CMAKE_COMMAND} -E remove ${QM_FILES}
        DEPENDS ${QM_FILES}
        COMMENT "Moving .qm files to ${TRANSLATIONS_OUTPUT_DIRECTORY} and cleaning up"
    )

    ## Add the generated .qm file to the target source
    target_sources(SambaConfig PRIVATE
        ${QM_FILES}
    )

    ## Add translation target to SambaConfig target dependencies
    add_dependencies(SambaConfig translation_app)
else()
    ## If not exist ts file.
    set(TS_FILES "")
    message("\nNot Translation\n")
endif()


# Add include directories to a target.
target_include_directories(SambaConfig PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/CustomQML
)

target_include_directories(SambaConfig PRIVATE
    ${TDB_INCLUDE_DIRS}
    ${TALLOC_INCLUDE_DIRS}
    ${TEVENT_INCLUDE_DIRS}
    ${SMB_UTIL_INCLUDE_DIRS}
    ${SAMDB_INCLUDE_DIRS}
)


# Specify libraries or flags to use when linking a given target and/or its dependents.
## Qt libraries
target_link_libraries(SambaConfig PRIVATE
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::DBus
    Qt${QT_VERSION_MAJOR}::Gui
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::Quick
    Qt${QT_VERSION_MAJOR}::QuickControls2
    Qt${QT_VERSION_MAJOR}::Concurrent
)

## SambaConfigUtility shared library
target_link_libraries(SambaConfig PRIVATE
    SambaConfigUtility
)

target_include_directories(SambaConfig PRIVATE
    ${CMAKE_SOURCE_DIR}/SambaConfigUtility
)


# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an explicit, fixed bundle identifier manually though.
# Qt for iOSは、Qt 6.1以降、MACOSX_BUNDLE_GUI_IDENTIFIERを自動的に設定する
# iOSやmacOS向けに開発している場合は、明示的な固定バンドル識別子を手動で設定することを検討する必要がある
# set_target_properties(SambaConfig PROPERTIES
# #    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appSambaConfig
#     MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
#     MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
#     MACOSX_BUNDLE TRUE
#     WIN32_EXECUTABLE TRUE
# )


# Pre-Processor
## If Debug build
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    target_compile_definitions(SambaConfig PRIVATE _DEBUG)
endif()

## If Debug build
target_compile_definitions(SambaConfig PRIVATE
    $<$<CONFIG:Debug>:_DEBUG>
)

## Qt Version information
target_compile_definitions(SambaConfig PRIVATE
    Qt_VERSION_MAJOR=${Qt6_VERSION_MAJOR}
    Qt_VERSION_MINOR=${Qt6_VERSION_MINOR}
    Qt_VERSION_PATCH=${Qt6_VERSION_PATCH}
)

## Application Version information
target_compile_definitions(SambaConfig PRIVATE
    PROJECT_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
    PROJECT_VERSION_MINOR=${PROJECT_VERSION_MINOR}
    PROJECT_VERSION_PATCH=${PROJECT_VERSION_PATCH}
)

## Version information
target_compile_definitions(SambaConfig PRIVATE
    -DSAMBACONFIG_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
    -DSAMBACONFIG_VERSION_MINOR=${PROJECT_VERSION_MINOR}
    -DSAMBACONFIG_VERSION_PATCH=${PROJECT_VERSION_PATCH}
)

## Define the output directory of the translation file so that it can be referenced from the C++ code
target_compile_definitions(SambaConfig PRIVATE
    TRANSLATIONS_DIR="${TRANSLATIONS_OUTPUT_DIRECTORY}"
)

# Compile option
## If release, add "-O3".
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    target_compile_options(SambaConfig PRIVATE
        -O3
    )
endif()


# Install
## Used to set installation paths
include(GNUInstallDirs)

## Install target
install(TARGETS SambaConfig
    BUNDLE DESTINATION  .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)


if(QT_VERSION_MAJOR EQUAL 6)
    qt_import_qml_plugins(SambaConfig)
    qt_finalize_executable(SambaConfig)
endif()
