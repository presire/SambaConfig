cmake_minimum_required(VERSION 3.21)

# Project Name
project(SambaConfigUtility VERSION 0.1.0 LANGUAGES CXX)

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


# Required Qt 6.2 at least.
find_package(Qt6 6.2 REQUIRED COMPONENTS Core LinguistTools)


# TS file.
set(TS_FILES i18n/SambaConfigUtility_ja_JP.ts)


# Library files.
add_library(SambaConfigUtility SHARED
    SambaConfigUtilityExport.h
    SambaConfigUtility.cpp
    SambaConfigUtility.h
    ${TS_FILES}
)


# Translate file.
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/i18n/SambaConfigUtility_ja_JP.ts")
    ## If exist ts file.
    set(TS_FILES ${CMAKE_CURRENT_SOURCE_DIR}/i18n/SambaConfigUtility_ja_JP.ts)

    ## Generate .qm file
    qt6_add_translations(SambaConfigUtility
        TS_FILES ${TS_FILES}
        QM_FILES_OUTPUT_VARIABLE QM_FILES
    )

    ## Set output directory for generated .qm file
    set(TRANSLATIONS_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/i18n")

    set_source_files_properties(${QM_FILES} PROPERTIES
        OUTPUT_LOCATION "${TRANSLATIONS_OUTPUT_DIRECTORY}"
    )

    ## Ensure output directory is created
    add_custom_target(translation_utility ALL
        COMMAND ${CMAKE_COMMAND} -E make_directory "${TRANSLATIONS_OUTPUT_DIRECTORY}"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different ${QM_FILES} "${TRANSLATIONS_OUTPUT_DIRECTORY}"
        COMMAND ${CMAKE_COMMAND} -E remove ${QM_FILES}
        DEPENDS ${QM_FILES}
        COMMENT "Moving .qm files to ${TRANSLATIONS_OUTPUT_DIRECTORY} and cleaning up"
    )

    ## Add the generated .qm file to the target source
    target_sources(SambaConfigUtility PRIVATE
        ${QM_FILES}
    )

    ## Add translation target to SambaConfigUtility target dependencies
    add_dependencies(SambaConfigUtility translation_utility)
else()
    ## If not exist ts file.
    set(TS_FILES "")
    message("\nNot Translation\n")
endif()


target_link_libraries(SambaConfigUtility PRIVATE
    Qt${QT_VERSION_MAJOR}::Core
)

# Pre-Processor
## If Debug build
target_compile_definitions(SambaConfigUtility PRIVATE
    $<$<CONFIG:Debug>:_DEBUG>
)

## Qt Version information
target_compile_definitions(SambaConfigUtility PRIVATE
    Qt_VERSION_MAJOR=${Qt6_VERSION_MAJOR}
    Qt_VERSION_MINOR=${Qt6_VERSION_MINOR}
    Qt_VERSION_PATCH=${Qt6_VERSION_PATCH}
)

## Version information
target_compile_definitions(SambaConfigUtility PRIVATE
    -DSAMBACONFIGUTILITY_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
    -DSAMBACONFIGUTILITY_VERSION_MINOR=${PROJECT_VERSION_MINOR}
    -DSAMBACONFIGUTILITY_VERSION_PATCH=${PROJECT_VERSION_PATCH}
)

## Define the output directory of the translation file so that it can be referenced from the C++ code
target_compile_definitions(SambaConfigUtility PRIVATE
    SAMBACONFIGUTILITY_LIBRARY
)

target_compile_definitions(SambaConfigUtility PRIVATE
    TRANSLATIONS_DIR="${TRANSLATIONS_OUTPUT_DIRECTORY}"
)

## If release, add "-O3".
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    target_compile_options(SambaConfigUtility PRIVATE
        -O3
    )
endif()


# Install
## Used to set installation paths
include(GNUInstallDirs)

## Install target
install(TARGETS SambaConfigUtility
    BUNDLE DESTINATION  .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

