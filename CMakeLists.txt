cmake_minimum_required(VERSION 3.21)

# Define project for two independent executables
project(SambaConfigProjects VERSION 0.1.0 LANGUAGES CXX)

# Build only Linux distribution
if(NOT (UNIX AND NOT APPLE) OR ANDROID OR IOS)
    message(FATAL_ERROR "ERROR! Only Linux can build this software.")
endif()

# Common settings
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Used to set installation paths
include(GNUInstallDirs)

# Build type
set(CMAKE_BUILD_TYPE "Release" CACHE STRING "")

# Set Default Install Directory
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Installation directory" FORCE)
endif()

# Add subprojects (SambaConfigUtility must be built first as a shared library dependency)
add_subdirectory(SambaConfigUtility)
add_subdirectory(SambaConfigApp)
add_subdirectory(SambaConfigHelper)

# SELinux policy module
option(ENABLE_SELINUX "Build and install SELinux policy module" OFF)

if(ENABLE_SELINUX)
    # Find the SELinux policy development Makefile
    find_file(SELINUX_DEVEL_MAKEFILE Makefile
        PATHS /usr/share/selinux/devel
        NO_DEFAULT_PATH
    )

    if(NOT SELINUX_DEVEL_MAKEFILE)
        message(FATAL_ERROR
            "SELinux development Makefile not found.\n"
            "Install the selinux-policy-devel package:\n"
            "  RHEL/Fedora: dnf install selinux-policy-devel\n"
            "  SUSE: zypper install selinux-policy-devel"
        )
    endif()

    message(STATUS "SELinux policy build enabled (${SELINUX_DEVEL_MAKEFILE})")

    set(SELINUX_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/SELinux")
    set(SELINUX_BUILD_DIR "${CMAKE_CURRENT_BINARY_DIR}/SELinux")

    # Generate .fc from template with install prefix
    configure_file(
        "${SELINUX_SRC_DIR}/sambaconfig.fc.in"
        "${SELINUX_BUILD_DIR}/sambaconfig.fc"
        @ONLY
    )

    # Copy .te and .if to build directory and compile the policy module
    add_custom_command(
        OUTPUT "${SELINUX_BUILD_DIR}/sambaconfig.pp"
        COMMAND ${CMAKE_COMMAND} -E copy
            "${SELINUX_SRC_DIR}/sambaconfig.te"
            "${SELINUX_SRC_DIR}/sambaconfig.if"
            "${SELINUX_BUILD_DIR}/"
        COMMAND make -C "${SELINUX_BUILD_DIR}" -f "${SELINUX_DEVEL_MAKEFILE}" sambaconfig.pp
        DEPENDS
            "${SELINUX_SRC_DIR}/sambaconfig.te"
            "${SELINUX_BUILD_DIR}/sambaconfig.fc"
            "${SELINUX_SRC_DIR}/sambaconfig.if"
        COMMENT "Building SELinux policy module (sambaconfig.pp)"
    )

    add_custom_target(selinux_policy ALL
        DEPENDS "${SELINUX_BUILD_DIR}/sambaconfig.pp"
    )

    # Install the compiled policy module
    install(FILES "${SELINUX_BUILD_DIR}/sambaconfig.pp"
        DESTINATION "${CMAKE_INSTALL_DATADIR}/selinux/packages"
    )

    # Generate and install SELinux setup script
    configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/Scripts/setup-selinux.sh.in"
        "${CMAKE_CURRENT_BINARY_DIR}/setup-selinux.sh"
        @ONLY
    )

    install(FILES "${CMAKE_CURRENT_BINARY_DIR}/setup-selinux.sh"
        DESTINATION "${CMAKE_INSTALL_PREFIX}/bin/"
        PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE
    )
endif()


# Set installation directories
# D-Bus/Polkit: system daemons only search standard paths
set(DBUS_CONFIG_DIR     "/usr/share/dbus-1/system.d")
set(DBUS_SERVICE_DIR    "/usr/share/dbus-1/system-services")
set(POLKIT_DIR          "/usr/share/polkit-1/actions")
# Icons/Desktop entry: prefix-relative (SELinux-independent)
set(ICONS_BASE_DIR      "${CMAKE_INSTALL_PREFIX}/share")
set(APPLICATIONS_DIR    "${CMAKE_INSTALL_PREFIX}/share/applications")

# Install wrapper shell script
option(ENABLE_WRAPPER_SCRIPT "Install SambaConfig.sh wrapper script" OFF)

if(ENABLE_WRAPPER_SCRIPT)
    configure_file(${CMAKE_CURRENT_SOURCE_DIR}/Scripts/SambaConfig.sh.in
                   ${CMAKE_CURRENT_BINARY_DIR}/SambaConfig.sh
                   @ONLY
    )

    install(FILES
        ${CMAKE_CURRENT_BINARY_DIR}/SambaConfig.sh
        DESTINATION "${CMAKE_INSTALL_PREFIX}/bin/"
        PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ WORLD_READ
    )
endif()

# D-Bus Configuration
configure_file(${CMAKE_CURRENT_SOURCE_DIR}/D-Bus/org.presire.sambaconfig.conf.in
               ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.conf
               COPYONLY
)

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.conf
    DESTINATION ${DBUS_CONFIG_DIR}
)

# D-Bus Service
file(READ "${CMAKE_CURRENT_SOURCE_DIR}/D-Bus/org.presire.sambaconfig.service.in" input_file_content)
string(REPLACE "%install_dir%" "${CMAKE_INSTALL_PREFIX}" output_file_content "${input_file_content}")
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.service" "${output_file_content}")

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.service
    DESTINATION ${DBUS_SERVICE_DIR}
)

# Polkit
configure_file(${CMAKE_CURRENT_SOURCE_DIR}/Polkit/org.presire.sambaconfig.policy.in
               ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.policy
)

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/org.presire.sambaconfig.policy
    DESTINATION ${POLKIT_DIR}
)

# Icons
install(FILES
    ${CMAKE_CURRENT_SOURCE_DIR}/SambaConfigApp/Image/SambaConfig.png
    DESTINATION "${ICONS_BASE_DIR}/icons/hicolor/128x128/apps"
)

# Desktop Entry
if(ENABLE_WRAPPER_SCRIPT)
    set(EXEC_NAME "SambaConfig.sh")
else()
    set(EXEC_NAME "SambaConfig")
endif()

file(READ "${CMAKE_CURRENT_SOURCE_DIR}/DeskopEntry/SambaConfig.desktop.in" input_file_content)
string(REPLACE "%install_dir%" "${CMAKE_INSTALL_PREFIX}" output_file_content "${input_file_content}")
string(REPLACE "%ver%" "${CMAKE_PROJECT_VERSION}" output_file_content "${output_file_content}")
string(REPLACE "%exec_name%" "${EXEC_NAME}" output_file_content "${output_file_content}")
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/SambaConfig.desktop" "${output_file_content}")

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/SambaConfig.desktop
    DESTINATION ${APPLICATIONS_DIR}
)
