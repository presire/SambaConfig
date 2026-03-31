#
# spec file for package sambaconfig
#
# Copyright (C) 2026 Presire
# SPDX-License-Identifier: GPL-3.0-or-later
#

%if 0%{!?_version:1}
%define _version 0.1.0
%endif

Name:           sambaconfig
Version:        %{_version}
Release:        1%{?dist}
Summary:        GUI configuration tool for Samba
License:        GPL-3.0-or-later
URL:            https://github.com/presire/SambaConfigProject
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  cmake >= 3.21
BuildRequires:  gcc-c++
BuildRequires:  pkgconfig
BuildRequires:  qt6-base-devel >= 6.2
BuildRequires:  qt6-declarative-devel >= 6.2
BuildRequires:  qt6-tools-devel >= 6.2
BuildRequires:  qt6-linguist-devel >= 6.2
BuildRequires:  libpolkit-qt6-1-devel
BuildRequires:  libsmbclient-devel
BuildRequires:  samba-client

%if 0%{?with_selinux}
BuildRequires:  checkpolicy
BuildRequires:  selinux-policy-devel
%endif

Requires:       samba-client
Requires:       polkit

%description
SambaConfig provides a graphical user interface for configuring Samba (smb.conf) on Linux systems.
It uses D-Bus and PolicyKit for privilege escalation,
allowing administrators to manage Samba shares, users, and settings without direct root access.

%prep
%setup -q

%build
%cmake \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
%if 0%{?with_selinux}
    -DENABLE_SELINUX=ON
%else
    -DENABLE_SELINUX=OFF
%endif

%cmake_build

%install
%cmake_install

%if 0%{?with_selinux}
# Remove setup script (RPM handles SELinux in %post/%postun)
rm -f %{buildroot}%{_prefix}/bin/setup-selinux.sh
%endif

%post
/sbin/ldconfig
%if 0%{?with_selinux}
# Install SELinux policy module if SELinux is available and enabled
if command -v semodule >/dev/null 2>&1 && selinuxenabled 2>/dev/null; then
    semodule -i %{_datadir}/selinux/packages/sambaconfig.pp || true
fi
%endif

%postun
/sbin/ldconfig
%if 0%{?with_selinux}
# Remove SELinux policy module on uninstall (not on upgrade)
if [ "$1" -eq 0 ]; then
    if command -v semodule >/dev/null 2>&1 && selinuxenabled 2>/dev/null; then
        semodule -r sambaconfig || true
    fi
fi
%endif

%files
%license LICENSE
%{_bindir}/SambaConfig
%{_libexecdir}/SambaConfigHelper
%{_libdir}/libSambaConfigUtility.so
%{_datadir}/icons/hicolor/128x128/apps/SambaConfig.png
%{_datadir}/applications/SambaConfig.desktop
%config(noreplace) %{_datadir}/dbus-1/system.d/org.presire.sambaconfig.conf
%{_datadir}/dbus-1/system-services/org.presire.sambaconfig.service
%{_datadir}/polkit-1/actions/org.presire.sambaconfig.policy

%if 0%{?with_selinux}
%dir %{_datadir}/selinux/packages
%{_datadir}/selinux/packages/sambaconfig.pp
%endif

%changelog
